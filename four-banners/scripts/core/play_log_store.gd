class_name PlayLogStore
extends RefCounted

## Pure data model for the local play-test log. No file or scene access, so it
## can be unit-tested from the editor. One JSON document holds:
##   sessions (participants) -> runs (한 번의 측량) -> wills (유언별 기록).
## Nothing here ever leaves the device.

const VERSION := 1


static func empty_data() -> Dictionary:
	return {
		"version": VERSION,
		"next_session_id": 1,
		"sessions": [],
	}


static func new_session(data: Dictionary, participant: String = "", now: String = "") -> Dictionary:
	_ensure_shape(data)
	var id := int(data.get("next_session_id", 1))
	if id < 1:
		id = 1
	var label := participant.strip_edges()
	if label.is_empty():
		label = "P%d" % id
	var session := {
		"id": id,
		"participant": label,
		"started_at": now,
		"ended_at": "",
		"runs": [],
	}
	data["sessions"].append(session)
	data["next_session_id"] = id + 1
	return session


static func new_run(
	session: Dictionary,
	settings: Dictionary,
	max_stars: int,
	now: String
) -> Dictionary:
	if typeof(session.get("runs")) != TYPE_ARRAY:
		session["runs"] = []
	var run := {
		"started_at": now,
		"finished_at": "",
		"completed": false,
		"abandoned": false,
		"total_stars": 0,
		"max_stars": maxi(1, max_stars),
		"wills_completed": 0,
		"active_sec": 0.0,
		"settings": {
			"extra_ink": bool(settings.get("extra_ink", false)),
			"text_scale": float(settings.get("text_scale", 1.0)),
		},
		"wills": [],
	}
	session["runs"].append(run)
	session["ended_at"] = now
	return run


static func new_will(will_number: int, title: String, targets: Array) -> Dictionary:
	var target_copy: Array = []
	for value in targets:
		target_copy.append(int(value))
	return {
		"will": will_number,
		"title": title,
		"targets": target_copy,
		"cleared": false,
		"stars": 0,
		"attempts": 0,
		"first_seal_success": false,
		"hints": 0,
		"measures": 0,
		"undo": 0,
		"clears": 0,
		"restarts": 0,
		"fences": 0,
		"first_fence_sec": -1.0,
		"seal_sec": -1.0,
		"keyboard_events": 0,
		"pointer_events": 0,
		"first_fail_code": "",
		"first_fail_reason": "",
		"fail_reasons": [],
	}


## Inserts a fresh will record, or replaces an earlier record for the same
## will (pause menu "다시 측량") while remembering how many restarts happened.
static func upsert_will(run: Dictionary, record: Dictionary) -> void:
	if typeof(run.get("wills")) != TYPE_ARRAY:
		run["wills"] = []
	var will_number := int(record.get("will", 0))
	for i in run["wills"].size():
		if int(run["wills"][i].get("will", 0)) == will_number:
			var old: Dictionary = run["wills"][i]
			record["restarts"] = int(old.get("restarts", 0)) + 1
			run["wills"][i] = record
			recompute_run(run)
			return
	run["wills"].append(record)
	recompute_run(run)


static func recompute_run(run: Dictionary) -> void:
	var total := 0
	var completed := 0
	var wills = run.get("wills", [])
	if typeof(wills) == TYPE_ARRAY:
		for record in wills:
			if bool(record.get("cleared", false)):
				completed += 1
				total += clampi(int(record.get("stars", 0)), 0, 3)
	run["total_stars"] = total
	run["wills_completed"] = completed


static func finish_run(run: Dictionary, completed: bool, now: String) -> void:
	recompute_run(run)
	run["completed"] = completed
	run["abandoned"] = not completed
	run["finished_at"] = now


static func totals(data: Dictionary) -> Dictionary:
	_ensure_shape(data)
	var sessions := 0
	var runs := 0
	var completed_runs := 0
	var best_total := 0
	var best_stars := 0
	for session in data["sessions"]:
		if typeof(session) != TYPE_DICTIONARY:
			continue
		sessions += 1
		for run in session.get("runs", []):
			if typeof(run) != TYPE_DICTIONARY:
				continue
			runs += 1
			best_total = maxi(best_total, int(run.get("max_stars", 0)))
			best_stars = maxi(best_stars, int(run.get("total_stars", 0)))
			if bool(run.get("completed", false)):
				completed_runs += 1
	return {
		"sessions": sessions,
		"runs": runs,
		"completed_runs": completed_runs,
		"best_total": best_total,
		"best_stars": best_stars,
	}


static func to_json(data: Dictionary) -> String:
	_ensure_shape(data)
	return JSON.stringify(data, "  ")


static func parse(text: String) -> Dictionary:
	if text.strip_edges().is_empty():
		return empty_data()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return empty_data()
	return sanitize(parsed)


static func sanitize(raw: Dictionary) -> Dictionary:
	var data := empty_data()
	if typeof(raw.get("sessions")) == TYPE_ARRAY:
		var max_id := 0
		for raw_session in raw["sessions"]:
			if typeof(raw_session) != TYPE_DICTIONARY:
				continue
			var session: Dictionary = raw_session
			session["id"] = int(session.get("id", max_id + 1))
			max_id = maxi(max_id, int(session["id"]))
			if typeof(session.get("participant")) != TYPE_STRING:
				session["participant"] = "P%d" % int(session["id"])
			if typeof(session.get("started_at")) != TYPE_STRING:
				session["started_at"] = ""
			if typeof(session.get("ended_at")) != TYPE_STRING:
				session["ended_at"] = ""
			var clean_runs: Array = []
			if typeof(session.get("runs")) == TYPE_ARRAY:
				for raw_run in session["runs"]:
					if typeof(raw_run) != TYPE_DICTIONARY:
						continue
					clean_runs.append(_sanitize_run(raw_run))
			session["runs"] = clean_runs
			data["sessions"].append(session)
		data["next_session_id"] = maxi(int(raw.get("next_session_id", max_id + 1)), max_id + 1)
	return data


static func _sanitize_run(raw_run: Dictionary) -> Dictionary:
	var clean: Dictionary = raw_run
	clean["completed"] = bool(clean.get("completed", false))
	clean["abandoned"] = bool(clean.get("abandoned", false))
	clean["total_stars"] = int(clean.get("total_stars", 0))
	clean["max_stars"] = maxi(1, int(clean.get("max_stars", 1)))
	clean["wills_completed"] = int(clean.get("wills_completed", 0))
	clean["active_sec"] = float(clean.get("active_sec", 0.0))
	if typeof(clean.get("finished_at")) != TYPE_STRING:
		clean["finished_at"] = ""
	if typeof(clean.get("started_at")) != TYPE_STRING:
		clean["started_at"] = ""
	var raw_settings = clean.get("settings", {})
	var settings: Dictionary = raw_settings if typeof(raw_settings) == TYPE_DICTIONARY else {}
	clean["settings"] = {
		"extra_ink": bool(settings.get("extra_ink", false)),
		"text_scale": float(settings.get("text_scale", 1.0)),
	}
	var clean_wills: Array = []
	if typeof(clean.get("wills")) == TYPE_ARRAY:
		for raw_will in clean["wills"]:
			if typeof(raw_will) != TYPE_DICTIONARY:
				continue
			var w: Dictionary = raw_will
			clean_wills.append({
				"will": int(w.get("will", 1)),
				"title": str(w.get("title", "")),
				"targets": _int_array(w.get("targets", [])),
				"cleared": bool(w.get("cleared", false)),
				"stars": clampi(int(w.get("stars", 0)), 0, 3),
				"attempts": int(w.get("attempts", 0)),
				"first_seal_success": bool(w.get("first_seal_success", false)),
				"hints": int(w.get("hints", 0)),
				"measures": int(w.get("measures", 0)),
				"undo": int(w.get("undo", 0)),
				"clears": int(w.get("clears", 0)),
				"restarts": int(w.get("restarts", 0)),
				"fences": int(w.get("fences", 0)),
				"first_fence_sec": float(w.get("first_fence_sec", -1.0)),
				"seal_sec": float(w.get("seal_sec", -1.0)),
				"keyboard_events": int(w.get("keyboard_events", 0)),
				"pointer_events": int(w.get("pointer_events", 0)),
				"first_fail_code": str(w.get("first_fail_code", "")),
				"first_fail_reason": str(w.get("first_fail_reason", "")),
				"fail_reasons": _string_array(w.get("fail_reasons", [])),
			})
	clean["wills"] = clean_wills
	recompute_run(clean)
	return clean


static func _int_array(value) -> Array:
	var out: Array = []
	if typeof(value) == TYPE_ARRAY:
		for item in value:
			out.append(int(item))
	return out


static func _string_array(value) -> Array:
	var out: Array = []
	if typeof(value) == TYPE_ARRAY:
		for item in value:
			out.append(str(item))
	return out


static func _ensure_shape(data: Dictionary) -> void:
	if typeof(data.get("sessions")) != TYPE_ARRAY:
		data["sessions"] = []
	if not data.has("version"):
		data["version"] = VERSION
	if not data.has("next_session_id"):
		var max_id := 0
		for session in data["sessions"]:
			if typeof(session) == TYPE_DICTIONARY:
				max_id = maxi(max_id, int(session.get("id", 0)))
		data["next_session_id"] = max_id + 1


# ---------------------------------------------------------------- summary

static func summary_text(data: Dictionary) -> String:
	_ensure_shape(data)
	if data["sessions"].is_empty():
		return "아직 플레이 기록이 없어요.\n측량을 시작하면 이 기기에 자동으로 기록됩니다. 서버로 보내지 않아요."
	var lines := PackedStringArray()
	lines.append("네 개의 깃발 플레이 기록 (이 기기에만 저장)")
	var sessions: Array = data["sessions"]
	for s_index in range(sessions.size() - 1, -1, -1):
		var session = sessions[s_index]
		if typeof(session) != TYPE_DICTIONARY:
			continue
		lines.append("")
		lines.append(_session_line(session))
		var runs: Array = session.get("runs", [])
		if runs.is_empty():
			lines.append("  · 아직 실행 기록이 없어요.")
			continue
		for r_index in range(runs.size() - 1, -1, -1):
			var run = runs[r_index]
			if typeof(run) != TYPE_DICTIONARY:
				continue
			lines.append(_run_line(run, r_index + 1, runs.size()))
			var wills: Array = run.get("wills", [])
			if wills.is_empty():
				lines.append("    (아직 기록된 유언이 없어요)")
			for record in wills:
				if typeof(record) == TYPE_DICTIONARY:
					lines.append(_will_line(record))
	return "\n".join(lines)


static func _session_line(session: Dictionary) -> String:
	var runs: Array = session.get("runs", [])
	var completed_runs := 0
	var best_stars := 0
	var max_stars := 0
	for run in runs:
		if typeof(run) != TYPE_DICTIONARY:
			continue
		max_stars = maxi(max_stars, int(run.get("max_stars", 0)))
		best_stars = maxi(best_stars, int(run.get("total_stars", 0)))
		if bool(run.get("completed", false)):
			completed_runs += 1
	var when := str(session.get("started_at", ""))
	if when.length() >= 16:
		when = when.substr(0, 16)
	if runs.is_empty():
		return "■ %s · 시작 %s · 실행 0회 · 아직 측량 전" % [
			str(session.get("participant", "?")), when,
		]
	return "■ %s · 시작 %s · 실행 %d회 · 완주 %d회 · 최고 ★ %d / %d" % [
		str(session.get("participant", "?")), when, runs.size(), completed_runs, best_stars, max_stars,
	]


static func _run_line(run: Dictionary, number: int, _count: int) -> String:
	var status := "진행 중"
	if bool(run.get("completed", false)):
		status = "완주"
	elif bool(run.get("abandoned", false)):
		status = "중단"
	var settings: Dictionary = run.get("settings", {})
	var ink_text := "잉크 넉넉히" if bool(settings.get("extra_ink", false)) else "기본 잉크"
	var scale := float(settings.get("text_scale", 1.0))
	var scale_text := "글자 1.0배" if is_equal_approx(scale, 1.0) else ("글자 %.2f배" % scale)
	return "  · 실행 %d: ★ %d / %d · %d/%d 유언 · %s · %.1f초 · %s · %s" % [
		number, int(run.get("total_stars", 0)), int(run.get("max_stars", 0)),
		int(run.get("wills_completed", 0)), _will_target_count(run),
		status, float(run.get("active_sec", 0.0)), ink_text, scale_text,
	]


static func _will_target_count(run: Dictionary) -> int:
	var max_will := 0
	for record in run.get("wills", []):
		if typeof(record) == TYPE_DICTIONARY:
			max_will = maxi(max_will, int(record.get("will", 0)))
	# Normal runs know the total from max_stars / 3; restarts keep order anyway.
	var from_stars := int(run.get("max_stars", 0)) / 3
	if from_stars > 0:
		return from_stars
	return max_will


static func _will_line(record: Dictionary) -> String:
	var number := int(record.get("will", 0))
	var title := str(record.get("title", ""))
	var label := "%d번 유언" % number
	if not title.is_empty():
		label = title
	var star_text := "미완료"
	if bool(record.get("cleared", false)):
		var stars := clampi(int(record.get("stars", 0)), 0, 3)
		star_text = "★".repeat(stars) + "☆".repeat(3 - stars)
	var first_seal := "-"
	if bool(record.get("first_seal_success", false)):
		first_seal = "성공"
	elif bool(record.get("cleared", false)) or int(record.get("attempts", 0)) > 0:
		first_seal = "실패 후 성공" if bool(record.get("cleared", false)) else "실패"
	var line := "    - %s: %s · 첫 봉인 %s · 실패 %d · 힌트 %d · 측량 %d · 되돌리기 %d · 지우기 %d · 첫 울타리 %s · 봉인 %s · 입력 키 %d/포인터 %d" % [
		label, star_text, first_seal, int(record.get("attempts", 0)), int(record.get("hints", 0)),
		int(record.get("measures", 0)), int(record.get("undo", 0)), int(record.get("clears", 0)),
		_seconds_text(float(record.get("first_fence_sec", -1.0))),
		_seconds_text(float(record.get("seal_sec", -1.0))),
		int(record.get("keyboard_events", 0)), int(record.get("pointer_events", 0)),
	]
	var first_reason := str(record.get("first_fail_reason", ""))
	if not first_reason.is_empty():
		line += " · 첫 실패 사유: %s" % first_reason
	var restarts := int(record.get("restarts", 0))
	if restarts > 0:
		line += " · 레벨 다시 시작 %d회" % restarts
	return line


static func _seconds_text(value: float) -> String:
	if value < 0.0:
		return "-"
	return "%.1f초" % value
