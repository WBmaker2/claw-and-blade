@tool
extends McpTestSuite

## Guards against clipped Hangul on the screens this slice actually ships.

func suite_name() -> String:
	return "font"


func test_wave_strings_have_glyphs() -> void:
	var texts: Array[String] = []
	for wave in BanquetData.waves():
		for key in ["title", "note", "intro", "tip", "bottom_out", "success", "fail", "guest_name"]:
			texts.append(str(wave[key]))
		var names: PackedStringArray = wave["names"]
		for name in names:
			texts.append(str(name))
	texts.append_array([
		"왕의 만찬",
		"손님 수에 맞춰, 같은 비율로 한 상을 차려라",
		"4인분 조리법을 손님 수에 맞게 늘려요",
		"만찬 시작", "설정", "일시정지", "봉사하기", "힌트 보기",
		"접시 위: 0개", "첫 번째 상", "두 번째 상", "세 번째 상",
		"손님 4명 · 4인분 기준", "이번 상 ★☆☆", "오늘의 조리법", "4인분 기준",
		"빵", "고기", "포도", "버섯", "몫", "완벽한 만찬!", "훌륭한 만찬!", "따뜻한 만찬",
		"첫 시도 성공", "힌트", "최고 기록", "다시 차리기", "처음으로",
		"느긋한 만찬 — 시간 제한 없음", "움직임 줄이기", "글자 크게 (다음 화면부터)",
		"비율은 맞았어요", "재료의 비율이 맞지 않아요", "촛불이 다 타 버렸어요",
		"공작은 고기를 먹지 않아요. 버섯으로 차려요.",
		"아트 · SPIRIT CLAW  Claw & Blade v3.0", "교육용 프로토타입",
		"첫 만찬을 차려 보세요",
		"마우스·터치: + / -   ·   키보드: 1·2·3 더하기, Q·W·E 빼기, Enter 봉사, H 힌트, Esc 멈춤",
	])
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
