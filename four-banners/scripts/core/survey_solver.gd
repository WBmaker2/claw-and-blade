class_name SurveySolver
extends RefCounted

## Pure grid logic for the survey puzzle. Fences live on tile edges; the river
## is a fixed blocked edge except at the bridge. No scene dependencies.

const COLS := SurveyData.COLS
const ROWS := SurveyData.ROWS
const TILE := SurveyData.TILE


static func vkey(x: int, y: int) -> Vector3i:
	return Vector3i(x, y, 0)


static func hkey(x: int, y: int) -> Vector3i:
	return Vector3i(x, y, 1)


static func is_river_edge(key: Vector3i, level: Dictionary) -> bool:
	var river: Dictionary = level.get("river", {})
	if river.is_empty():
		return false
	if key.z != 0:
		return false
	return key.x == int(river["x"]) and key.y != int(river["bridge_y"])


static func is_house_internal_edge(key: Vector3i, level: Dictionary) -> bool:
	for heir in level["heirs"]:
		var rect := SurveyData.house_rect(heir)
		if key.z == 0:
			if key.x == rect.position.x + 1 and key.y >= rect.position.y and key.y <= rect.position.y + 2:
				return true
		else:
			if key.y >= rect.position.y + 1 and key.y <= rect.position.y + 2 and key.x >= rect.position.x and key.x <= rect.position.x + 1:
				return true
	return false


static func is_placeable_edge(key: Vector3i, level: Dictionary) -> bool:
	if key.z == 0:
		if key.x < 1 or key.x >= COLS or key.y < 0 or key.y >= ROWS:
			return false
	else:
		if key.y < 1 or key.y >= ROWS or key.x < 0 or key.x >= COLS:
			return false
	if is_river_edge(key, level):
		return false
	if is_house_internal_edge(key, level):
		return false
	return true


static func edge_points(key: Vector3i) -> PackedVector2Array:
	if key.z == 0:
		return PackedVector2Array([
			Vector2(key.x * TILE, key.y * TILE),
			Vector2(key.x * TILE, (key.y + 1) * TILE),
		])
	return PackedVector2Array([
		Vector2(key.x * TILE, key.y * TILE),
		Vector2((key.x + 1) * TILE, key.y * TILE),
	])


static func neighbors(tile: Vector2i, fences: Dictionary, level: Dictionary) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if tile.x > 0:
		var key := vkey(tile.x, tile.y)
		if not fences.has(key) and not is_river_edge(key, level):
			result.append(tile + Vector2i.LEFT)
	if tile.x < COLS - 1:
		var key := vkey(tile.x + 1, tile.y)
		if not fences.has(key) and not is_river_edge(key, level):
			result.append(tile + Vector2i.RIGHT)
	if tile.y > 0:
		var key := hkey(tile.x, tile.y)
		if not fences.has(key):
			result.append(tile + Vector2i.UP)
	if tile.y < ROWS - 1:
		var key := hkey(tile.x, tile.y + 1)
		if not fences.has(key):
			result.append(tile + Vector2i.DOWN)
	return result


static func component_at(start: Vector2i, fences: Dictionary, level: Dictionary) -> Dictionary:
	if start.x < 0 or start.x >= COLS or start.y < 0 or start.y >= ROWS:
		return {"tiles": [], "area": 0, "houses": []}
	var visited := {start: true}
	var stack: Array[Vector2i] = [start]
	var tiles: Array[Vector2i] = []
	while not stack.is_empty():
		var tile: Vector2i = stack.pop_back()
		tiles.append(tile)
		for next in neighbors(tile, fences, level):
			if not visited.has(next):
				visited[next] = true
				stack.append(next)
	return {
		"tiles": tiles,
		"area": tiles.size(),
		"houses": _houses_in(tiles, level),
	}


static func components(fences: Dictionary, level: Dictionary) -> Array[Dictionary]:
	var visited: Dictionary = {}
	var result: Array[Dictionary] = []
	for y in ROWS:
		for x in COLS:
			var start := Vector2i(x, y)
			if visited.has(start):
				continue
			var stack: Array[Vector2i] = [start]
			visited[start] = true
			var tiles: Array[Vector2i] = []
			while not stack.is_empty():
				var tile: Vector2i = stack.pop_back()
				tiles.append(tile)
				for next in neighbors(tile, fences, level):
					if not visited.has(next):
						visited[next] = true
						stack.append(next)
			result.append({
				"tiles": tiles,
				"area": tiles.size(),
				"houses": _houses_in(tiles, level),
			})
	return result


static func seal(fences: Dictionary, level: Dictionary, targets: Dictionary) -> Dictionary:
	var comps := components(fences, level)
	var areas: Dictionary = {}
	for heir in level["heirs"]:
		areas[str(heir["id"])] = -1
	var shared: Array[Dictionary] = []
	var unclaimed_tiles := 0
	var unclaimed_components := 0
	var problem_tiles: Array[Vector2i] = []

	for comp in comps:
		var houses: Array = comp["houses"]
		if houses.is_empty():
			unclaimed_components += 1
			unclaimed_tiles += int(comp["area"])
			problem_tiles.append_array(comp["tiles"])
		elif houses.size() > 1:
			shared.append(comp)
			problem_tiles.append_array(comp["tiles"])
			for id in houses:
				areas[str(id)] = int(comp["area"])
		else:
			var id := str(houses[0])
			areas[id] = int(comp["area"])
			if areas[id] != int(targets.get(id, -1)):
				problem_tiles.append_array(comp["tiles"])

	var missing: Array[String] = []
	var wrong: Array[String] = []
	for heir in level["heirs"]:
		var id := str(heir["id"])
		if int(areas.get(id, -1)) < 0:
			missing.append(id)
		elif int(areas[id]) != int(targets.get(id, -1)):
			wrong.append(id)

	var ok := shared.is_empty() and unclaimed_components == 0 and missing.is_empty() and wrong.is_empty()
	var message := ""
	if ok:
		message = "유언대로 나뉘었습니다."
	elif not shared.is_empty():
		message = "한 땅에 집이 여러 채 있어요. 집 사이에 울타리를 그어요."
	elif unclaimed_components > 0:
		message = "집이 없는 땅이 %d칸 있어요. 모든 땅에 집이 하나씩 있어야 해요." % unclaimed_tiles
	elif not missing.is_empty():
		message = "집이 울타리로 나뉜 가문이 있어요. 집 안에는 울타리를 그을 수 없어요."
	else:
		message = "면적이 유언과 달라요. 가문별 칸 수를 다시 확인해요."

	return {
		"ok": ok,
		"components": comps,
		"areas": areas,
		"targets": targets,
		"shared": shared,
		"unclaimed_tiles": unclaimed_tiles,
		"unclaimed_components": unclaimed_components,
		"missing": missing,
		"wrong": wrong,
		"message": message,
		"problem_tiles": problem_tiles,
	}


static func _houses_in(tiles: Array[Vector2i], level: Dictionary) -> Array[String]:
	var tile_set: Dictionary = {}
	for tile in tiles:
		tile_set[tile] = true
	var result: Array[String] = []
	for heir in level["heirs"]:
		var rect := SurveyData.house_rect(heir)
		var inside := true
		for y in range(rect.position.y, rect.position.y + rect.size.y):
			for x in range(rect.position.x, rect.position.x + rect.size.x):
				if not tile_set.has(Vector2i(x, y)):
					inside = false
		if inside:
			result.append(str(heir["id"]))
	return result


static func area_text(areas: Dictionary, level: Dictionary, targets: Dictionary) -> String:
	var chunks := PackedStringArray()
	for heir in level["heirs"]:
		var id := str(heir["id"])
		var area := int(areas.get(id, -1))
		if area < 0:
			chunks.append("%s ?/%d" % [str(heir["name"]), int(targets.get(id, 0))])
		else:
			chunks.append("%s %d/%d" % [str(heir["name"]), area, int(targets.get(id, 0))])
	return " · ".join(chunks)
