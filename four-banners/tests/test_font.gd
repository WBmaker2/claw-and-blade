@tool
extends McpTestSuite

## Hangul coverage for the strings this survey actually shows.

func suite_name() -> String:
	return "font"


func test_will_and_ui_glyphs() -> void:
	var texts: Array[String] = []
	for level in SurveyData.levels():
		for key in ["title", "intro", "tip", "hint2", "bottom_out"]:
			texts.append(str(level[key]))
		for heir in level["heirs"]:
			texts.append(str(heir["name"]))
			texts.append(str(heir["family"]))
			texts.append(str(heir["clause"]))
	texts.append_array([
		"네 개의 깃발",
		"유언장의 분수대로 영지를 나누는 측량 퍼즐",
		"울타리를 그어 네 가문의 땅을 나눠요",
		"측량 시작", "설정", "첫 측량을 시작하세요", "최고 기록",
		"영주의 유언장", "전체 영지 120칸",
		"남은 땅은 앞 순서가 가져간 뒤의 땅이에요.",
		"집은 반드시 자기 땅 안에 있어야 해요.",
		"일시정지", "잠시 멈춤", "유언장을 다시 펼쳐요.",
		"다시 측량", "처음으로", "계속하기",
		"울타리", "측량", "되돌리기", "모두 지우기", "봉인하기", "힌트 보기",
		"바깥 경계는 이미 울타리예요. 안쪽 경계를 클릭하세요",
		"땅을 클릭해 넓이를 재요 (잉크 1)",
		"울타리 0개", "잉크 3 / 3", "1 / 3",
		"봉인 완료", "봉인이 풀렸어요",
		"네 가문의 땅이 유언대로 나뉘었습니다.",
		"측량 기록을 확인하고 울타리를 고쳐 보세요.",
		"다음 유언", "결과 보기", "다시 그어 보기",
		"같은 땅", "집을 찾지 못함", "맞음", "칸 / 목표", "칸 많음", "칸 모자람",
		"집이 한 땅에 없음",
		"측량 명인", "훌륭한 측량관", "마을의 측량관",
		"네 가문이 각자의 깃발을 세웠습니다.",
		"유언별 기록", "최고 기록  ★ 9 / 9",
		"잉크 넉넉히 — 측량 4회", "움직임 줄이기", "글자 크게 (다음 화면부터)",
		"마우스·터치: 경계 클릭/드래그 · 키보드: 방향키, Space/Enter 경계, M 측량, R 되돌리기, C 지우기, S 봉인, H 힌트, Esc 멈춤",
		"아트 · SPIRIT CLAW  Claw & Blade v3.0", "측량 퍼즐",
		"★", "☆", "·", "—",
		"기록", "플레이 기록", "참가자 번호", "새 참가자 기록 시작",
		"요약 복사", "기록 모두 지우기", "정말 지울까요? 한 번 더",
		"이 기기에만 저장 · 서버로 보내지 않아요 · 실명 대신 참가자 번호를 적어 주세요",
		"기록은 이 기기에만 저장돼요. 서버로 보내지 않아요.",
		"요약을 클립보드에 복사했어요. 안 되면 위 내용을 직접 선택해 복사하세요.",
		"자동 복사가 안 돼요. 위 내용을 직접 선택해 복사하세요.",
		"방패", "나뭇잎", "물결", "왕관",
		"네 번째 유언", "다섯 번째 유언", "★ 15 / 15", "최고 기록  ★ 15 / 15",
		"v0.2  측량 퍼즐",
	])
	# Also check every character used anywhere in scripts/ (including summary
	# strings built by PlayLogStore) so the release font subset never misses UI text.
	var queue: Array[String] = ["res://scripts"]
	while not queue.is_empty():
		var dir_path: String = queue.pop_back()
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var entry := dir.get_next()
		while entry != "":
			if dir.current_is_dir():
				if not entry.begins_with("."):
					queue.append(dir_path + "/" + entry)
			elif entry.ends_with(".gd"):
				var source := FileAccess.get_file_as_string(dir_path + "/" + entry)
				if not source.is_empty():
					texts.append(source)
			entry = dir.get_next()
		dir.list_dir_end()
	var fonts: Array[Font] = [UI.regular(), UI.bold()]
	for font in fonts:
		assert_true(font != null, "font failed to load")
		var missing: Dictionary = {}
		for text in texts:
			for i in text.length():
				var code := text.unicode_at(i)
				if code < 0x20 or code == 0x7F:
					continue
				if not font.has_char(code):
					missing[code] = true
		if not missing.is_empty():
			var sample := PackedStringArray()
			for code in missing.keys().slice(0, 12):
				sample.append("U+%04X %s" % [int(code), String.chr(int(code))])
			assert_true(false, "font is missing glyphs: " + ", ".join(sample))
