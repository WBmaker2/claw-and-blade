extends Control

## Title screen for Four Banners: four claimants, one will, one survey.

const SURVEY_SCENE := "res://scenes/survey.tscn"

var _start_button: TextureButton
var _start_ring: PulseRing
var _settings: SettingsPanel
var _record_panel: RecordPanel
var _fade: ColorRect
var _starting := false
var _best_label: Label


func _ready() -> void:
	UI.text_scale = float(GameState.get_setting("text_scale", 1.0))
	UI.refresh_theme()
	theme = UI.theme()
	_build()
	GameState.settings_changed.connect(_on_settings_changed)
	Audio.play_music()


func _build() -> void:
	_add_background()
	_add_castle()
	_add_trees()
	_add_portraits()
	_add_table()
	_add_portrait_plates()
	_add_title()
	_add_start_button()
	_add_best_record()
	_add_footer()

	_settings = SettingsPanel.new()
	add_child(_settings)

	_record_panel = RecordPanel.new()
	add_child(_record_panel)

	_fade = ColorRect.new()
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0.02, 0.015, 0.01, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.visible = false
	add_child(_fade)

	if _start_button != null:
		_start_button.grab_focus()


func _add_background() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color("#101827"))
	gradient.set_color(1, Color("#7D4C32"))
	gradient.add_point(0.55, Color("#342A2E"))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 1280
	texture.height = 720
	texture.fill = GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	var rect := TextureRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)

	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 44:
		var star := ColorRect.new()
		star.color = Color(1.0, 0.92, 0.75, rng.randf_range(0.25, 0.7))
		star.size = Vector2(rng.randi_range(1, 3), rng.randi_range(1, 3))
		star.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(20, 330))
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(star)


func _add_castle() -> void:
	var castle := TextureRect.new()
	castle.texture = load("res://assets/art/world/castle_red.png")
	castle.position = Vector2(192, 18)
	castle.size = Vector2(896, 512)
	castle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	castle.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	castle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	castle.modulate = Color(0.92, 0.9, 0.95)
	castle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(castle)


func _tree_texture(column: int, row: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/art/world/trees_all.png")
	atlas.region = Rect2(column * 64, row * 64, 64, 64)
	return atlas


func _add_tree(column: int, row: int, x: float, y: float, scale: float = 2.0) -> void:
	var tree := TextureRect.new()
	tree.texture = _tree_texture(column, row)
	tree.position = Vector2(x, y)
	tree.size = Vector2(64, 64) * scale
	tree.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tree.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tree.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tree.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tree)


func _add_trees() -> void:
	_add_tree(0, 0, 18, 300)
	_add_tree(6, 0, 1088, 286)
	_add_tree(11, 0, 62, 432)
	_add_tree(15, 0, 1030, 424)
	_add_tree(2, 3, 190, 620, 1.5)
	_add_tree(8, 3, 1010, 620, 1.5)


func _add_portraits() -> void:
	var portraits := [
		["res://assets/art/characters/red.png", Vector2(58, 430), "세라", "붉은 가문", SurveyData.HOUSE_RED],
		["res://assets/art/characters/green.png", Vector2(198, 430), "엘린", "초록 가문", SurveyData.HOUSE_GREEN],
		["res://assets/art/characters/blue.png", Vector2(900, 430), "로한", "푸른 가문", SurveyData.HOUSE_BLUE],
		["res://assets/art/characters/yellow.png", Vector2(1040, 430), "아르투르", "왕실", SurveyData.HOUSE_YELLOW],
	]
	for data in portraits:
		var portrait := TextureRect.new()
		portrait.texture = load(str(data[0]))
		portrait.position = data[1]
		portrait.size = Vector2(128, 128)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(portrait)
		if not bool(GameState.get_setting("reduced_motion", false)):
			_bob(portrait, 3.0, 2.8 + float(portraits.find(data)) * 0.2)


func _add_portrait_plates() -> void:
	var plates := [
		[Vector2(58, 560), "세라", SurveyData.HOUSE_RED],
		[Vector2(198, 560), "엘린", SurveyData.HOUSE_GREEN],
		[Vector2(900, 560), "로한", SurveyData.HOUSE_BLUE],
		[Vector2(1040, 560), "아르투르", SurveyData.HOUSE_YELLOW],
	]
	for data in plates:
		var plate := Panel.new()
		plate.position = data[0]
		plate.size = Vector2(128, 28)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(data[2], 0.55)
		box.set_corner_radius_all(7)
		box.set_border_width_all(2)
		box.border_color = UI.GOLD_DARK
		plate.add_theme_stylebox_override("panel", box)
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(plate)
		var label := UI.label(str(data[1]), 15, UI.CREAM, true)
		label.position = Vector2(0, 2)
		label.size = Vector2(128, 24)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plate.add_child(label)


func _add_table() -> void:
	var stone := AtlasTexture.new()
	stone.atlas = load("res://assets/art/world/ground_all.png")
	stone.region = Rect2(64, 256, 64, 64)
	var floor_rect := TextureRect.new()
	floor_rect.texture = stone
	floor_rect.position = Vector2(0, 592)
	floor_rect.size = Vector2(1280, 128)
	floor_rect.stretch_mode = TextureRect.STRETCH_TILE
	floor_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_rect.modulate = Color(0.62, 0.56, 0.5)
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(floor_rect)

	var table := Panel.new()
	table.position = Vector2(292, 556)
	table.size = Vector2(696, 110)
	var table_box := StyleBoxFlat.new()
	table_box.bg_color = Color("#4A2E1E")
	table_box.set_corner_radius_all(6)
	table_box.set_border_width_all(3)
	table_box.border_color = Color("#2A1A10")
	table.add_theme_stylebox_override("panel", table_box)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(table)

	for y in [586, 620, 646]:
		var grain := ColorRect.new()
		grain.color = Color(0.95, 0.8, 0.6, 0.08)
		grain.position = Vector2(302, y)
		grain.size = Vector2(676, 2)
		grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(grain)

	var front := Panel.new()
	front.position = Vector2(292, 656)
	front.size = Vector2(696, 46)
	var front_box := StyleBoxFlat.new()
	front_box.bg_color = Color("#33200F")
	front_box.set_corner_radius_all(4)
	front.add_theme_stylebox_override("panel", front_box)
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(front)

	var scroll := TextureRect.new()
	scroll.texture = load("res://assets/art/icons/scroll.png")
	scroll.position = Vector2(356, 596)
	scroll.size = Vector2(56, 56)
	scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	scroll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scroll)

	var feather := TextureRect.new()
	feather.texture = load("res://assets/art/icons/feather.png")
	feather.position = Vector2(868, 596)
	feather.size = Vector2(56, 56)
	feather.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	feather.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	feather.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	feather.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(feather)


func _bob(node: Control, amount: float, duration: float) -> void:
	var tween := create_tween().set_loops()
	var start_y := node.position.y
	tween.tween_property(node, "position:y", start_y + amount, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "position:y", start_y, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _add_title() -> void:
	var banner := TextureRect.new()
	banner.texture = load("res://assets/art/gui/banner_wood_wide.png")
	banner.position = Vector2(352, 66)
	banner.size = Vector2(576, 192)
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner)

	var title := UI.outlined_label("네 개의 깃발", 68, UI.CREAM, UI.WOOD_DARK, 9, true)
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.add_child(title)

	var info_panel := Panel.new()
	info_panel.position = Vector2(340, 266)
	info_panel.size = Vector2(600, 132)
	var info_box := StyleBoxFlat.new()
	info_box.bg_color = Color(0.055, 0.035, 0.028, 0.86)
	info_box.set_corner_radius_all(12)
	info_box.set_border_width_all(2)
	info_box.border_color = Color(UI.GOLD, 0.45)
	info_panel.add_theme_stylebox_override("panel", info_box)
	info_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(info_panel)

	var subtitle := UI.label("유언장의 분수대로 영지를 나누는 측량 퍼즐", 26, UI.CREAM, true)
	subtitle.position = Vector2(240, 278)
	subtitle.size = Vector2(800, 40)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(subtitle)

	var hint := UI.label("울타리를 그어 네 가문의 땅을 나눠요", 17, Color(0.96, 0.9, 0.8), false)
	hint.position = Vector2(240, 320)
	hint.size = Vector2(800, 28)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)


func _add_start_button() -> void:
	_start_button = UI.texture_button(
		load("res://assets/art/gui/button_green_wide.png"),
		load("res://assets/art/gui/button_green_wide_pressed.png")
	)
	_start_button.position = Vector2(448, 468)
	_start_button.size = Vector2(384, 128)
	_start_button.pressed.connect(_start_game)
	add_child(_start_button)

	var label := UI.outlined_label("측량 시작", 36, UI.CREAM, UI.WOOD_DARK, 7, true)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_start_button.add_child(label)

	_start_ring = PulseRing.new()
	_start_ring.position = Vector2(440, 460)
	_start_ring.size = Vector2(400, 144)
	_start_ring.corner_radius = 18
	_start_ring.border_width = 5
	_start_ring.set_reduced_motion(bool(GameState.get_setting("reduced_motion", false)))
	add_child(_start_ring)
	_start_ring.set_active(true)

	var enter_hint := UI.label("Enter", 14, UI.MUTED, false)
	enter_hint.position = Vector2(448, 604)
	enter_hint.size = Vector2(384, 20)
	enter_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(enter_hint)


func _add_best_record() -> void:
	_best_label = UI.label("", 20, UI.GOLD_LIGHT, true)
	_best_label.position = Vector2(348, 362)
	_best_label.size = Vector2(584, 30)
	_best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_best_label)
	_refresh_best()


func _refresh_best() -> void:
	if GameState.best_stars <= 0:
		_best_label.text = "첫 측량을 시작하세요"
		_best_label.add_theme_color_override("font_color", Color(0.96, 0.9, 0.8))
	else:
		_best_label.text = "최고 기록  ★ %d / %d" % [GameState.best_stars, SurveyData.max_stars()]
		_best_label.add_theme_color_override("font_color", UI.GOLD_LIGHT)


func _add_footer() -> void:
	var record_button := UI.button("기록", false)
	record_button.position = Vector2(446, 632)
	record_button.size = Vector2(152, 50)
	record_button.add_theme_font_size_override("font_size", UI.s(22))
	record_button.pressed.connect(_open_record)
	add_child(record_button)

	var settings_button := UI.button("설정", false)
	settings_button.position = Vector2(608, 632)
	settings_button.size = Vector2(152, 50)
	settings_button.add_theme_font_size_override("font_size", UI.s(22))
	settings_button.pressed.connect(_open_settings)
	add_child(settings_button)

	var credit := UI.label("아트 · SPIRIT CLAW  Claw & Blade v3.0", 13, UI.MUTED, false)
	credit.position = Vector2(18, 692)
	credit.size = Vector2(520, 20)
	add_child(credit)

	var version := UI.label("v0.2  측량 퍼즐", 13, UI.MUTED, false)
	version.position = Vector2(862, 692)
	version.size = Vector2(400, 20)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)


func _open_settings() -> void:
	Audio.play_sfx("click")
	_settings.open()


func _open_record() -> void:
	Audio.play_sfx("click")
	_record_panel.open()


func _start_game() -> void:
	if _starting:
		return
	_starting = true
	PlayLog.start_session()
	Audio.play_sfx("click")
	Audio.play_music()
	_fade.visible = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.28)
	tween.tween_callback(func(): get_tree().change_scene_to_file(SURVEY_SCENE))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
		Audio.play_music()
	if _settings != null and _settings.visible:
		return
	if _record_panel != null and _record_panel.visible:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_start_game()


func _on_settings_changed() -> void:
	if _start_ring != null:
		_start_ring.set_reduced_motion(bool(GameState.get_setting("reduced_motion", false)))
