@tool
extends McpTestSuite

## Local play-log data model: sessions, runs, wills, totals, summary, JSON.

func suite_name() -> String:
	return "play_log"


func _cleared_will(number: int, title: String, stars: int) -> Dictionary:
	var record := PlayLogStore.new_will(number, title, [60, 30, 15, 15])
	record["cleared"] = true
	record["stars"] = stars
	return record


func test_empty_data_summary() -> void:
	var data := PlayLogStore.empty_data()
	var totals := PlayLogStore.totals(data)
	assert_eq(int(totals["sessions"]), 0)
	assert_eq(int(totals["runs"]), 0)
	assert_eq(int(totals["best_stars"]), 0)
	assert_true(PlayLogStore.summary_text(data).contains("아직 플레이 기록이 없어요"))
	assert_true(PlayLogStore.parse("").get("sessions") is Array)
	assert_eq((PlayLogStore.parse("not json")["sessions"] as Array).size(), 0)


func test_session_run_and_wills() -> void:
	var data := PlayLogStore.empty_data()
	var session := PlayLogStore.new_session(data, "", "2026-12-15 10:00:00")
	assert_eq(str(session["participant"]), "P1")
	assert_eq(int(data["next_session_id"]), 2)
	var second := PlayLogStore.new_session(data, "  5모둠  ", "2026-12-15 10:10:00")
	assert_eq(str(second["participant"]), "5모둠")
	assert_eq(int(second["id"]), 2)

	var run := PlayLogStore.new_run(session, {"extra_ink": true, "text_scale": 1.15}, 15, "2026-12-15 10:00:05")
	assert_eq(int(run["max_stars"]), 15)
	assert_true(bool(run["settings"]["extra_ink"]))
	assert_true(is_equal_approx(float(run["settings"]["text_scale"]), 1.15))

	var one := _cleared_will(1, "첫 번째 유언", 3)
	one["first_seal_success"] = true
	one["measures"] = 1
	one["first_fence_sec"] = 1.2
	one["seal_sec"] = 12.4
	one["keyboard_events"] = 15
	one["pointer_events"] = 2
	PlayLogStore.upsert_will(run, one)

	var two := _cleared_will(2, "두 번째 유언", 2)
	two["attempts"] = 1
	two["hints"] = 1
	two["first_fail_code"] = "shared"
	two["first_fail_reason"] = "한 땅에 집이 여러 채 있어요."
	two["fail_reasons"] = ["shared"]
	PlayLogStore.upsert_will(run, two)

	var three := PlayLogStore.new_will(3, "세 번째 유언", [60, 36, 12, 12])
	three["attempts"] = 1
	three["first_fail_code"] = "area"
	three["first_fail_reason"] = "면적이 유언과 달라요."
	PlayLogStore.upsert_will(run, three)

	assert_eq((run["wills"] as Array).size(), 3)
	assert_eq(int(run["total_stars"]), 5)
	assert_eq(int(run["wills_completed"]), 2)

	PlayLogStore.finish_run(run, false, "2026-12-15 10:01:00")
	assert_false(bool(run["completed"]))
	assert_true(bool(run["abandoned"]))
	assert_eq(str(run["finished_at"]), "2026-12-15 10:01:00")

	var totals := PlayLogStore.totals(data)
	assert_eq(int(totals["sessions"]), 2)
	assert_eq(int(totals["runs"]), 1)
	assert_eq(int(totals["completed_runs"]), 0)
	assert_eq(int(totals["best_total"]), 15)
	assert_eq(int(totals["best_stars"]), 5)


func test_restart_replaces_same_will() -> void:
	var data := PlayLogStore.empty_data()
	var session := PlayLogStore.new_session(data, "", "2026-12-15 10:00:00")
	var run := PlayLogStore.new_run(session, {}, 15, "2026-12-15 10:00:05")
	var first := PlayLogStore.new_will(1, "첫 번째 유언", [60, 30, 15, 15])
	first["cleared"] = true
	first["stars"] = 1
	PlayLogStore.upsert_will(run, first)
	# Pause menu "다시 측량" replaces the same will and counts the restart.
	var retry := PlayLogStore.new_will(1, "첫 번째 유언", [60, 30, 15, 15])
	retry["cleared"] = true
	retry["stars"] = 3
	PlayLogStore.upsert_will(run, retry)
	assert_eq((run["wills"] as Array).size(), 1)
	assert_eq(int(run["total_stars"]), 3)
	assert_eq(int(run["wills"][0]["restarts"]), 1)
	assert_eq(int(run["wills"][0]["stars"]), 3)


func test_summary_text_contents() -> void:
	var data := PlayLogStore.empty_data()
	var one := PlayLogStore.new_session(data, "P1", "2026-12-15 10:00:00")
	var run := PlayLogStore.new_run(one, {"extra_ink": true, "text_scale": 1.15}, 15, "2026-12-15 10:00:05")
	run["active_sec"] = 45.2
	var w1 := _cleared_will(1, "첫 번째 유언", 3)
	w1["first_seal_success"] = true
	w1["measures"] = 1
	w1["clears"] = 1
	w1["first_fence_sec"] = 1.2
	w1["seal_sec"] = 12.4
	w1["keyboard_events"] = 15
	w1["pointer_events"] = 2
	PlayLogStore.upsert_will(run, w1)
	var w2 := _cleared_will(2, "두 번째 유언", 2)
	w2["attempts"] = 1
	w2["first_fail_code"] = "shared"
	w2["first_fail_reason"] = "한 땅에 집이 여러 채 있어요."
	PlayLogStore.upsert_will(run, w2)
	PlayLogStore.finish_run(run, true, "2026-12-15 10:01:00")

	var newer := PlayLogStore.new_session(data, "P2", "2026-12-15 10:05:00")
	assert_eq(str(newer["participant"]), "P2")

	var text := PlayLogStore.summary_text(data)
	assert_true(text.contains("네 개의 깃발 플레이 기록"))
	assert_true(text.contains("■ P1 · 시작 2026-12-15 10:00 · 실행 1회 · 완주 1회 · 최고 ★ 5 / 15"))
	assert_true(text.contains("실행 1: ★ 5 / 15 · 2/5 유언 · 완주 · 45.2초 · 잉크 넉넉히 · 글자 1.15배"))
	assert_true(text.contains("첫 번째 유언: ★★★ · 첫 봉인 성공 · 실패 0 · 힌트 0 · 측량 1 · 되돌리기 0 · 지우기 1 · 첫 울타리 1.2초 · 봉인 12.4초 · 입력 키 15/포인터 2"))
	assert_true(text.contains("두 번째 유언: ★★☆ · 첫 봉인 실패 후 성공 · 실패 1 · 힌트 0"))
	assert_true(text.contains("첫 실패 사유: 한 땅에 집이 여러 채 있어요."))
	assert_true(text.contains("■ P2"))
	assert_true(text.contains("아직 실행 기록이 없어요."))
	assert_true(text.find("■ P2") < text.find("■ P1"), "newest session must be listed first")


func test_json_roundtrip_keeps_data() -> void:
	var data := PlayLogStore.empty_data()
	var session := PlayLogStore.new_session(data, "테스터", "2026-12-15 10:00:00")
	var run := PlayLogStore.new_run(session, {"extra_ink": false, "text_scale": 1.0}, 15, "2026-12-15 10:00:05")
	run["active_sec"] = 12.5
	var w1 := _cleared_will(1, "첫 번째 유언", 3)
	w1["fences"] = 21
	w1["seal_sec"] = 10.0
	w1["fail_reasons"] = ["shared", "area"]
	PlayLogStore.upsert_will(run, w1)
	PlayLogStore.finish_run(run, true, "2026-12-15 10:01:00")
	var json := PlayLogStore.to_json(data)
	var loaded := PlayLogStore.parse(json)
	var before := PlayLogStore.summary_text(data)
	var after := PlayLogStore.summary_text(loaded)
	assert_eq(before, after, "summary must survive JSON roundtrip")
	var totals := PlayLogStore.totals(loaded)
	assert_eq(int(totals["sessions"]), 1)
	assert_eq(int(totals["runs"]), 1)
	assert_eq(int(totals["completed_runs"]), 1)
	assert_eq(int(totals["best_stars"]), 3)
	assert_eq(int(totals["best_total"]), 15)
	var loaded_will: Dictionary = loaded["sessions"][0]["runs"][0]["wills"][0]
	assert_eq(int(loaded_will["fences"]), 21)
	assert_true(is_equal_approx(float(loaded_will["seal_sec"]), 10.0))
	assert_eq((loaded_will["fail_reasons"] as Array).size(), 2)


func test_corrupt_or_partial_file_is_sanitized() -> void:
	var raw := {
		"sessions": [
			{
				"id": 3,
				"participant": "P3",
				"runs": [
					{
						"max_stars": 15,
						"wills": [
							{"will": 2, "title": "두 번째 유언", "cleared": true, "stars": 99},
							"bad entry",
						],
					},
				],
			},
			"bad session",
		],
	}
	var clean := PlayLogStore.sanitize(raw)
	assert_eq((clean["sessions"] as Array).size(), 1)
	assert_eq(int(clean["next_session_id"]), 4)
	var run: Dictionary = clean["sessions"][0]["runs"][0]
	assert_eq(int(run["total_stars"]), 3, "stars are clamped to 0..3")
	assert_eq(int(run["wills_completed"]), 1)
	assert_eq((run["wills"] as Array).size(), 1)
	var will: Dictionary = run["wills"][0]
	assert_eq(int(will["stars"]), 3)
	assert_true(bool(run["settings"]["extra_ink"]) == false)
	assert_true(is_equal_approx(float(run["settings"]["text_scale"]), 1.0))
