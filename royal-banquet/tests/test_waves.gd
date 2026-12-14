@tool
extends McpTestSuite

## Level data stays consistent: three waves, same ratio, clean scaling.

func suite_name() -> String:
	return "waves"


func test_three_waves() -> void:
	var waves := BanquetData.waves()
	assert_eq(waves.size(), 3, "the slice has exactly three courses")
	var expected_guests := [4, 8, 12]
	var expected_totals := [5, 10, 15]
	for i in waves.size():
		var wave: Dictionary = waves[i]
		assert_eq(int(wave["guests"]), expected_guests[i])
		assert_eq(int(wave["base"]), 4)
		var recipe := BanquetData.make_recipe(wave)
		assert_eq(recipe.total_parts(), 5)
		var target := recipe.target_counts(int(wave["guests"]))
		assert_eq(target.size(), 3)
		var sum := 0
		for value in target:
			sum += value
		assert_eq(sum, expected_totals[i])
		assert_eq(recipe.target_total(int(wave["guests"])), expected_totals[i])


func test_caps_allow_mistakes() -> void:
	var waves := BanquetData.waves()
	for wave in waves:
		var recipe := BanquetData.make_recipe(wave)
		var target := recipe.target_counts(int(wave["guests"]))
		var caps: PackedInt32Array = wave["caps"]
		assert_eq(caps.size(), 3)
		for i in 3:
			assert_gt(caps[i], target[i] - 1, "caps must allow at least the target")
			assert_true(caps[i] >= target[i], "cap below target would make a wave impossible")


func test_icons_and_labels() -> void:
	for wave in BanquetData.waves():
		var ids: PackedStringArray = wave["ids"]
		var names: PackedStringArray = wave["names"]
		var icons: PackedStringArray = wave["icons"]
		assert_eq(ids.size(), 3)
		assert_eq(names.size(), 3)
		assert_eq(icons.size(), 3)
		assert_false(str(wave["title"]).is_empty())
		assert_false(str(wave["note"]).is_empty())
		assert_false(str(wave["intro"]).is_empty())
		assert_false(str(wave["tip"]).is_empty())
		assert_false(str(wave["success"]).is_empty())
		for icon_path in icons:
			assert_true(FileAccess.file_exists(str(icon_path)), "missing icon: %s" % icon_path)


func test_third_course_is_mushroom() -> void:
	var waves := BanquetData.waves()
	var third: Dictionary = waves[2]
	var ids: PackedStringArray = third["ids"]
	var names: PackedStringArray = third["names"]
	assert_eq(str(ids[1]), BanquetData.MUSHROOM)
	assert_false(ids.has(BanquetData.MEAT))
	assert_eq(str(names[1]), "버섯")
	assert_contains(str(third["note"]), "버섯")


func test_targets_are_clean() -> void:
	var waves := BanquetData.waves()
	var recipe := BanquetData.make_recipe(waves[2])
	var target := recipe.target_counts(12)
	assert_eq(target[0], 6)
	assert_eq(target[1], 3)
	assert_eq(target[2], 6)
	var result := recipe.validate(target, 12)
	assert_true(bool(result["ok"]))
