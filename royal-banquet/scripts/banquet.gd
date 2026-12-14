extends Control

## 왕의 만찬 — one polished banquet: three waves, one ratio, no quiz gates.
## The player reads the 4-serving recipe, scales it to the guest count, and
## plates the food. Every failure names the cause through the food itself.

const TITLE_SCENE := "res://scenes/title.tscn"
const WAVE_TIME := 110.0
const WORLD_WIDTH := 880.0
const SIDEBAR_X := 880.0

var _waves: Array[Dictionary] = []
var _wave_index := 0
var _recipe: BanquetRecipe
var _counts := PackedInt32Array([0, 0, 0])
var _caps := PackedInt32Array([4, 4, 4])
var _attempts := 0
var _hints := 0
var _total_hints := 0
var _wave_stars: Array[int] = []
var _first_try_flags: Array[bool] = []
var _time_left := WAVE_TIME
var _stuck_time := 0.0
var _running := false
var _wave_finished := false
var _result_shown := false
var _relaxed := false
var _reduced := false

var _world: Control
var _platters: Array[Platter] = []
var _recipe_card: RecipeCard
var _feedback: FeedbackBanner
var _candle: CandleTimer
var _submit: TextureButton
var _submit_ring: PulseRing
var _submit_label: Label
var _guest_label: Label
var _wave_label: Label
var _wave_sub: Label
var _total_label: Label
var _stars_label: Label
var _hint_button: Button
var _guest_ring: PulseRing
var _guest_nodes: Dictionary = {}
var _pause_menu: PauseMenu
var _settings: SettingsPanel
var _result: Control
var _result_stars: Label
var _result_stats: Label
var _result_title: Label
var _confetti: CPUParticles2D


func _ready() -> void:
	UI.text_scale = float(GameState.get_setting("text_scale", 1.0))
	UI.refresh_theme()
	theme = UI.theme()
	_relaxed = bool(GameState.get_setting("relaxed", false))
	_reduced = bool(GameState.get_setting("reduced_motion", false))
	_waves = BanquetData.waves()
	_build_world()
	_build_sidebar()
	_build_overlays()
	_start_wave(0)
	GameState.settings_changed.connect(_on_settings_changed)
	Audio.play_music()


# ---------------------------------------------------------------- world

func _build_world() -> void:
	_world = Control.new()
	_world.name = "World"
	_world.position = Vector2.ZERO
	_world.size = Vector2(WORLD_WIDTH, 720)
	_world.clip_contents = true
	_world.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_world)

	_add_sky(_world)
	_add_castle(_world)
	_add_trees(_world)
	_add_guests(_world)
	_add_portrait_ring()
	_add_table(_world)
	_add_platters(_world)
	_add_chef(_world)
	_add_cauldron(_world)
	_add_candle(_world)
	_add_world_header(_world)
	_add_feedback()


func _add_sky(parent: Control) -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color("#101827"))
	gradient.set_color(1, Color("#6E3E2C"))
	gradient.add_point(0.58, Color("#2D2430"))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 880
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
	parent.add_child(rect)

	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	for i in 30:
		var star := ColorRect.new()
		star.color = Color(1.0, 0.92, 0.75, rng.randf_range(0.2, 0.6))
		star.size = Vector2(rng.randi_range(1, 3), rng.randi_range(1, 3))
		star.position = Vector2(rng.randf_range(0, 880), rng.randf_range(20, 260))
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(star)


func _add_castle(parent: Control) -> void:
	var castle := UI_TEXTURE(parent, "res://assets/art/world/castle_red.png", Vector2(-10, 4), Vector2(896, 512))
	castle.modulate = Color(0.9, 0.88, 0.94)


func _add_trees(parent: Control) -> void:
	_add_tree(parent, 0, 0, Vector2(4, 226), 2.0)
	_add_tree(parent, 6, 0, Vector2(772, 206), 2.0)
	_add_tree(parent, 11, 0, Vector2(-18, 370), 1.6)
	_add_tree(parent, 15, 0, Vector2(820, 368), 1.6)


func _add_tree(parent: Control, column: int, row: int, pos: Vector2, scale_factor: float) -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/art/world/trees_all.png")
	atlas.region = Rect2(column * 64, row * 64, 64, 64)
	var tree := TextureRect.new()
	tree.texture = atlas
	tree.position = pos
	tree.size = Vector2(64, 64) * scale_factor
	tree.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tree.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tree.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tree.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tree)


func _add_guests(parent: Control) -> void:
	_guest_nodes["knight"] = _add_guest(parent, "res://assets/art/characters/knight.png", Vector2(148, 300), "기사 로한")
	_guest_nodes["king"] = _add_guest(parent, "res://assets/art/characters/king.png", Vector2(376, 292), "왕 아르투르")
	_guest_nodes["elf"] = _add_guest(parent, "res://assets/art/characters/elf.png", Vector2(602, 300), "공작 엘린")


func _add_guest(parent: Control, path: String, pos: Vector2, guest_name: String) -> TextureRect:
	var portrait := UI_TEXTURE(parent, path, pos, Vector2(128, 128))
	var plate := Panel.new()
	plate.position = Vector2(pos.x - 10, pos.y - 30)
	plate.size = Vector2(148, 26)
	var plate_box := StyleBoxFlat.new()
	plate_box.bg_color = Color(0.07, 0.045, 0.035, 0.88)
	plate_box.set_corner_radius_all(6)
	plate_box.set_border_width_all(1)
	plate_box.border_color = Color(UI.GOLD, 0.35)
	plate.add_theme_stylebox_override("panel", plate_box)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(plate)
	var label := UI.label(guest_name, 15, UI.CREAM, true)
	label.position = Vector2(pos.x - 10, pos.y - 29)
	label.size = Vector2(148, 24)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return portrait


func _add_table(parent: Control) -> void:
	var stone := AtlasTexture.new()
	stone.atlas = load("res://assets/art/world/ground_all.png")
	stone.region = Rect2(64, 256, 64, 64)
	var floor_rect := TextureRect.new()
	floor_rect.texture = stone
	floor_rect.position = Vector2(0, 468)
	floor_rect.size = Vector2(880, 252)
	floor_rect.stretch_mode = TextureRect.STRETCH_TILE
	floor_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_rect.modulate = Color(0.62, 0.56, 0.5)
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(floor_rect)

	var table := Panel.new()
	table.position = Vector2(18, 414)
	table.size = Vector2(844, 212)
	var table_box := StyleBoxFlat.new()
	table_box.bg_color = Color("#4A2E1E")
	table_box.set_corner_radius_all(6)
	table_box.set_border_width_all(3)
	table_box.border_color = Color("#28180D")
	table.add_theme_stylebox_override("panel", table_box)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(table)

	var runner := ColorRect.new()
	runner.color = Color(0.68, 0.2, 0.18, 0.28)
	runner.position = Vector2(44, 440)
	runner.size = Vector2(792, 28)
	runner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(runner)

	for y in [486, 520, 558, 590]:
		var grain := ColorRect.new()
		grain.color = Color(0.95, 0.8, 0.6, 0.07)
		grain.position = Vector2(28, y)
		grain.size = Vector2(824, 2)
		grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(grain)

	var front := Panel.new()
	front.position = Vector2(18, 626)
	front.size = Vector2(844, 94)
	var front_box := StyleBoxFlat.new()
	front_box.bg_color = Color("#33200F")
	front_box.set_corner_radius_all(4)
	front_box.border_width_top = 2
	front_box.border_color = Color("#1C1109")
	front.add_theme_stylebox_override("panel", front_box)
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(front)

	for x in [34, 838]:
		var leg := Panel.new()
		leg.position = Vector2(x, 700)
		leg.size = Vector2(18, 20)
		var leg_box := StyleBoxFlat.new()
		leg_box.bg_color = Color("#24150D")
		leg.add_theme_stylebox_override("panel", leg_box)
		leg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(leg)

	var cloth := Panel.new()
	cloth.position = Vector2(158, 402)
	cloth.size = Vector2(706, 300)
	var cloth_box := StyleBoxFlat.new()
	cloth_box.bg_color = Color("#5C2622")
	cloth_box.set_corner_radius_all(10)
	cloth_box.set_border_width_all(3)
	cloth_box.border_color = UI.GOLD_DARK
	cloth_box.shadow_color = Color(0, 0, 0, 0.3)
	cloth_box.shadow_size = 8
	cloth_box.shadow_offset = Vector2(0, 4)
	cloth.add_theme_stylebox_override("panel", cloth_box)
	cloth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(cloth)


func _add_platters(parent: Control) -> void:
	var positions := [Vector2(180, 420), Vector2(410, 420), Vector2(640, 420)]
	var titles := ["빵", "고기", "포도"]
	var icons := [
		"res://assets/art/food/bread.png",
		"res://assets/art/food/meat.png",
		"res://assets/art/food/grapes.png",
	]
	for i in 3:
		var platter := Platter.new()
		platter.setup(i, titles[i], icons[i], 9, _reduced)
		platter.position = positions[i]
		platter.add_requested.connect(_on_add.bind(i))
		platter.remove_requested.connect(_on_remove.bind(i))
		parent.add_child(platter)
		_platters.append(platter)


func _add_chef(parent: Control) -> void:
	var chef := UI_TEXTURE(parent, "res://assets/art/characters/chef.png", Vector2(8, 474), Vector2(128, 128))
	chef.modulate = Color(1.0, 0.98, 0.94)
	var label := UI.label("주방장", 15, UI.CREAM, true)
	label.position = Vector2(0, 594)
	label.size = Vector2(144, 22)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", UI.WOOD_DARK)
	parent.add_child(label)


func _add_cauldron(parent: Control) -> void:
	var cauldron := UI_TEXTURE(parent, "res://assets/art/tools/cauldron.png", Vector2(752, 248), Vector2(128, 128))
	cauldron.modulate = Color(0.95, 0.92, 0.88)
	var fire := UI_TEXTURE(parent, "res://assets/art/tools/fire.png", Vector2(784, 338), Vector2(64, 64))
	if not _reduced:
		var flicker := create_tween().set_loops()
		flicker.tween_property(fire, "scale", Vector2(1.08, 0.94), 0.28)
		flicker.tween_property(fire, "scale", Vector2(0.94, 1.06), 0.28)

	var steam := CPUParticles2D.new()
	steam.position = Vector2(816, 348)
	steam.amount = 10
	steam.lifetime = 2.6
	steam.direction = Vector2(0, -1)
	steam.spread = 18.0
	steam.gravity = Vector2(0, -6)
	steam.initial_velocity_min = 16.0
	steam.initial_velocity_max = 34.0
	steam.scale_amount_min = 0.4
	steam.scale_amount_max = 0.9
	steam.color = Color(1.0, 0.95, 0.86, 0.22)
	steam.texture = _soft_circle()
	steam.emitting = not _reduced
	parent.add_child(steam)


func _add_candle(parent: Control) -> void:
	_candle = CandleTimer.new()
	_candle.position = Vector2(758, 18)
	parent.add_child(_candle)
	_candle.set_relaxed(_relaxed)


func _add_world_header(parent: Control) -> void:
	var panel := Panel.new()
	panel.position = Vector2(20, 18)
	panel.size = Vector2(342, 76)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(UI.WOOD, 0.92)
	box.set_corner_radius_all(10)
	box.set_border_width_all(2)
	box.border_color = UI.GOLD_DARK
	panel.add_theme_stylebox_override("panel", box)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)

	_wave_label = UI.label("", 25, UI.CREAM, true)
	_wave_label.position = Vector2(16, 6)
	_wave_label.size = Vector2(310, 30)
	panel.add_child(_wave_label)
	_wave_sub = UI.label("", 15, Color(0.92, 0.86, 0.74), false)
	_wave_sub.position = Vector2(16, 42)
	_wave_sub.size = Vector2(310, 22)
	panel.add_child(_wave_sub)

	var pause := UI.button("일시정지", false)
	pause.position = Vector2(378, 32)
	pause.size = Vector2(132, 48)
	pause.add_theme_font_size_override("font_size", UI.s(17))
	pause.focus_mode = Control.FOCUS_NONE
	pause.pressed.connect(_open_pause)
	parent.add_child(pause)

	_stars_label = UI.label("", 18, UI.GOLD_LIGHT, true)
	_stars_label.position = Vector2(524, 44)
	_stars_label.size = Vector2(220, 26)
	parent.add_child(_stars_label)


func _add_feedback() -> void:
	_feedback = FeedbackBanner.new()
	_feedback.position = Vector2(248, 118)
	add_child(_feedback)


func _add_portrait_ring() -> void:
	_guest_ring = PulseRing.new()
	_guest_ring.size = Vector2(140, 140)
	_guest_ring.corner_radius = 70
	_guest_ring.border_width = 3
	_guest_ring.set_reduced_motion(_reduced)
	_world.add_child(_guest_ring)
	_guest_ring.set_active(false)


# ---------------------------------------------------------------- sidebar

func _build_sidebar() -> void:
	var sidebar := Control.new()
	sidebar.name = "Sidebar"
	sidebar.position = Vector2(SIDEBAR_X, 0)
	sidebar.size = Vector2(400, 720)
	add_child(sidebar)

	var background := Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#2A1A10")
	box.border_width_left = 3
	box.border_color = UI.GOLD_DARK
	background.add_theme_stylebox_override("panel", box)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sidebar.add_child(background)

	_recipe_card = RecipeCard.new()
	_recipe_card.position = Vector2(8, 12)
	_recipe_card.set_reduced_motion(_reduced)
	sidebar.add_child(_recipe_card)

	var guest_panel := Panel.new()
	guest_panel.position = Vector2(8, 404)
	guest_panel.size = Vector2(384, 72)
	var guest_box := StyleBoxFlat.new()
	guest_box.bg_color = UI.WOOD
	guest_box.set_corner_radius_all(10)
	guest_box.set_border_width_all(2)
	guest_box.border_color = UI.GOLD_DARK
	guest_panel.add_theme_stylebox_override("panel", guest_box)
	guest_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sidebar.add_child(guest_panel)

	_guest_label = UI.label("", 27, UI.CREAM, true)
	_guest_label.position = Vector2(18, 6)
	_guest_label.size = Vector2(348, 32)
	_guest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guest_panel.add_child(_guest_label)
	var guest_sub := UI.label("조리법은 4인분 기준", 14, Color(0.9, 0.84, 0.72), false)
	guest_sub.position = Vector2(18, 40)
	guest_sub.size = Vector2(348, 20)
	guest_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guest_panel.add_child(guest_sub)

	_total_label = UI.label("접시 위: 0개", 20, UI.CREAM, false)
	_total_label.position = Vector2(8, 482)
	_total_label.size = Vector2(384, 28)
	_total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sidebar.add_child(_total_label)

	_submit = UI.texture_button(
		load("res://assets/art/gui/button_green_wide.png"),
		load("res://assets/art/gui/button_green_wide_pressed.png")
	)
	_submit.position = Vector2(8, 516)
	_submit.size = Vector2(384, 128)
	_submit.name = "ServeButton"
	_submit.tooltip_text = "한 상을 손님께 낸다"
	_submit.pressed.connect(_on_submit)
	sidebar.add_child(_submit)

	_submit_label = UI.outlined_label("봉사하기", 33, UI.CREAM, UI.WOOD_DARK, 7, true)
	_submit_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_submit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_submit_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_submit.add_child(_submit_label)

	_submit_ring = PulseRing.new()
	_submit_ring.position = Vector2(0, 508)
	_submit_ring.size = Vector2(400, 144)
	_submit_ring.corner_radius = 18
	_submit_ring.border_width = 5
	_submit_ring.set_reduced_motion(_reduced)
	sidebar.add_child(_submit_ring)
	_submit_ring.set_active(false)

	_hint_button = UI.button("힌트 보기", false)
	_hint_button.position = Vector2(8, 650)
	_hint_button.custom_minimum_size = Vector2(384, 46)
	_hint_button.size = Vector2(384, 46)
	_hint_button.add_theme_font_size_override("font_size", UI.s(17))
	_hint_button.focus_mode = Control.FOCUS_NONE
	_hint_button.pressed.connect(_show_hint)
	sidebar.add_child(_hint_button)


# ---------------------------------------------------------------- overlays

func _build_overlays() -> void:
	_pause_menu = PauseMenu.new()
	_pause_menu.resume_requested.connect(_resume)
	_pause_menu.restart_requested.connect(_restart)
	_pause_menu.settings_requested.connect(_open_settings)
	_pause_menu.title_requested.connect(_go_title)
	add_child(_pause_menu)

	_settings = SettingsPanel.new()
	add_child(_settings)

	_result = Control.new()
	_result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result.visible = false
	_result.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_result)
	_build_result()

	_confetti = CPUParticles2D.new()
	_confetti.position = Vector2(640, 180)
	_confetti.amount = 32
	_confetti.lifetime = 1.8
	_confetti.one_shot = true
	_confetti.explosiveness = 0.9
	_confetti.direction = Vector2(0, 1)
	_confetti.spread = 70.0
	_confetti.gravity = Vector2(0, 320)
	_confetti.initial_velocity_min = 120.0
	_confetti.initial_velocity_max = 320.0
	_confetti.scale_amount_min = 2.0
	_confetti.scale_amount_max = 5.0
	_confetti.color = UI.GOLD_LIGHT
	_confetti.texture = _square_texture()
	_confetti.emitting = false
	_result.add_child(_confetti)


func _build_result() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.03, 0.02, 0.02, 0.76)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_result.add_child(overlay)

	var panel := Panel.new()
	panel.position = Vector2(230, 96)
	panel.size = Vector2(820, 528)
	var box := StyleBoxFlat.new()
	box.bg_color = UI.WOOD
	box.set_corner_radius_all(18)
	box.set_border_width_all(3)
	box.border_color = UI.GOLD
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 12
	box.shadow_offset = Vector2(0, 6)
	panel.add_theme_stylebox_override("panel", box)
	_result.add_child(panel)

	var paper := UI_TEXTURE(panel, "res://assets/art/gui/banner_paper_square.png", Vector2(26, 72), Vector2(384, 384), false)
	paper.modulate = Color(1.0, 0.98, 0.92)
	_result_title = UI.label("만찬 완성", 38, UI.INK, true)
	_result_title.position = Vector2(26, 108)
	_result_title.size = Vector2(384, 54)
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_result_title)

	_result_stars = UI.label("", 34, UI.GOLD_DARK, true)
	_result_stars.position = Vector2(26, 186)
	_result_stars.size = Vector2(384, 64)
	_result_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_result_stars)

	var paper_note := UI.label("왕과 손님이 만족했어요.\n따뜻한 한 상이 완성됐습니다.", 19, Color(UI.INK, 0.88), false, 320, HORIZONTAL_ALIGNMENT_CENTER)
	paper_note.position = Vector2(58, 284)
	paper_note.size = Vector2(320, 80)
	panel.add_child(paper_note)

	var record_title := UI.label("오늘의 기록", 26, UI.CREAM, true)
	record_title.position = Vector2(448, 64)
	record_title.size = Vector2(320, 36)
	panel.add_child(record_title)

	_result_stats = UI.label("", 21, UI.CREAM, false, 330)
	_result_stats.position = Vector2(448, 116)
	_result_stats.size = Vector2(330, 220)
	_result_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_result_stats)

	var replay := UI.button("다시 차리기", true)
	replay.position = Vector2(448, 356)
	replay.size = Vector2(320, 56)
	replay.pressed.connect(_restart)
	panel.add_child(replay)

	var home := UI.button("처음으로", false)
	home.position = Vector2(448, 424)
	home.size = Vector2(320, 56)
	home.pressed.connect(_go_title)
	panel.add_child(home)

	var small := UI.label("힌트를 쓰지 않고 첫 시도에 내면 별 3개를 받아요.", 14, UI.MUTED, false, 320)
	small.position = Vector2(448, 490)
	small.size = Vector2(320, 24)
	panel.add_child(small)


# ---------------------------------------------------------------- waves

func _start_wave(index: int, keep_attempts: bool = false) -> void:
	_wave_index = index
	var wave: Dictionary = _waves[index]
	_recipe = BanquetData.make_recipe(wave)
	_caps = wave["caps"]
	_counts = PackedInt32Array([0, 0, 0])
	if not keep_attempts:
		_attempts = 0
		_hints = 0
	_time_left = WAVE_TIME
	_stuck_time = 0.0
	_running = true
	_wave_finished = false
	_result_shown = false
	for i in 3:
		_platters[i].set_value(0, false)
		_platters[i].set_interactive(true)
		_platters[i].set_highlight(false)
	var names: PackedStringArray = wave["names"]
	var icons: PackedStringArray = wave["icons"]
	for i in 3:
		_platters[i].set_ingredient(names[i], icons[i])
	_recipe_card.set_recipe(_recipe, wave["icons"], wave["note"])
	_recipe_card.highlight(false)
	_feedback.hide_now()
	_feedback.show_message(str(wave["intro"]), "neutral")
	_wave_label.text = str(wave["title"])
	_wave_sub.text = "손님 %d명 · 4인분 기준" % int(wave["guests"])
	_guest_label.text = "손님 %d명" % int(wave["guests"])
	_total_label.text = "접시 위: 0개"
	_stars_label.text = "이번 상  ☆☆☆"
	_hint_button.text = "힌트 보기"
	_hint_button.disabled = false
	_submit_ring.set_active(false)
	_candle.set_relaxed(_relaxed)
	_candle.set_ratio(1.0)
	_highlight_guest(str(wave["guest_key"]))


func _highlight_guest(key: String) -> void:
	var positions := {
		"knight": Vector2(142, 294),
		"king": Vector2(370, 286),
		"elf": Vector2(596, 294),
	}
	var ring_pos: Vector2 = positions.get(key, Vector2(370, 286))
	_guest_ring.position = ring_pos
	_guest_ring.set_active(true)


func _on_add(index: int) -> void:
	if not _running or _wave_finished:
		return
	if _counts[index] >= _caps[index]:
		return
	_counts.set(index, _counts[index] + 1)
	_platters[index].set_value(_counts[index])
	Audio.play_sfx("add")
	_stuck_time = 0.0
	_update_total()


func _on_remove(index: int) -> void:
	if not _running or _wave_finished:
		return
	if _counts[index] <= 0:
		return
	_counts.set(index, _counts[index] - 1)
	_platters[index].set_value(_counts[index])
	Audio.play_sfx("remove")
	_stuck_time = 0.0
	_update_total()


func _update_total() -> void:
	var total := 0
	for value in _counts:
		total += value
	_total_label.text = "접시 위: %d개" % total
	_submit_ring.set_active(total > 0 and not _wave_finished)


func _on_submit() -> void:
	if not _running or _wave_finished:
		return
	var wave: Dictionary = _waves[_wave_index]
	var result := _recipe.validate(_counts, int(wave["guests"]))
	if bool(result["ok"]):
		_succeed(wave)
	else:
		_fail(wave, result)


func _succeed(wave: Dictionary) -> void:
	_wave_finished = true
	_running = false
	_stuck_time = 0.0
	_submit_ring.set_active(false)
	_recipe_card.highlight(false)
	_guest_ring.set_active(false)
	for platter in _platters:
		platter.set_interactive(false)
		platter.set_highlight(false)
	Audio.play_sfx("bell")
	Audio.play_sfx("success")

	var stars := 3
	if _attempts > 0 or _hints > 0:
		stars -= 1
	if _attempts >= 3 or _hints >= 2:
		stars -= 1
	if not _relaxed and _time_left < WAVE_TIME * 0.22:
		stars -= 1
	stars = clampi(stars, 1, 3)
	_wave_stars.append(stars)
	_first_try_flags.append(_attempts == 0 and _hints == 0)
	_stars_label.text = "이번 상  %s%s" % ["★".repeat(stars), "☆".repeat(3 - stars)]
	_stars_label.add_theme_color_override("font_color", UI.GOLD_LIGHT if stars == 3 else UI.CREAM)
	_feedback.show_message(str(wave["success"]), "good")
	_sparkle()

	var tween := create_tween()
	tween.tween_interval(1.7)
	tween.tween_callback(_advance_wave)


func _fail(wave: Dictionary, result: Dictionary) -> void:
	_attempts += 1
	_stuck_time = 0.0
	Audio.play_sfx("fail")
	_feedback.show_message(str(result["message"]), "bad")
	_shake()
	var deltas: PackedInt32Array = result["deltas"]
	var highlighted := 0
	for i in deltas.size():
		if deltas[i] != 0:
			_platters[i].set_highlight(true)
			highlighted += 1
	if highlighted > 0:
		var tween := create_tween()
		tween.tween_interval(1.6)
		tween.tween_callback(_clear_platter_highlights)
	if _attempts >= 2:
		_hint_button.text = "힌트 보기  ·  추천"


func _clear_platter_highlights() -> void:
	for platter in _platters:
		platter.set_highlight(false)


func _advance_wave() -> void:
	if _wave_index + 1 >= _waves.size():
		_show_result()
	else:
		_start_wave(_wave_index + 1)


func _on_timeout() -> void:
	if not _running or _wave_finished:
		return
	_running = false
	_wave_finished = true
	_attempts += 1
	_submit_ring.set_active(false)
	_guest_ring.set_active(false)
	for platter in _platters:
		platter.set_interactive(false)
	Audio.play_sfx("fail")
	_feedback.show_message("촛불이 다 타 버렸어요. 손님이 잠시 자리를 비웠어요. 다시 차려 볼까요?", "bad")
	var tween := create_tween()
	tween.tween_interval(1.9)
	tween.tween_callback(func(): _start_wave(_wave_index, true))


func _show_hint() -> void:
	if not _running or _wave_finished:
		return
	var wave: Dictionary = _waves[_wave_index]
	_hints += 1
	_total_hints += 1
	Audio.play_sfx("page")
	if _hints == 1:
		_feedback.show_message(str(wave["tip"]), "neutral")
		_recipe_card.highlight(true)
		var tween := create_tween()
		tween.tween_interval(2.6)
		tween.tween_callback(func(): _recipe_card.highlight(false))
	elif _hints == 2:
		var multiplier := int(wave["guests"]) / int(wave["base"])
		var first: int = _recipe.parts[0]
		_feedback.show_message(
			"빵부터 세어 볼까요? 4인분에 %d개니까, %d배면 %d개예요." % [first, multiplier, first * multiplier],
			"neutral"
		)
		_platters[0].set_highlight(true)
		var tween := create_tween()
		tween.tween_interval(2.6)
		tween.tween_callback(func(): _platters[0].set_highlight(false))
	else:
		var target := _recipe.target_counts(int(wave["guests"]))
		var chunks := PackedStringArray()
		for i in target.size():
			chunks.append("%s %d" % [_recipe.names[i], target[i]])
		_feedback.show_message("이번 상은 %s예요. 천천히 맞춰 보세요." % ", ".join(chunks), "neutral")
		for platter in _platters:
			platter.set_highlight(true)
		var tween := create_tween()
		tween.tween_interval(3.0)
		tween.tween_callback(func():
			for platter in _platters:
				platter.set_highlight(false)
		)
	_hint_button.text = "힌트 보기 (%d/3)" % _hints


func _process(delta: float) -> void:
	if not _running or _wave_finished or _result_shown:
		return
	if not _relaxed:
		_time_left = maxf(0.0, _time_left - delta)
		_candle.set_ratio(_time_left / WAVE_TIME)
		if _time_left <= 0.0:
			_on_timeout()
			return
	_stuck_time += delta
	if _stuck_time > 50.0 and _attempts > 0:
		_stuck_time = 0.0
		if _hints < 3:
			_show_hint()


func _on_settings_changed() -> void:
	_relaxed = bool(GameState.get_setting("relaxed", false))
	_reduced = bool(GameState.get_setting("reduced_motion", false))
	if _candle != null:
		_candle.set_relaxed(_relaxed)
		_candle.set_reduced_motion(_reduced)
	if _recipe_card != null:
		_recipe_card.set_reduced_motion(_reduced)
	for platter in _platters:
		platter.set_reduced_motion(_reduced)
	if _submit_ring != null:
		_submit_ring.set_reduced_motion(_reduced)
	if _guest_ring != null:
		_guest_ring.set_reduced_motion(_reduced)


# ---------------------------------------------------------------- results

func _show_result() -> void:
	_result_shown = true
	_running = false
	var total := 0
	for stars in _wave_stars:
		total += stars
	GameState.record_result(total)
	_result.visible = true
	_result.move_to_front()
	if total == 9:
		_result_title.text = "완벽한 만찬!"
	elif total >= 6:
		_result_title.text = "훌륭한 만찬!"
	else:
		_result_title.text = "따뜻한 만찬"
	_result_stars.text = "%s%s" % ["★".repeat(total), "☆".repeat(max(0, 9 - total))]
	_result_stats.text = "별  %d / 9\n\n첫 시도 성공  %d / 3\n힌트  %d번\n최고 기록  %d / 9" % [
		total,
		_count_first_try_clears(),
		_total_hints,
		GameState.best_stars,
	]
	Audio.play_sfx("bell")
	_confetti.restart()
	_confetti.emitting = true


func _count_first_try_clears() -> int:
	var count := 0
	for first_try in _first_try_flags:
		if first_try:
			count += 1
	return count


# ---------------------------------------------------------------- pause / scene

func _open_pause() -> void:
	if _result_shown:
		return
	Audio.play_sfx("click")
	_pause_menu.open()


func _resume() -> void:
	_pause_menu.close()


func _restart() -> void:
	get_tree().paused = false
	Audio.play_sfx("click")
	get_tree().reload_current_scene()


func _go_title() -> void:
	get_tree().paused = false
	Audio.play_sfx("click")
	get_tree().change_scene_to_file(TITLE_SCENE)


func _open_settings() -> void:
	Audio.play_sfx("click")
	_settings.open()


func _unhandled_input(event: InputEvent) -> void:
	if _result_shown:
		return
	if _settings != null and _settings.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _pause_menu.visible:
			_resume()
		else:
			_open_pause()
		return
	if not _running or _wave_finished:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_on_submit()
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		match key_event.keycode:
			KEY_1:
				_on_add(0)
			KEY_2:
				_on_add(1)
			KEY_3:
				_on_add(2)
			KEY_Q:
				_on_remove(0)
			KEY_W:
				_on_remove(1)
			KEY_E:
				_on_remove(2)
			KEY_H:
				_show_hint()


# ---------------------------------------------------------------- fx / helpers

func _shake() -> void:
	if _reduced:
		return
	var base := _world.position
	var tween := create_tween()
	tween.tween_property(_world, "position:x", base.x + 5.0, 0.045)
	tween.tween_property(_world, "position:x", base.x - 5.0, 0.045)
	tween.tween_property(_world, "position:x", base.x + 3.0, 0.045)
	tween.tween_property(_world, "position:x", base.x, 0.06)


func _sparkle() -> void:
	var particles := CPUParticles2D.new()
	particles.position = Vector2(440, 420)
	particles.amount = 24
	particles.lifetime = 0.9
	particles.one_shot = true
	particles.explosiveness = 0.85
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.gravity = Vector2(0, 120)
	particles.initial_velocity_min = 80.0
	particles.initial_velocity_max = 220.0
	particles.scale_amount_min = 1.5
	particles.scale_amount_max = 3.5
	particles.color = UI.GOLD_LIGHT
	particles.texture = _square_texture()
	_world.add_child(particles)
	particles.emitting = true
	var tween := create_tween()
	tween.tween_interval(1.2)
	tween.tween_callback(particles.queue_free)


func _soft_circle() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 0.8))
	gradient.set_color(1, Color(1, 1, 1, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 48
	texture.height = 48
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _square_texture() -> ImageTexture:
	var image := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)


func UI_TEXTURE(parent: Control, path: String, pos: Vector2, texture_size: Vector2, keep_aspect: bool = true) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(path)
	rect.position = pos
	rect.size = texture_size
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect
