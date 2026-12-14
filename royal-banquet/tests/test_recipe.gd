@tool
extends McpTestSuite

## Pure ratio/total validation. No scene, no autoloads.

func suite_name() -> String:
	return "recipe"


func _recipe() -> BanquetRecipe:
	return BanquetRecipe.new(
		PackedInt32Array([2, 1, 2]),
		4,
		PackedStringArray(["bread", "meat", "grapes"]),
		PackedStringArray(["빵", "고기", "포도"])
	)


func test_exact_four_servings() -> void:
	var recipe := _recipe()
	var result := recipe.validate(PackedInt32Array([2, 1, 2]), 4)
	assert_true(bool(result["ok"]), "2:1:2 should feed four")
	assert_eq(str(result["code"]), "OK")
	assert_eq(int(result["total"]), 5)
	assert_eq(int(result["target_total"]), 5)
	assert_true(bool(result["ratio_ok"]))
	assert_true(bool(result["total_ok"]))


func test_scaled_eight_and_twelve() -> void:
	var recipe := _recipe()
	var eight := recipe.validate(PackedInt32Array([4, 2, 4]), 8)
	assert_true(bool(eight["ok"]), "double ratio should feed eight")
	assert_eq(int(eight["target_total"]), 10)
	var twelve := recipe.validate(PackedInt32Array([6, 3, 6]), 12)
	assert_true(bool(twelve["ok"]), "triple ratio should feed twelve")
	assert_eq(int(twelve["target_total"]), 15)


func test_ratio_only_is_amount_error() -> void:
	var recipe := _recipe()
	var result := recipe.validate(PackedInt32Array([4, 2, 4]), 12)
	assert_false(bool(result["ok"]))
	assert_true(bool(result["ratio_ok"]), "4:2:4 is still 2:1:2")
	assert_false(bool(result["total_ok"]))
	assert_eq(str(result["code"]), "AMOUNT_LOW")
	assert_contains(str(result["message"]), "비율은 맞았어요")


func test_too_much_is_amount_high() -> void:
	var recipe := _recipe()
	var result := recipe.validate(PackedInt32Array([8, 4, 8]), 12)
	assert_false(bool(result["ok"]))
	assert_true(bool(result["ratio_ok"]))
	assert_eq(str(result["code"]), "AMOUNT_HIGH")
	assert_contains(str(result["message"]), "너무 많아요")


func test_right_total_wrong_ratio() -> void:
	var recipe := _recipe()
	var result := recipe.validate(PackedInt32Array([3, 1, 1]), 4)
	assert_false(bool(result["ok"]))
	assert_false(bool(result["ratio_ok"]))
	assert_true(bool(result["total_ok"]), "3 + 1 + 1 is five portions, not the right split")
	assert_eq(str(result["code"]), "RATIO")
	assert_contains(str(result["message"]), "양은 딱 맞았어요")
	assert_contains(str(result["message"]), "빵이")
	assert_contains(str(result["message"]), "포도")
	assert_false(str(result["message"]).contains("고기가"), "meat should not be blamed when it matches the target")
	assert_contains(str(result["message"]), "모자라요")


func test_wrong_total_and_ratio() -> void:
	var recipe := _recipe()
	var result := recipe.validate(PackedInt32Array([1, 1, 1]), 4)
	assert_false(bool(result["ok"]))
	assert_false(bool(result["ratio_ok"]))
	assert_false(bool(result["total_ok"]))
	assert_eq(str(result["code"]), "RATIO_AND_AMOUNT")


func test_zero_negative_and_bad_servings() -> void:
	var recipe := _recipe()
	var zero := recipe.validate(PackedInt32Array([0, 0, 0]), 4)
	assert_false(bool(zero["ok"]))
	assert_false(bool(zero["ratio_ok"]))
	var negative := recipe.validate(PackedInt32Array([-1, 2, 4]), 4)
	assert_eq(str(negative["code"]), "NEGATIVE")
	var bad_servings := recipe.validate(PackedInt32Array([2, 1, 2]), 6)
	assert_eq(str(bad_servings["code"]), "BAD_SERVINGS")
	assert_true(recipe.target_counts(6).is_empty())


func test_target_helpers() -> void:
	var recipe := _recipe()
	assert_eq(recipe.total_parts(), 5)
	assert_eq(recipe.multiplier_for(8), 2)
	assert_eq(recipe.multiplier_for(6), -1)
	assert_eq(str(recipe.ratio_text()), "2 : 1 : 2")
	assert_eq(str(recipe.target_text(8)), "빵 4, 고기 2, 포도 4")
	var target := recipe.target_counts(12)
	assert_eq(target.size(), 3)
	assert_eq(target[0], 6)
	assert_eq(target[1], 3)
	assert_eq(target[2], 6)


func test_mushroom_substitution() -> void:
	var recipe := BanquetRecipe.new(
		PackedInt32Array([2, 1, 2]),
		4,
		PackedStringArray(["bread", "mushroom", "grapes"]),
		PackedStringArray(["빵", "버섯", "포도"])
	)
	var result := recipe.validate(PackedInt32Array([6, 3, 6]), 12)
	assert_true(bool(result["ok"]))
	assert_eq(str(recipe.target_text(12)), "빵 6, 버섯 3, 포도 6")
