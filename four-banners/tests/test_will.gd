@tool
extends McpTestSuite

## Will data and target arithmetic.

func suite_name() -> String:
	return "will"


func test_five_levels() -> void:
	var levels := SurveyData.levels()
	assert_eq(levels.size(), 5)
	assert_eq(SurveyData.max_stars(), 15)
	assert_eq(SurveyData.COLS, 12)
	assert_eq(SurveyData.ROWS, 10)
	assert_eq(SurveyData.TOTAL, 120)
	for level in levels:
		var heirs: Array = level["heirs"]
		assert_eq(heirs.size(), 4)
		assert_false(str(level["title"]).is_empty())
		assert_false(str(level["intro"]).is_empty())
		assert_false(str(level["tip"]).is_empty())
		assert_false(str(level["hint2"]).is_empty())
		assert_false(str(level["bottom_out"]).is_empty())


func test_targets() -> void:
	var levels := SurveyData.levels()
	var one := SurveyData.targets(levels[0])
	assert_eq(int(one["red"]), 60)
	assert_eq(int(one["green"]), 30)
	assert_eq(int(one["blue"]), 15)
	assert_eq(int(one["yellow"]), 15)
	assert_eq(60 + 30 + 15 + 15, SurveyData.TOTAL)

	var two := SurveyData.targets(levels[1])
	assert_eq(int(two["red"]), 60)
	assert_eq(int(two["green"]), 30)
	assert_eq(int(two["blue"]), 15)
	assert_eq(int(two["yellow"]), 15)

	var three := SurveyData.targets(levels[2])
	assert_eq(int(three["red"]), 60)
	assert_eq(int(three["green"]), 36)
	assert_eq(int(three["blue"]), 12)
	assert_eq(int(three["yellow"]), 12)
	assert_eq(60 + 36 + 12 + 12, SurveyData.TOTAL)

	var four := SurveyData.targets(levels[3])
	assert_eq(int(four["red"]), 40)
	assert_eq(int(four["green"]), 40)
	assert_eq(int(four["blue"]), 20)
	assert_eq(int(four["yellow"]), 20)
	assert_eq(40 + 40 + 20 + 20, SurveyData.TOTAL)

	var five := SurveyData.targets(levels[4])
	assert_eq(int(five["red"]), 20)
	assert_eq(int(five["green"]), 50)
	assert_eq(int(five["blue"]), 30)
	assert_eq(int(five["yellow"]), 20)
	assert_eq(20 + 50 + 30 + 20, SurveyData.TOTAL)


func test_houses_inside_map() -> void:
	for level in SurveyData.levels():
		for heir in level["heirs"]:
			var rect := SurveyData.house_rect(heir)
			assert_true(rect.position.x >= 0)
			assert_true(rect.position.y >= 0)
			assert_true(rect.position.x + rect.size.x <= SurveyData.COLS)
			assert_true(rect.position.y + rect.size.y <= SurveyData.ROWS)
			assert_true(FileAccess.file_exists(str(heir["house"])))
			assert_true(FileAccess.file_exists(str(heir["portrait"])))


func test_river_only_on_second_will() -> void:
	var levels := SurveyData.levels()
	for i in [0, 2, 3, 4]:
		var river: Dictionary = levels[i]["river"]
		assert_true(river.is_empty(), "will %d should have no river" % (i + 1))
	assert_eq(SurveyData.river_x(levels[1]), 6)
	assert_eq(SurveyData.bridge_y(levels[1]), 4)


func test_each_house_has_unique_emblem() -> void:
	var ids: Array[String] = ["red", "green", "blue", "yellow"]
	var glyphs: Dictionary = {}
	for id in ids:
		var emblem := EmblemArt.glyph_name(id)
		assert_false(emblem.is_empty(), "emblem missing for %s" % id)
		glyphs[emblem] = true
	assert_eq(glyphs.size(), 4, "every house must have a distinct emblem")
	assert_eq(EmblemArt.glyph_name("red"), "방패")
	assert_eq(EmblemArt.glyph_name("green"), "나뭇잎")
	assert_eq(EmblemArt.glyph_name("blue"), "물결")
	assert_eq(EmblemArt.glyph_name("yellow"), "왕관")
