extends Node

## Local-only play-test log. Records one session per participant, one run per
## "측량 시작"/"다시 측량", and one will record per level. Stored as JSON in
## user://play_log.json. Nothing is sent over the network.

const PATH := "user://play_log.json"
const MAX_SESSIONS := 50

var data: Dictionary = {}
var _active_session: Dictionary = {}
var _active_run: Dictionary = {}
var _active_will: Dictionary = {}
var _clock_running := false
var _will_elapsed := 0.0
var _run_elapsed := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_data()


func load_data() -> void:
	data = PlayLogStore.empty_data()
	if FileAccess.file_exists(PATH):
		var file := FileAccess.open(PATH, FileAccess.READ)
		if file != null:
			data = PlayLogStore.parse(file.get_as_text())
			file.close()
	_clear_active()


func save_data() -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(PlayLogStore.to_json(data))
	file.close()


func _clear_active() -> void:
	_active_session = {}
	_active_run = {}
	_active_will = {}
	_clock_running = false
	_will_elapsed = 0.0
	_run_elapsed = 0.0


func _now() -> String:
	return Time.get_datetime_string_from_system(false, true)


func _trim_sessions() -> void:
	while data["sessions"].size() > MAX_SESSIONS:
		var removed = data["sessions"].pop_front()
		if typeof(removed) == TYPE_DICTIONARY and int(removed.get("id", -1)) == int(_active_session.get("id", -2)):
			_active_session = {}


# ---------------------------------------------------------------- sessions

func has_active_session() -> bool:
	return not _active_session.is_empty()


func active_participant() -> String:
	if _active_session.is_empty():
		return ""
	return str(_active_session.get("participant", ""))


## Called when "측량 시작" is pressed. A pending (zero-run) session is reused
## so a participant label prepared in the record panel sticks; otherwise a
## fresh participant session begins.
func _pending_session() -> bool:
	if _active_session.is_empty():
		return false
	var runs: Array = _active_session.get("runs", [])
	return runs.is_empty()


func start_session(participant: String = "") -> Dictionary:
	if _pending_session():
		if not participant.strip_edges().is_empty():
			_active_session["participant"] = participant.strip_edges()
		save_data()
		return _active_session
	_active_session = PlayLogStore.new_session(data, participant, _now())
	_trim_sessions()
	_active_run = {}
	_active_will = {}
	_clock_running = false
	save_data()
	return _active_session


## Creates (or reuses) a pending participant session from the record panel.
func begin_pending_session(participant: String = "") -> Dictionary:
	if _pending_session():
		if not participant.strip_edges().is_empty():
			_active_session["participant"] = participant.strip_edges()
		save_data()
		return _active_session
	_active_session = PlayLogStore.new_session(data, participant, _now())
	_trim_sessions()
	_active_run = {}
	_active_will = {}
	_clock_running = false
	save_data()
	return _active_session


## Explicit "새 참가자 기록 시작" button: always starts a fresh pending session.
## Refuses while a run is in progress so an active run can never be orphaned.
func force_new_pending_session(participant: String = "") -> Dictionary:
	if not _active_run.is_empty():
		return _active_session
	_active_session = PlayLogStore.new_session(data, participant, _now())
	_trim_sessions()
	_active_run = {}
	_active_will = {}
	_clock_running = false
	save_data()
	return _active_session


func set_participant(text: String) -> void:
	var label := text.strip_edges()
	if _active_session.is_empty():
		if label.is_empty():
			return
		begin_pending_session(label)
		return
	if label.is_empty():
		label = "P%d" % int(_active_session.get("id", 1))
	_active_session["participant"] = label
	save_data()


# ---------------------------------------------------------------- runs / wills

func begin_run(settings: Dictionary, max_stars: int) -> void:
	if _active_session.is_empty():
		_active_session = PlayLogStore.new_session(data, "", _now())
		_trim_sessions()
	_active_run = PlayLogStore.new_run(_active_session, settings, max_stars, _now())
	_active_will = {}
	_will_elapsed = 0.0
	_run_elapsed = 0.0
	_clock_running = false
	save_data()


func update_active_settings(settings: Dictionary) -> void:
	if _active_run.is_empty():
		return
	_active_run["settings"] = {
		"extra_ink": bool(settings.get("extra_ink", false)),
		"text_scale": float(settings.get("text_scale", 1.0)),
	}
	save_data()


func begin_will(index: int, title: String, targets: Array) -> void:
	if _active_run.is_empty():
		return
	_active_will = PlayLogStore.new_will(index + 1, title, targets)
	PlayLogStore.upsert_will(_active_run, _active_will)
	_will_elapsed = 0.0
	_clock_running = true
	save_data()


func set_clock_running(value: bool) -> void:
	_clock_running = value and not _active_will.is_empty() and not _active_run.is_empty()


func _process(delta: float) -> void:
	if not _clock_running or _active_run.is_empty() or _active_will.is_empty():
		return
	var tree := get_tree()
	if tree != null and tree.paused:
		return
	_will_elapsed += delta
	_run_elapsed += delta
	_active_run["active_sec"] = snappedf(_run_elapsed, 0.1)


func note_fence_added() -> void:
	if _active_will.is_empty():
		return
	if float(_active_will.get("first_fence_sec", -1.0)) < 0.0:
		_active_will["first_fence_sec"] = snappedf(_will_elapsed, 0.1)


func note_undo() -> void:
	if not _active_will.is_empty():
		_active_will["undo"] = int(_active_will.get("undo", 0)) + 1


func note_clear() -> void:
	if not _active_will.is_empty():
		_active_will["clears"] = int(_active_will.get("clears", 0)) + 1


func note_measure() -> void:
	if not _active_will.is_empty():
		_active_will["measures"] = int(_active_will.get("measures", 0)) + 1


func note_hint() -> void:
	if not _active_will.is_empty():
		_active_will["hints"] = int(_active_will.get("hints", 0)) + 1


func note_input(kind: String) -> void:
	if _active_will.is_empty() or not _clock_running:
		return
	if kind == "keyboard":
		_active_will["keyboard_events"] = int(_active_will.get("keyboard_events", 0)) + 1
	else:
		_active_will["pointer_events"] = int(_active_will.get("pointer_events", 0)) + 1


func note_seal_fail(code: String, reason: String) -> void:
	if _active_will.is_empty():
		return
	_active_will["attempts"] = int(_active_will.get("attempts", 0)) + 1
	if str(_active_will.get("first_fail_code", "")).is_empty():
		_active_will["first_fail_code"] = code
		_active_will["first_fail_reason"] = reason
	var reasons: Array = _active_will.get("fail_reasons", [])
	reasons.append(code)
	_active_will["fail_reasons"] = reasons
	PlayLogStore.recompute_run(_active_run)
	save_data()


func note_seal_success(stars: int, fences: int) -> void:
	if _active_will.is_empty():
		return
	_active_will["cleared"] = true
	_active_will["stars"] = clampi(stars, 1, 3)
	_active_will["first_seal_success"] = int(_active_will.get("attempts", 0)) == 0
	_active_will["fences"] = fences
	_active_will["seal_sec"] = snappedf(_will_elapsed, 0.1)
	PlayLogStore.recompute_run(_active_run)
	save_data()


## Ends the active run. Calling it twice (for example from "처음으로" after the
## final panel) is harmless.
func finish_run(completed: bool) -> void:
	if _active_run.is_empty():
		return
	_active_run["active_sec"] = snappedf(_run_elapsed, 0.1)
	PlayLogStore.finish_run(_active_run, completed, _now())
	_clock_running = false
	_active_run = {}
	_active_will = {}
	save_data()


func is_active_run() -> bool:
	return not _active_run.is_empty()


# ---------------------------------------------------------------- panel API

func summary_text() -> String:
	return PlayLogStore.summary_text(data)


func totals() -> Dictionary:
	return PlayLogStore.totals(data)


func copy_summary() -> bool:
	var text := summary_text()
	if DisplayServer.has_method("clipboard_set"):
		DisplayServer.clipboard_set(text)
		return true
	return false


func clear_all() -> void:
	data = PlayLogStore.empty_data()
	_clear_active()
	save_data()
