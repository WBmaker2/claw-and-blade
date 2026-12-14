class_name SurveyMap
extends Control

## The 12 x 10 survey map: procedural grass, river/bridge, houses, fences, and
## pointer/touch input. Fences are owned here; the controller listens and seals.

signal fence_changed(key: Vector3i, added: bool)
signal fences_cleared
signal measure_requested(tile: Vector2i)
signal tile_hovered(tile: Vector2i)

const COLS := SurveyData.COLS
const ROWS := SurveyData.ROWS
const TILE := SurveyData.TILE
const MAP_SIZE := Vector2(COLS * TILE, ROWS * TILE)
const INVALID_EDGE := Vector3i(-1, -1, -1)
const INVALID_TILE := Vector2i(-1, -1)
const EDGE_HIT := 27.0
## Hover colours are deliberately not red: red means "error" elsewhere.
const HOVER_ADD := Color(0.98, 0.82, 0.38, 0.96)
const HOVER_REMOVE := Color(1.0, 0.72, 0.36, 0.98)
const HOVER_REMOVE_INNER := Color(1.0, 0.94, 0.78, 0.95)

var level: Dictionary = {}
var fences: Dictionary = {}
var mode := "fence"
var interactive := true
var reduced_motion := false

var highlight_tiles: Array = []
var alert_tiles: Array = []
var keyboard_active := false
var keyboard_tile := Vector2i(5, 5)

var _under: MapCanvas
var _over: MapCanvas
var _houses: Control
var _hover_edge := INVALID_EDGE
var _hover_tile := INVALID_TILE
var _drag_active := false
var _drag_add := true
var _stroke: Dictionary = {}


func _ready() -> void:
	custom_minimum_size = MAP_SIZE
	size = MAP_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_exited.connect(_on_mouse_exited)
	focus_mode = Control.FOCUS_NONE
	if level.is_empty():
		level = SurveyData.levels()[0]
		_build()


func set_level(data: Dictionary) -> void:
	level = data
	fences = {}
	highlight_tiles.clear()
	alert_tiles.clear()
	keyboard_active = false
	keyboard_tile = Vector2i(5, 5)
	_hover_edge = INVALID_EDGE
	_hover_tile = INVALID_TILE
	_drag_active = false
	_stroke.clear()
	_build()


func set_keyboard_cursor(tile: Vector2i, active: bool) -> void:
	keyboard_tile = Vector2i(clampi(tile.x, 0, COLS - 1), clampi(tile.y, 0, ROWS - 1))
	keyboard_active = active
	if active:
		_hover_edge = INVALID_EDGE
		_hover_tile = INVALID_TILE
	_queue_over()


func toggle_edge(key: Vector3i) -> bool:
	if not interactive or not SurveySolver.is_placeable_edge(key, level):
		return false
	_apply_edge(key, not fences.has(key))
	return true


func set_mode(value: String) -> void:
	mode = value
	_hover_edge = INVALID_EDGE
	if mode != "measure":
		highlight_tiles.clear()
		tile_hovered.emit(INVALID_TILE)
	mouse_default_cursor_shape = Control.CURSOR_CROSS if mode == "measure" else Control.CURSOR_ARROW
	_queue_all()


func set_interactive(value: bool) -> void:
	interactive = value
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	if not value:
		_hover_edge = INVALID_EDGE
		_hover_tile = INVALID_TILE
	_queue_all()


func set_reduced_motion(value: bool) -> void:
	reduced_motion = value


func set_fences(value: Dictionary) -> void:
	fences = value
	_queue_all()


func clear_fences() -> void:
	if fences.is_empty():
		return
	fences.clear()
	fences_cleared.emit()
	_queue_all()


func set_fence(key: Vector3i, value: bool, emit_change: bool = false) -> void:
	if value:
		if fences.has(key):
			return
		fences[key] = true
	else:
		if not fences.has(key):
			return
		fences.erase(key)
	if emit_change:
		fence_changed.emit(key, value)
	_queue_all()


func set_highlight(tiles: Array) -> void:
	highlight_tiles = tiles
	_queue_under()


func set_alert(tiles: Array) -> void:
	alert_tiles = tiles
	_queue_under()


func clear_alert() -> void:
	if alert_tiles.is_empty():
		return
	alert_tiles.clear()
	_queue_under()


# ---------------------------------------------------------------- input

func _gui_input(event: InputEvent) -> void:
	if not interactive:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed:
			_press(mouse.position)
		else:
			_release()
		accept_event()
	elif event is InputEventMouseMotion:
		_motion((event as InputEventMouseMotion).position)
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_press(touch.position)
		else:
			_release()
		accept_event()
	elif event is InputEventScreenDrag:
		_motion((event as InputEventScreenDrag).position)


func _press(pos: Vector2) -> void:
	if keyboard_active:
		keyboard_active = false
		_queue_over()
	if mode == "measure":
		var tile := _pick_tile(pos)
		if tile != INVALID_TILE:
			_hover_tile = tile
			_queue_over()
			measure_requested.emit(tile)
		return

	var key := _pick_edge(pos)
	if key == INVALID_EDGE:
		return
	_drag_active = true
	_drag_add = not fences.has(key)
	_stroke.clear()
	_hover_edge = key
	_apply_edge(key, _drag_add)
	_stroke[key] = true


func _release() -> void:
	_drag_active = false
	_stroke.clear()


func _motion(pos: Vector2) -> void:
	if keyboard_active:
		keyboard_active = false
		_queue_over()
	if mode == "measure":
		var tile := _pick_tile(pos)
		if tile != _hover_tile:
			_hover_tile = tile
			_queue_over()
			tile_hovered.emit(tile)
		mouse_default_cursor_shape = Control.CURSOR_CROSS if tile != INVALID_TILE else Control.CURSOR_ARROW
		return

	var key := _pick_edge(pos)
	if key != _hover_edge:
		_hover_edge = key
		_queue_over()
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if key != INVALID_EDGE else Control.CURSOR_ARROW
	if _drag_active and key != INVALID_EDGE and not _stroke.has(key):
		_apply_edge(key, _drag_add)
		_stroke[key] = true


func _on_mouse_exited() -> void:
	_hover_edge = INVALID_EDGE
	_hover_tile = INVALID_TILE
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	_queue_over()
	if mode == "measure":
		tile_hovered.emit(INVALID_TILE)


func _apply_edge(key: Vector3i, add: bool) -> void:
	var has := fences.has(key)
	if add == has:
		return
	if add:
		fences[key] = true
	else:
		fences.erase(key)
	fence_changed.emit(key, add)
	_queue_all()


func _pick_tile(pos: Vector2) -> Vector2i:
	if pos.x < 0.0 or pos.y < 0.0 or pos.x >= MAP_SIZE.x or pos.y >= MAP_SIZE.y:
		return INVALID_TILE
	return Vector2i(int(pos.x / TILE), int(pos.y / TILE))


func _pick_edge(pos: Vector2) -> Vector3i:
	if pos.x < 0.0 or pos.y < 0.0 or pos.x >= MAP_SIZE.x or pos.y >= MAP_SIZE.y:
		return INVALID_EDGE
	var x := int(pos.x / TILE)
	var y := int(pos.y / TILE)
	var lx := pos.x - x * TILE
	var ly := pos.y - y * TILE
	var dl := lx
	var dr := TILE - lx
	var dt := ly
	var db := TILE - ly
	var nearest := minf(minf(dl, dr), minf(dt, db))
	if nearest > EDGE_HIT:
		return INVALID_EDGE

	var key := INVALID_EDGE
	if dl <= dr and dl <= dt and dl <= db:
		if x <= 0:
			return INVALID_EDGE
		key = SurveySolver.vkey(x, y)
	elif dr <= dt and dr <= db:
		if x >= COLS - 1:
			return INVALID_EDGE
		key = SurveySolver.vkey(x + 1, y)
	elif dt <= db:
		if y <= 0:
			return INVALID_EDGE
		key = SurveySolver.hkey(x, y)
	else:
		if y >= ROWS - 1:
			return INVALID_EDGE
		key = SurveySolver.hkey(x, y + 1)

	if not SurveySolver.is_placeable_edge(key, level):
		return INVALID_EDGE
	return key


# ---------------------------------------------------------------- build

func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	_build_ground()

	_under = MapCanvas.new()
	_under.layer = MapCanvas.Layer.UNDER
	_under.map = self
	add_child(_under)

	_houses = Control.new()
	_houses.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_houses.size = MAP_SIZE
	add_child(_houses)
	_build_houses()

	_over = MapCanvas.new()
	_over.layer = MapCanvas.Layer.OVER
	_over.map = self
	add_child(_over)

	_queue_all()


func _build_ground() -> void:
	var grass := ColorRect.new()
	grass.color = Color("#6F8F4E")
	grass.size = MAP_SIZE
	grass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grass)

	var noise := FastNoiseLite.new()
	noise.seed = 4
	noise.frequency = 0.055
	var noise_texture := NoiseTexture2D.new()
	noise_texture.noise = noise
	noise_texture.width = 256
	noise_texture.height = 256
	noise_texture.seamless = true
	var texture_rect := TextureRect.new()
	texture_rect.texture = noise_texture
	texture_rect.size = MAP_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_TILE
	texture_rect.modulate = Color(0.12, 0.18, 0.08, 0.28)
	texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(texture_rect)

	var river: Dictionary = level.get("river", {})
	if not river.is_empty():
		var river_x := int(river["x"]) * TILE
		var widths := [26, 14, 4]
		var colors := [Color("#2F5E78"), Color("#3F7B96"), Color("#78B8CA")]
		for i in 3:
			var band := ColorRect.new()
			band.color = colors[i]
			band.position = Vector2(river_x - widths[i] * 0.5, 0)
			band.size = Vector2(widths[i], MAP_SIZE.y)
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(band)
		for y in range(18, int(MAP_SIZE.y), 46):
			var wave := ColorRect.new()
			wave.color = Color(0.75, 0.93, 0.98, 0.35)
			wave.position = Vector2(river_x - 7, y)
			wave.size = Vector2(14, 2)
			wave.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(wave)
		var bridge := TextureRect.new()
		bridge.texture = load("res://assets/art/world/bridge.png")
		bridge.position = Vector2(river_x - 96, int(river["bridge_y"]) * TILE)
		bridge.size = Vector2(192, 64)
		bridge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bridge.stretch_mode = TextureRect.STRETCH_SCALE
		bridge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bridge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bridge)


func _build_houses() -> void:
	for heir in level["heirs"]:
		var tile: Vector2i = heir["tile"]
		var house := TextureRect.new()
		house.texture = load(str(heir["house"]))
		house.position = Vector2(tile.x * TILE, tile.y * TILE)
		house.size = Vector2(128, 192)
		house.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		house.stretch_mode = TextureRect.STRETCH_SCALE
		house.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		house.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_houses.add_child(house)
		var badge := EmblemBadge.new()
		badge.setup(str(heir["id"]), 28.0)
		badge.position = Vector2(tile.x * TILE + 50, tile.y * TILE + 160)
		_houses.add_child(badge)



func _queue_all() -> void:
	_queue_under()
	_queue_over()


func _queue_under() -> void:
	if _under != null:
		_under.queue_redraw()


func _queue_over() -> void:
	if _over != null:
		_over.queue_redraw()


# ---------------------------------------------------------------- draw

func draw_under(canvas: Control) -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.12, 0.08, 0.05, 0.95), false, 4)
	for x in range(1, COLS):
		canvas.draw_line(Vector2(x * TILE, 0), Vector2(x * TILE, MAP_SIZE.y), Color(1.0, 0.96, 0.82, 0.13), 1.0)
	for y in range(1, ROWS):
		canvas.draw_line(Vector2(0, y * TILE), Vector2(MAP_SIZE.x, y * TILE), Color(1.0, 0.96, 0.82, 0.13), 1.0)

	for heir in level["heirs"]:
		var tile: Vector2i = heir["tile"]
		canvas.draw_rect(
			Rect2(Vector2(tile.x * TILE + 10, (tile.y + 3) * TILE - 12), Vector2(108, 16)),
			Color(0, 0, 0, 0.16)
		)

	for tile in highlight_tiles:
		canvas.draw_rect(
			Rect2(Vector2(tile.x * TILE, tile.y * TILE), Vector2(TILE, TILE)),
			Color(1.0, 0.82, 0.32, 0.22)
		)

	for tile in alert_tiles:
		canvas.draw_rect(
			Rect2(Vector2(tile.x * TILE, tile.y * TILE), Vector2(TILE, TILE)),
			Color(0.85, 0.2, 0.16, 0.26)
		)


func draw_over(canvas: Control) -> void:
	for key in fences:
		_draw_fence(canvas, key)
	if _hover_edge != INVALID_EDGE:
		var points := SurveySolver.edge_points(_hover_edge)
		if fences.has(_hover_edge):
			# Existing fence: warm orange + cream core reads as "remove", not error.
			canvas.draw_line(points[0], points[1], HOVER_REMOVE, 8.0)
			canvas.draw_line(points[0], points[1], HOVER_REMOVE_INNER, 2.5)
		else:
			canvas.draw_line(points[0], points[1], HOVER_ADD, 7.0)
	if mode == "measure" and _hover_tile != INVALID_TILE:
		canvas.draw_rect(
			Rect2(Vector2(_hover_tile.x * TILE, _hover_tile.y * TILE), Vector2(TILE, TILE)),
			Color(1.0, 0.84, 0.36, 0.95),
			false,
			3.0
		)
	if keyboard_active:
		_draw_keyboard_cursor(canvas)


func _draw_keyboard_cursor(canvas: Control) -> void:
	var origin := Vector2(keyboard_tile.x * TILE, keyboard_tile.y * TILE)
	canvas.draw_rect(Rect2(origin, Vector2(TILE, TILE)), Color(1.0, 0.92, 0.7, 0.10))
	canvas.draw_rect(Rect2(origin, Vector2(TILE, TILE)), Color(1.0, 0.94, 0.78, 0.95), false, 3.0)
	if mode == "measure":
		return
	var font := UI.bold()
	var label_size := UI.s(14)
	if keyboard_tile.y > 0:
		var north_key := SurveySolver.hkey(keyboard_tile.x, keyboard_tile.y)
		if SurveySolver.is_placeable_edge(north_key, level):
			canvas.draw_line(origin, origin + Vector2(TILE, 0), Color(1.0, 0.78, 0.32, 0.95), 6.0)
			_draw_key_label(canvas, font, origin + Vector2(3, -5), "Space", Color(1.0, 0.86, 0.45), label_size)
	if keyboard_tile.x > 0:
		var west_key := SurveySolver.vkey(keyboard_tile.x, keyboard_tile.y)
		if SurveySolver.is_placeable_edge(west_key, level):
			canvas.draw_line(origin, origin + Vector2(0, TILE), Color(0.55, 0.82, 0.98, 0.95), 6.0)
			_draw_key_label(canvas, font, origin + Vector2(5, 17), "Enter", Color(0.65, 0.88, 1.0), label_size)


func _draw_key_label(canvas: Control, font: Font, pos: Vector2, text: String, color: Color, font_size: int) -> void:
	var outline := Color(0.06, 0.04, 0.03, 0.95)
	canvas.draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, outline)
	canvas.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _draw_fence(canvas: Control, key: Vector3i) -> void:
	var points := SurveySolver.edge_points(key)
	canvas.draw_line(points[0] + Vector2(2, 2), points[1] + Vector2(2, 2), Color(0, 0, 0, 0.35), 7.0)
	canvas.draw_line(points[0], points[1], Color("#4A2E1E"), 6.0)
	canvas.draw_line(points[0], points[1], Color("#C89B5E"), 2.0)
	for point in points:
		canvas.draw_rect(Rect2(point - Vector2(4, 4), Vector2(8, 8)), Color("#33200F"))
		canvas.draw_rect(Rect2(point - Vector2(2, 2), Vector2(4, 4)), Color("#D9A441"))
