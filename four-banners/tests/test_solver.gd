@tool
extends McpTestSuite

## Fence/flood-fill/seal logic for all three wills.

func suite_name() -> String:
	return "solver"


func _add_v(fences: Dictionary, x: int, y0: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		fences[SurveySolver.vkey(x, y)] = true


func _add_h(fences: Dictionary, y: int, x0: int, x1: int) -> void:
	for x in range(x0, x1 + 1):
		fences[SurveySolver.hkey(x, y)] = true


func _fences_one() -> Dictionary:
	var fences: Dictionary = {}
	_add_v(fences, 6, 0, 9)
	_add_h(fences, 5, 6, 11)
	_add_v(fences, 9, 5, 9)
	return fences


func _fences_two() -> Dictionary:
	var fences: Dictionary = {}
	_add_v(fences, 9, 0, 9)
	_add_h(fences, 5, 6, 8)
	_add_h(fences, 5, 0, 2)
	_add_v(fences, 3, 5, 9)
	return fences


func _fences_three() -> Dictionary:
	var fences: Dictionary = {}
	_add_v(fences, 6, 0, 9)
	_add_h(fences, 6, 6, 11)
	_add_v(fences, 9, 6, 9)
	return fences


func _fences_four() -> Dictionary:
	var fences: Dictionary = {}
	_add_v(fences, 4, 0, 9)
	_add_v(fences, 8, 0, 9)
	_add_h(fences, 5, 8, 11)
	return fences


func _fences_five() -> Dictionary:
	var fences: Dictionary = {}
	_add_v(fences, 2, 0, 9)
	_add_v(fences, 7, 0, 9)
	_add_v(fences, 10, 0, 9)
	return fences


func test_no_fences_is_one_shared_plot() -> void:
	var level: Dictionary = SurveyData.levels()[0]
	var components := SurveySolver.components({}, level)
	assert_eq(components.size(), 1)
	assert_eq(int(components[0]["area"]), 120)
	var houses: Array = components[0]["houses"]
	assert_eq(houses.size(), 4)
	var result := SurveySolver.seal({}, level, SurveyData.targets(level))
	assert_false(bool(result["ok"]))
	var shared: Array = result["shared"]
	assert_gt(shared.size(), 0)


func test_first_will_solution() -> void:
	var level: Dictionary = SurveyData.levels()[0]
	var fences := _fences_one()
	var result := SurveySolver.seal(fences, level, SurveyData.targets(level))
	assert_true(bool(result["ok"]), str(result["message"]))
	assert_eq(int(result["areas"]["red"]), 60)
	assert_eq(int(result["areas"]["green"]), 30)
	assert_eq(int(result["areas"]["blue"]), 15)
	assert_eq(int(result["areas"]["yellow"]), 15)


func test_second_will_bridge_solution() -> void:
	var level: Dictionary = SurveyData.levels()[1]
	var fences := _fences_two()
	var result := SurveySolver.seal(fences, level, SurveyData.targets(level))
	assert_true(bool(result["ok"]), str(result["message"]))
	assert_eq(int(result["areas"]["red"]), 60)
	assert_eq(int(result["areas"]["green"]), 30)
	assert_eq(int(result["areas"]["blue"]), 15)
	assert_eq(int(result["areas"]["yellow"]), 15)
	# Red crosses the river only at the bridge row.
	assert_false(SurveySolver.is_river_edge(SurveySolver.vkey(6, 4), level))
	assert_true(SurveySolver.is_river_edge(SurveySolver.vkey(6, 3), level))
	assert_true(SurveySolver.is_river_edge(SurveySolver.vkey(6, 5), level))


func test_third_will_solution() -> void:
	var level: Dictionary = SurveyData.levels()[2]
	var fences := _fences_three()
	var result := SurveySolver.seal(fences, level, SurveyData.targets(level))
	assert_true(bool(result["ok"]), str(result["message"]))
	assert_eq(int(result["areas"]["green"]), 36)
	assert_eq(int(result["areas"]["blue"]), 12)
	assert_eq(int(result["areas"]["yellow"]), 12)


func test_fourth_will_solution() -> void:
	var level: Dictionary = SurveyData.levels()[3]
	var fences := _fences_four()
	for key in fences.keys():
		assert_true(SurveySolver.is_placeable_edge(key, level), "edge blocked: %s" % str(key))
	var result := SurveySolver.seal(fences, level, SurveyData.targets(level))
	assert_true(bool(result["ok"]), str(result["message"]))
	assert_eq(int(result["areas"]["red"]), 40)
	assert_eq(int(result["areas"]["green"]), 40)
	assert_eq(int(result["areas"]["blue"]), 20)
	assert_eq(int(result["areas"]["yellow"]), 20)


func test_fifth_will_solution() -> void:
	var level: Dictionary = SurveyData.levels()[4]
	var fences := _fences_five()
	for key in fences.keys():
		assert_true(SurveySolver.is_placeable_edge(key, level), "edge blocked: %s" % str(key))
	var result := SurveySolver.seal(fences, level, SurveyData.targets(level))
	assert_true(bool(result["ok"]), str(result["message"]))
	assert_eq(int(result["areas"]["red"]), 20)
	assert_eq(int(result["areas"]["green"]), 50)
	assert_eq(int(result["areas"]["blue"]), 30)
	assert_eq(int(result["areas"]["yellow"]), 20)


func test_wrong_area_is_reported() -> void:
	var level: Dictionary = SurveyData.levels()[0]
	var fences := _fences_one()
	fences.erase(SurveySolver.hkey(6, 5))
	fences.erase(SurveySolver.hkey(7, 5))
	fences.erase(SurveySolver.hkey(8, 5))
	fences.erase(SurveySolver.hkey(9, 5))
	fences.erase(SurveySolver.hkey(10, 5))
	fences.erase(SurveySolver.hkey(11, 5))
	var result := SurveySolver.seal(fences, level, SurveyData.targets(level))
	assert_false(bool(result["ok"]))
	var wrong: Array = result["wrong"]
	var problem_tiles: Array = result["problem_tiles"]
	assert_gt(wrong.size(), 0)
	assert_gt(problem_tiles.size(), 0)


func test_river_bridge_connectivity() -> void:
	var level: Dictionary = SurveyData.levels()[1]
	var components := SurveySolver.components({}, level)
	assert_eq(components.size(), 1, "the bridge keeps the two banks connected")
	assert_eq(int(components[0]["area"]), 120)
	var fenced: Dictionary = {SurveySolver.vkey(6, 4): true}
	var split := SurveySolver.components(fenced, level)
	assert_eq(split.size(), 2, "a fence on the bridge separates the banks")
	assert_eq(int(split[0]["area"]), 60)
	assert_eq(int(split[1]["area"]), 60)


func test_measure_component() -> void:
	var level: Dictionary = SurveyData.levels()[0]
	var component := SurveySolver.component_at(Vector2i(1, 1), _fences_one(), level)
	assert_eq(int(component["area"]), 60)
	var component_houses: Array = component["houses"]
	assert_eq(component_houses.size(), 1)
	assert_eq(str(component_houses[0]), "red")
	var small := SurveySolver.component_at(Vector2i(7, 5), _fences_one(), level)
	assert_eq(int(small["area"]), 15)
	var small_houses: Array = small["houses"]
	assert_eq(str(small_houses[0]), "blue")


func test_placeable_edges() -> void:
	var level: Dictionary = SurveyData.levels()[1]
	assert_true(SurveySolver.is_placeable_edge(SurveySolver.vkey(6, 4), level))
	assert_false(SurveySolver.is_placeable_edge(SurveySolver.vkey(6, 3), level))
	assert_false(SurveySolver.is_placeable_edge(SurveySolver.vkey(0, 3), level))
	assert_false(SurveySolver.is_placeable_edge(SurveySolver.hkey(0, 0), level))
	var house: Dictionary = level["heirs"][0]
	var tile: Vector2i = house["tile"]
	assert_false(SurveySolver.is_placeable_edge(SurveySolver.vkey(tile.x + 1, tile.y + 1), level))
	assert_true(SurveySolver.is_placeable_edge(SurveySolver.vkey(tile.x, tile.y + 1), level))
