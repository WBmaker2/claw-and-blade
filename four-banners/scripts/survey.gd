extends Control

## Four Banners — survey controller. Three wills, one 12 x 10 estate, four
## claimant houses, a river bridge, and a seal report that explains the math.

const TITLE_SCENE := "res://scenes/title.tscn"
const INK_BASE := 3

var _levels: Array[Dictionary] = []
var _level_index := 0
var _level: Dictionary = {}
var _targets: Dictionary = {}
var _ink := INK_BASE
var _ink_max := INK_BASE
var _attempts := 0
var _hints := 0
var _measures := 0
var _level_stars: Array[int] = []
var _undo: Array[Dictionary] = []
var _running := false
var _modal_open := false
var _idle := 0.0
var _tool := "fence"
var _seal_success := false
var _seal_result: Dictionary = {}
var _keyboard_active := false
var _cursor_tile := Vector2i(5, 5)

var _map: SurveyMap
var _will: WillCard
var _feedback: FeedbackBanner
var _top_title: Label
var _level_count: Label
var _fence_label: Label
var _ink_label: Label
var _bottom_hint: Label
var _fence_tool: Button
var _measure_tool: Button
var _undo_button: Button
var _clear_button: Button
var _seal: TextureButton
var _seal_ring: PulseRing
var _hint_button: Button
var _hint_ring: PulseRing
var _pause_menu: PauseMenu
var _settings: SettingsPanel
var _record_panel: RecordPanel

var _seal_panel: Control
var _seal_title: Label
var _seal_sub: Label
var _seal_stars: Label
var _seal_rows: VBoxContainer
var _seal_note: Label
var _seal_button: Button

var _final_panel: Control
var _final_title: Label
var _final_stars: Label
var _final_rows: VBoxContainer
var _final_best: Label
var _final_again: Button


func _ready() -> void:
	UI.text_scale = float(GameState.get_setting("text_scale", 1.0))
	UI.refresh_theme()
	theme = UI.theme()
	_levels = SurveyData.levels()
	_build_map()
	_build_top_bar()
	_build_sidebar()
	_build_feedback()
	_build_modals()
	GameState.settings_changed.connect(_on_settings_changed)
	PlayLog.begin_run(GameState.settings, SurveyData.max_stars())
	_start_level(0)
	Audio.play_music()


# ---------------------------------------------------------------- layout

func _build_map() -> void:
	_map = SurveyMap.new()
	_map.position = Vector2(0, 40)
	_map.size = Vector2(768, 640)
	_map.fence_changed.connect(_on_fence_changed)
	_map.fences_cleared.connect(_on_fences_cleared)
	_map.measure_requested.connect(_on_measure)
	_map.tile_hovered.connect(_on_tile_hovered)
	_map.set_reduced_motion(bool(GameState.get_setting("reduced_motion", false)))
	add_child(_map)


func _build_top_bar() -> void:
	var panel := Panel.new()
	panel.position = Vector2.ZERO
	panel.size = Vector2(768, 40)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#24150D")
	box.border_width_bottom = 2
	box.border_color = UI.GOLD_DARK
	panel.add_theme_stylebox_override("panel", box)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

	_top_title = UI.label("첫 번째 유언", 20, UI.CREAM, true)
	_top_title.position = Vector2(16, 6)
	_top_title.size = Vector2(300, 28)
	panel.add_child(_top_title)

	_level_count = UI.label("1 / 3", 14, UI.MUTED, false)
	_level_count.position = Vector2(600, 11)
	_level_count.size = Vector2(52, 20)
	_level_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_level_count)

	var pause := UI.button("일시정지", false)
	pause.position = Vector2(662, 4)
	pause.custom_minimum_size = Vector2(94, 32)
	pause.size = Vector2(94, 32)
	pause.add_theme_font_size_override("font_size", UI.s(13))
	pause.focus_mode = Control.FOCUS_NONE
	pause.pressed.connect(_open_pause)
	panel.add_child(pause)

	var bottom := Panel.new()
	bottom.position = Vector2(0, 680)
	bottom.size = Vector2(768, 40)
	var bottom_box := StyleBoxFlat.new()
	bottom_box.bg_color = Color("#24150D")
	bottom_box.border_width_top = 2
	bottom_box.border_color = UI.GOLD_DARK
	bottom.add_theme_stylebox_override("panel", bottom_box)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom)

	_fence_label = UI.label("울타리 0개", 14, UI.CREAM, false)
	_fence_label.position = Vector2(14, 9)
	_fence_label.size = Vector2(104, 22)
	bottom.add_child(_fence_label)

	_ink_label = UI.label("잉크 3 / 3", 14, UI.GOLD_LIGHT, false)
	_ink_label.position = Vector2(116, 9)
	_ink_label.size = Vector2(112, 22)
	bottom.add_child(_ink_label)

	_bottom_hint = UI.label("바깥 경계는 이미 울타리예요. 안쪽 경계를 클릭하세요", 15, UI.MUTED, false)
	_bottom_hint.position = Vector2(236, 8)
	_bottom_hint.size = Vector2(520, 24)
	_bottom_hint.clip_text = true
	bottom.add_child(_bottom_hint)


func _build_sidebar() -> void:
	var panel := Panel.new()
	panel.position = Vector2(768, 0)
	panel.size = Vector2(512, 720)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#2A1A10")
	box.border_width_left = 3
	box.border_color = UI.GOLD_DARK
	panel.add_theme_stylebox_override("panel", box)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

	_will = WillCard.new()
	_will.position = Vector2(832, 12)
	add_child(_will)

	_fence_tool = UI.button("울타리", true)
	_fence_tool.position = Vector2(832, 404)
	_fence_tool.custom_minimum_size = Vector2(186, 52)
	_fence_tool.size = Vector2(186, 52)
	_fence_tool.add_theme_font_size_override("font_size", UI.s(18))
	_fence_tool.pressed.connect(_on_fence_tool)
	add_child(_fence_tool)

	_measure_tool = UI.button("측량 3", false)
	_measure_tool.position = Vector2(1030, 404)
	_measure_tool.custom_minimum_size = Vector2(186, 52)
	_measure_tool.size = Vector2(186, 52)
	_measure_tool.add_theme_font_size_override("font_size", UI.s(18))
	_measure_tool.pressed.connect(_on_measure_tool)
	add_child(_measure_tool)

	_undo_button = UI.button("되돌리기", false)
	_undo_button.position = Vector2(832, 464)
	_undo_button.custom_minimum_size = Vector2(186, 52)
	_undo_button.size = Vector2(186, 52)
	_undo_button.add_theme_font_size_override("font_size", UI.s(16))
	_undo_button.pressed.connect(_on_undo)
	add_child(_undo_button)

	_clear_button = UI.button("모두 지우기", false)
	_clear_button.position = Vector2(1030, 464)
	_clear_button.custom_minimum_size = Vector2(186, 52)
	_clear_button.size = Vector2(186, 52)
	_clear_button.add_theme_font_size_override("font_size", UI.s(16))
	_clear_button.pressed.connect(_on_clear)
	add_child(_clear_button)

	_seal = UI.texture_button(
		load("res://assets/art/gui/button_green_wide.png"),
		load("res://assets/art/gui/button_green_wide_pressed.png")
	)
	_seal.position = Vector2(832, 524)
	_seal.size = Vector2(384, 128)
	_seal.pressed.connect(_on_seal)
	add_child(_seal)

	var seal_label := UI.outlined_label("봉인하기", 32, UI.CREAM, UI.WOOD_DARK, 7, true)
	seal_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_seal.add_child(seal_label)

	_seal_ring = PulseRing.new()
	_seal_ring.position = Vector2(824, 516)
	_seal_ring.size = Vector2(400, 144)
	_seal_ring.corner_radius = 18
	_seal_ring.border_width = 5
	_seal_ring.set_reduced_motion(bool(GameState.get_setting("reduced_motion", false)))
	add_child(_seal_ring)
	_seal_ring.set_active(false)

	_hint_button = UI.button("힌트 보기", false)
	_hint_button.position = Vector2(832, 660)
	_hint_button.custom_minimum_size = Vector2(384, 52)
	_hint_button.size = Vector2(384, 52)
	_hint_button.add_theme_font_size_override("font_size", UI.s(17))
	_hint_button.focus_mode = Control.FOCUS_NONE
	_hint_button.pressed.connect(_on_hint)
	add_child(_hint_button)

	_hint_ring = PulseRing.new()
	_hint_ring.position = Vector2(828, 656)
	_hint_ring.size = Vector2(392, 60)
	_hint_ring.corner_radius = 12
	_hint_ring.border_width = 3
	_hint_ring.set_reduced_motion(bool(GameState.get_setting("reduced_motion", false)))
	add_child(_hint_ring)
	_hint_ring.set_active(false)


func _build_feedback() -> void:
	_feedback = FeedbackBanner.new()
	_feedback.position = Vector2(192, 76)
	add_child(_feedback)


func _build_modals() -> void:
	_pause_menu = PauseMenu.new()
	_pause_menu.resume_requested.connect(_resume)
	_pause_menu.restart_requested.connect(_restart_level)
	_pause_menu.record_requested.connect(_open_record)
	_pause_menu.settings_requested.connect(_open_settings)
	_pause_menu.title_requested.connect(_go_title)
	add_child(_pause_menu)

	_settings = SettingsPanel.new()
	add_child(_settings)

	_record_panel = RecordPanel.new()
	_record_panel.closed.connect(_on_record_closed)
	add_child(_record_panel)

	_build_seal_panel()
	_build_final_panel()


# ---------------------------------------------------------------- seal panel

func _build_seal_panel() -> void:
	_seal_panel = Control.new()
	_seal_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_seal_panel.visible = false
	_seal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_seal_panel)

	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.03, 0.02, 0.02, 0.74)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_seal_panel.add_child(overlay)

	var panel := Panel.new()
	panel.position = Vector2(280, 90)
	panel.size = Vector2(720, 540)
	panel.add_theme_stylebox_override("panel", _panel_style(UI.WOOD))
	_seal_panel.add_child(panel)

	_seal_title = UI.label("봉인 완료", 30, UI.CREAM, true)
	_seal_title.position = Vector2(40, 22)
	_seal_title.size = Vector2(640, 40)
	panel.add_child(_seal_title)

	_seal_sub = UI.label("", 15, Color(0.9, 0.84, 0.72), false)
	_seal_sub.position = Vector2(40, 62)
	_seal_sub.size = Vector2(640, 24)
	panel.add_child(_seal_sub)

	_seal_stars = UI.label("", 26, UI.GOLD_LIGHT, true)
	_seal_stars.position = Vector2(40, 88)
	_seal_stars.size = Vector2(640, 34)
	panel.add_child(_seal_stars)

	_seal_rows = VBoxContainer.new()
	_seal_rows.position = Vector2(40, 128)
	_seal_rows.size = Vector2(640, 248)
	_seal_rows.add_theme_constant_override("separation", 2)
	panel.add_child(_seal_rows)

	_seal_note = UI.label("", 15, UI.CREAM, false, 640)
	_seal_note.position = Vector2(40, 384)
	_seal_note.size = Vector2(640, 52)
	panel.add_child(_seal_note)

	_seal_button = UI.button("다음 유언", true)
	_seal_button.position = Vector2(200, 456)
	_seal_button.custom_minimum_size = Vector2(320, 56)
	_seal_button.size = Vector2(320, 56)
	_seal_button.pressed.connect(_seal_continue)
	panel.add_child(_seal_button)
	var self_path := _seal_button.get_path_to(_seal_button)
	_seal_button.focus_neighbor_top = self_path
	_seal_button.focus_neighbor_bottom = self_path
	_seal_button.focus_neighbor_left = self_path
	_seal_button.focus_neighbor_right = self_path
	_seal_button.focus_next = self_path
	_seal_button.focus_previous = self_path


func _show_seal(result: Dictionary, success: bool, stars: int) -> void:
	_seal_success = success
	_seal_result = result
	_seal_title.text = "봉인 완료" if success else "봉인이 풀렸어요"
	_seal_sub.text = "네 가문의 땅이 유언대로 나뉘었습니다." if success else "측량 기록을 확인하고 울타리를 고쳐 보세요."
	_seal_stars.text = "%s%s" % ["★".repeat(stars), "☆".repeat(3 - stars)] if success else ""
	_seal_stars.visible = success
	_clear_rows(_seal_rows)

	var shared_ids: Dictionary = {}
	for comp in result["shared"]:
		var houses: Array = comp["houses"]
		for id in houses:
			shared_ids[str(id)] = true
	var areas: Dictionary = result["areas"]
	var missing: Array = result["missing"]

	for heir in _level["heirs"]:
		var id := str(heir["id"])
		var area := int(areas.get(id, -1))
		var target := int(_targets.get(id, -1))
		var status := "맞음"
		var status_color := UI.GREEN_LIGHT
		if shared_ids.has(id):
			status = "같은 땅"
			status_color = UI.RED
		elif missing.has(id):
			status = "집을 찾지 못함"
			status_color = UI.RED
		elif area != target:
			if area > target:
				status = "%d칸 많음" % (area - target)
			else:
				status = "%d칸 모자람" % (target - area)
			status_color = UI.RED
		_seal_rows.add_child(_seal_row(heir, area, target, status, status_color))

	_seal_note.text = str(result["message"])
	_seal_button.text = "다시 그어 보기"
	if success:
		if _level_index + 1 < _levels.size():
			_seal_button.text = "다음 유언"
		else:
			_seal_button.text = "결과 보기"
	_seal_panel.visible = true
	_seal_panel.move_to_front()
	_seal_button.grab_focus()
	_modal_open = true
	_map.set_interactive(false)


func _seal_row(heir: Dictionary, area: int, target: int, status: String, status_color: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(640, 60)
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bar := ColorRect.new()
	bar.color = heir["color"]
	bar.custom_minimum_size = Vector2(6, 56)
	row.add_child(bar)

	var portrait := TextureRect.new()
	portrait.texture = load(str(heir["portrait"]))
	portrait.custom_minimum_size = Vector2(52, 52)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(portrait)

	var badge := EmblemBadge.new()
	badge.setup(str(heir["id"]), 28.0)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(badge)

	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 0)
	row.add_child(text)
	var name_label := UI.label("%s · %s" % [str(heir["family"]), str(heir["name"])], 18, UI.CREAM, true)
	text.add_child(name_label)
	var area_text := "집이 한 땅에 없음"
	if area >= 0:
		area_text = "%d칸 / 목표 %d칸" % [area, target]
	var area_label := UI.label(area_text, 14, Color(0.9, 0.84, 0.72), false)
	text.add_child(area_label)

	var status_label := UI.label(status, 15, status_color, true)
	status_label.custom_minimum_size = Vector2(160, 40)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(status_label)
	return row


func _clear_rows(container: VBoxContainer) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _seal_continue() -> void:
	if _seal_success:
		_seal_panel.visible = false
		_modal_open = false
		if _level_index + 1 < _levels.size():
			_start_level(_level_index + 1)
		else:
			_show_final()
	else:
		_seal_panel.visible = false
		_modal_open = false
		_running = true
		_map.set_interactive(true)
		_map.set_highlight([])
		PlayLog.set_clock_running(true)
		_update_hud()
	Audio.play_sfx("click")


# ---------------------------------------------------------------- final panel

func _build_final_panel() -> void:
	_final_panel = Control.new()
	_final_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_final_panel.visible = false
	_final_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_final_panel)

	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.03, 0.02, 0.02, 0.78)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_final_panel.add_child(overlay)

	var panel := Panel.new()
	panel.position = Vector2(260, 100)
	panel.size = Vector2(760, 520)
	panel.add_theme_stylebox_override("panel", _panel_style(UI.WOOD))
	_final_panel.add_child(panel)

	var paper := TextureRect.new()
	paper.texture = load("res://assets/art/gui/banner_paper_square.png")
	paper.position = Vector2(24, 68)
	paper.size = Vector2(320, 320)
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(paper)

	_final_title = UI.label("측량 완료", 34, UI.INK, true)
	_final_title.position = Vector2(24, 100)
	_final_title.size = Vector2(320, 48)
	_final_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_final_title)

	_final_stars = UI.label("", 30, UI.GOLD_DARK, true)
	_final_stars.position = Vector2(24, 164)
	_final_stars.size = Vector2(320, 52)
	_final_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_final_stars)

	var paper_note := UI.label("네 가문이 각자의 깃발을 세웠습니다.", 16, Color(UI.INK, 0.92), false, 300, HORIZONTAL_ALIGNMENT_CENTER)
	paper_note.position = Vector2(34, 244)
	paper_note.size = Vector2(300, 56)
	panel.add_child(paper_note)

	var record_title := UI.label("유언별 기록", 23, UI.CREAM, true)
	record_title.position = Vector2(384, 56)
	record_title.size = Vector2(330, 32)
	panel.add_child(record_title)

	_final_rows = VBoxContainer.new()
	_final_rows.position = Vector2(384, 96)
	_final_rows.size = Vector2(340, 206)
	_final_rows.add_theme_constant_override("separation", 2)
	panel.add_child(_final_rows)

	_final_best = UI.label("", 17, UI.GOLD_LIGHT, true)
	_final_best.position = Vector2(384, 310)
	_final_best.size = Vector2(340, 28)
	panel.add_child(_final_best)

	_final_again = UI.button("다시 측량", true)
	_final_again.position = Vector2(384, 354)
	_final_again.custom_minimum_size = Vector2(160, 54)
	_final_again.size = Vector2(160, 54)
	_final_again.pressed.connect(_restart_run)
	panel.add_child(_final_again)

	var home := UI.button("처음으로", false)
	home.position = Vector2(564, 354)
	home.custom_minimum_size = Vector2(160, 54)
	home.size = Vector2(160, 54)
	home.pressed.connect(_go_title)
	panel.add_child(home)
	var self_again := _final_again.get_path_to(_final_again)
	_final_again.focus_neighbor_top = self_again
	_final_again.focus_neighbor_bottom = self_again
	_final_again.focus_neighbor_left = self_again
	_final_again.focus_neighbor_right = _final_again.get_path_to(home)
	_final_again.focus_next = _final_again.get_path_to(home)
	_final_again.focus_previous = _final_again.get_path_to(home)
	home.focus_neighbor_top = self_again
	home.focus_neighbor_bottom = self_again
	home.focus_neighbor_left = home.get_path_to(_final_again)
	home.focus_neighbor_right = home.get_path_to(home)
	home.focus_next = home.get_path_to(_final_again)
	home.focus_previous = home.get_path_to(_final_again)



func _show_final() -> void:
	_final_panel.visible = true
	_final_panel.move_to_front()
	_modal_open = true
	_running = false
	var total := 0
	for stars in _level_stars:
		total += stars
	var max_stars := SurveyData.max_stars()
	GameState.record_result(total)
	PlayLog.finish_run(true)
	if total >= max_stars:
		_final_title.text = "측량 명인"
	elif total >= int(ceil(float(max_stars) * 2.0 / 3.0)):
		_final_title.text = "훌륭한 측량관"
	else:
		_final_title.text = "마을의 측량관"
	_final_stars.text = "★ %d / %d" % [total, max_stars]
	_clear_rows(_final_rows)
	for i in _levels.size():
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(340, 36)
		var label := UI.label(str(_levels[i]["title"]), 16, UI.CREAM, false)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)
		var stars := 0
		if i < _level_stars.size():
			stars = _level_stars[i]
		var star_label := UI.label("%s%s" % ["★".repeat(stars), "☆".repeat(3 - stars)], 20, UI.GOLD_LIGHT, true)
		star_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(star_label)
		_final_rows.add_child(row)
	_final_best.text = "최고 기록  ★ %d / %d" % [GameState.best_stars, max_stars]
	if _final_again != null:
		_final_again.grab_focus()
	Audio.play_sfx("bell")


func _panel_style(bg: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_corner_radius_all(18)
	box.set_border_width_all(3)
	box.border_color = UI.GOLD
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 12
	box.shadow_offset = Vector2(0, 6)
	return box


# ---------------------------------------------------------------- level flow

func _start_level(index: int) -> void:
	_level_index = index
	_level = _levels[index]
	_targets = SurveyData.targets(_level)
	_ink_max = INK_BASE + (1 if bool(GameState.get_setting("extra_ink", false)) else 0)
	_ink = _ink_max
	_attempts = 0
	_hints = 0
	_measures = 0
	_undo.clear()
	_idle = 0.0
	_running = true
	_modal_open = false
	_tool = "fence"
	_keyboard_active = false
	_cursor_tile = Vector2i(5, 5)
	_map.set_level(_level)
	_map.set_mode("fence")
	_map.set_keyboard_cursor(_cursor_tile, false)
	_map.set_interactive(true)
	_map.set_alert([])
	_map.set_highlight([])
	_will.set_level(_level)
	PlayLog.begin_will(index, str(_level["title"]), SurveyData.target_list(_level))
	_top_title.text = str(_level["title"])
	_level_count.text = "%d / %d" % [index + 1, _levels.size()]
	_hint_button.text = "힌트 보기"
	_hint_ring.set_active(false)
	_seal_panel.visible = false
	_final_panel.visible = false
	_update_hud()
	_update_tools()
	_update_bottom_hint()
	_feedback.show_message(str(_level["intro"]), "neutral")
	Audio.play_sfx("page")


func _on_fence_changed(key: Vector3i, added: bool) -> void:
	_undo.append({"key": key, "added": added})
	_idle = 0.0
	if added:
		PlayLog.note_fence_added()
	_map.clear_alert()
	_update_hud()
	Audio.play_sfx("add" if added else "remove")


func _on_fences_cleared() -> void:
	_undo.clear()
	_idle = 0.0
	PlayLog.note_clear()
	_update_hud()
	Audio.play_sfx("remove")
	_feedback.show_message("울타리를 모두 지웠어요. 다시 그어 보세요.", "neutral")


func _on_undo() -> void:
	if _undo.is_empty():
		return
	var last: Dictionary = _undo.pop_back()
	_map.set_fence(last["key"], not bool(last["added"]), false)
	_map.clear_alert()
	_idle = 0.0
	PlayLog.note_undo()
	_update_hud()
	Audio.play_sfx("remove")


func _on_clear() -> void:
	if _map.fences.is_empty():
		return
	_map.clear_fences()
	_map.clear_alert()
	_update_hud()


func _on_fence_tool() -> void:
	_set_tool("fence")


func _on_measure_tool() -> void:
	_set_tool("measure")


func _set_tool(tool: String) -> void:
	if tool == "measure" and _ink <= 0:
		_feedback.show_message("측량 잉크가 없어요. 힌트를 보거나 봉인해 보세요.", "bad")
		return
	_tool = tool
	_map.set_mode(tool)
	_idle = 0.0
	_update_tools()
	if tool == "measure" and _keyboard_active:
		_highlight_cursor_component()
	_update_bottom_hint()
	Audio.play_sfx("click")


func _on_measure(tile: Vector2i) -> void:
	if _ink <= 0 or _modal_open:
		return
	var comp := SurveySolver.component_at(tile, _map.fences, _level)
	_ink -= 1
	_measures += 1
	PlayLog.note_measure()
	_idle = 0.0
	_map.set_highlight(comp["tiles"])
	var houses: Array = comp["houses"]
	var message := ""
	if houses.is_empty():
		message = "아직 집이 없는 땅: %d칸" % int(comp["area"])
	elif houses.size() == 1:
		var id := str(houses[0])
		var heir := _heir_by_id(id)
		message = "%s의 땅: %d칸 (전체 %d칸 중)" % [str(heir.get("family", "?")), int(comp["area"]), SurveyData.TOTAL]
	else:
		message = "여러 가문의 집이 함께 있는 땅: %d칸" % int(comp["area"])
	_feedback.show_message(message, "neutral")
	Audio.play_sfx("page")
	_update_hud()
	if _ink <= 0:
		_set_tool("fence")


func _on_tile_hovered(tile: Vector2i) -> void:
	if _tool != "measure" or _modal_open:
		return
	if tile == SurveyMap.INVALID_TILE:
		_map.set_highlight([])
		return
	var comp := SurveySolver.component_at(tile, _map.fences, _level)
	_map.set_highlight(comp["tiles"])


func _on_seal() -> void:
	if not _running or _modal_open:
		return
	var result := SurveySolver.seal(_map.fences, _level, _targets)
	if bool(result["ok"]):
		_running = false
		var stars := 3
		if _attempts > 0:
			stars -= 1
		if _hints > 0:
			stars -= 1
		if _measures > 2:
			stars -= 1
		stars = clampi(stars, 1, 3)
		_level_stars.append(stars)
		PlayLog.note_seal_success(stars, _map.fences.size())
		PlayLog.set_clock_running(false)
		_map.set_alert([])
		_seal_ring.set_active(false)
		_show_seal(result, true, stars)
		Audio.play_sfx("bell")
		Audio.play_sfx("success")
	else:
		_attempts += 1
		PlayLog.note_seal_fail(_failure_code(result), str(result["message"]))
		PlayLog.set_clock_running(false)
		_idle = 0.0
		_map.set_alert(result["problem_tiles"])
		_show_seal(result, false, 0)
		_hint_ring.set_active(_attempts >= 2)
		Audio.play_sfx("fail")
	_update_hud()


func _on_hint() -> void:
	if not _running or _modal_open or _hints >= 3:
		return
	_hints += 1
	PlayLog.note_hint()
	var text := ""
	if _hints == 1:
		text = str(_level["tip"])
	elif _hints == 2:
		text = str(_level["hint2"])
	else:
		text = str(_level["bottom_out"])
	_feedback.show_message(text, "neutral")
	_hint_button.text = "힌트 보기 (%d/3)" % _hints
	_hint_ring.set_active(false)
	Audio.play_sfx("page")
	_update_hud()


func _process(delta: float) -> void:
	if not _running or _modal_open:
		return
	_idle += delta
	if _idle > 60.0 and _attempts > 0:
		_idle = 0.0
		if _hints < 3:
			_on_hint()


# ---------------------------------------------------------------- HUD / settings / pause

func _update_hud() -> void:
	_fence_label.text = "울타리 %d개" % _map.fences.size()
	_ink_label.text = "잉크 %d / %d" % [_ink, _ink_max]
	_measure_tool.text = "측량 %d" % _ink
	_measure_tool.disabled = _ink <= 0
	_undo_button.disabled = _undo.is_empty()
	_clear_button.disabled = _map.fences.is_empty()
	_seal_ring.set_active(_map.fences.size() > 0 and _running and not _modal_open)


func _update_tools() -> void:
	_style_tool(_fence_tool, _tool == "fence")
	_style_tool(_measure_tool, _tool == "measure")
	_measure_tool.text = "측량 %d" % _ink
	_measure_tool.disabled = _ink <= 0


func _style_tool(button: Button, active: bool) -> void:
	var normal := _tool_style(active, UI.GOLD if active else UI.WOOD_LIGHT)
	var hover := _tool_style(active, UI.GOLD_LIGHT if active else UI.WOOD)
	var pressed := _tool_style(active, UI.GOLD_DARK)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", UI.INK if active else UI.CREAM)
	button.add_theme_color_override("font_hover_color", UI.INK if active else UI.GOLD_LIGHT)
	button.add_theme_color_override("font_pressed_color", UI.CREAM if active else UI.GOLD)


func _tool_style(active: bool, bg: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_corner_radius_all(10)
	box.set_border_width_all(2)
	box.border_color = UI.GOLD_DARK if active else UI.GOLD
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	box.shadow_color = Color(0, 0, 0, 0.3)
	box.shadow_size = 3
	box.shadow_offset = Vector2(0, 2)
	return box


func _failure_code(result: Dictionary) -> String:
	if not (result["shared"] as Array).is_empty():
		return "shared"
	if int(result["unclaimed_components"]) > 0:
		return "unclaimed"
	if not (result["missing"] as Array).is_empty():
		return "missing"
	return "area"


func _on_settings_changed() -> void:
	PlayLog.update_active_settings(GameState.settings)
	var new_max := INK_BASE + (1 if bool(GameState.get_setting("extra_ink", false)) else 0)
	if new_max > _ink_max:
		_ink += new_max - _ink_max
	elif new_max < _ink_max:
		_ink = mini(_ink, new_max)
	_ink_max = new_max
	var reduced := bool(GameState.get_setting("reduced_motion", false))
	_map.set_reduced_motion(reduced)
	_seal_ring.set_reduced_motion(reduced)
	_hint_ring.set_reduced_motion(reduced)
	_update_hud()
	_update_tools()


func _open_pause() -> void:
	if _modal_open:
		return
	Audio.play_sfx("click")
	_pause_menu.open()


func _resume() -> void:
	_pause_menu.close()


func _restart_level() -> void:
	get_tree().paused = false
	_pause_menu.visible = false
	Audio.play_sfx("click")
	_start_level(_level_index)


func _restart_run() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _go_title() -> void:
	if PlayLog.is_active_run():
		PlayLog.finish_run(false)
	get_tree().paused = false
	Audio.play_sfx("click")
	get_tree().change_scene_to_file(TITLE_SCENE)


func _open_settings() -> void:
	Audio.play_sfx("click")
	_settings.open()


func _open_record() -> void:
	if _record_panel == null:
		return
	_pause_menu.blocked = true
	Audio.play_sfx("click")
	_record_panel.open()


func _on_record_closed() -> void:
	if _pause_menu != null:
		_pause_menu.blocked = false
		if _pause_menu.visible:
			_pause_menu.grab_default_focus()


func _update_bottom_hint() -> void:
	if _bottom_hint == null:
		return
	if _tool == "measure":
		if _keyboard_active:
			_bottom_hint.text = "방향키 이동 · Space/Enter로 이 칸 측량"
		else:
			_bottom_hint.text = "땅을 클릭해 넓이를 재요 (잉크 1)"
	else:
		if _keyboard_active:
			_bottom_hint.text = "방향키 이동 · Space 위 경계 · Enter 왼쪽 경계"
		else:
			_bottom_hint.text = "바깥 경계는 이미 울타리예요. 안쪽 경계를 클릭하세요"


func _highlight_cursor_component() -> void:
	var comp := SurveySolver.component_at(_cursor_tile, _map.fences, _level)
	_map.set_highlight(comp["tiles"])


func _input(event: InputEvent) -> void:
	if _modal_open or not _running:
		return
	if _settings != null and _settings.visible:
		return
	if _pause_menu != null and _pause_menu.visible:
		return
	if get_tree().paused:
		return
	if event is InputEventMouseButton:
		if (event as InputEventMouseButton).pressed:
			PlayLog.note_input("pointer")
	elif event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			PlayLog.note_input("pointer")
	elif event is InputEventKey:
		var pressed_key := event as InputEventKey
		if pressed_key.pressed and not pressed_key.echo:
			PlayLog.note_input("keyboard")
	if event is InputEventMouseMotion or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag:
		if _keyboard_active:
			_keyboard_active = false
			_map.set_keyboard_cursor(_cursor_tile, false)
			if _tool == "measure":
				_map.set_highlight([])
			_update_bottom_hint()
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		var handled := true
		match key_event.keycode:
			KEY_LEFT:
				_move_keyboard_cursor(-1, 0)
			KEY_RIGHT:
				_move_keyboard_cursor(1, 0)
			KEY_UP:
				_move_keyboard_cursor(0, -1)
			KEY_DOWN:
				_move_keyboard_cursor(0, 1)
			KEY_SPACE:
				if _keyboard_active:
					_keyboard_toggle_north()
				else:
					handled = false
			KEY_ENTER, KEY_KP_ENTER:
				if _keyboard_active:
					_keyboard_toggle_west()
				else:
					handled = false
			_:
				handled = false
		if handled:
			get_viewport().set_input_as_handled()


func _move_keyboard_cursor(dx: int, dy: int) -> void:
	_keyboard_active = true
	_cursor_tile = Vector2i(
		clampi(_cursor_tile.x + dx, 0, SurveyData.COLS - 1),
		clampi(_cursor_tile.y + dy, 0, SurveyData.ROWS - 1)
	)
	_map.set_keyboard_cursor(_cursor_tile, true)
	if _tool == "measure":
		_highlight_cursor_component()
	_idle = 0.0
	_update_bottom_hint()


func _keyboard_toggle_north() -> void:
	if _tool == "measure":
		_on_measure(_cursor_tile)
		return
	var key := SurveySolver.hkey(_cursor_tile.x, _cursor_tile.y)
	if not _map.toggle_edge(key):
		_feedback.show_message("여기에는 울타리를 그을 수 없어요.", "bad")
		Audio.play_sfx("click")
	_idle = 0.0


func _keyboard_toggle_west() -> void:
	if _tool == "measure":
		_on_measure(_cursor_tile)
		return
	var key := SurveySolver.vkey(_cursor_tile.x, _cursor_tile.y)
	if not _map.toggle_edge(key):
		_feedback.show_message("여기에는 울타리를 그을 수 없어요.", "bad")
		Audio.play_sfx("click")
	_idle = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if _modal_open:
		return
	if _settings != null and _settings.visible:
		return
	if _record_panel != null and _record_panel.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _pause_menu.visible:
			_resume()
		else:
			_open_pause()
		return
	if not _running:
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		match key_event.keycode:
			KEY_M:
				_set_tool("measure")
			KEY_F:
				_set_tool("fence")
			KEY_R:
				_on_undo()
			KEY_C:
				_on_clear()
			KEY_S:
				_on_seal()
			KEY_H:
				_on_hint()


func _heir_by_id(id: String) -> Dictionary:
	for heir in _level["heirs"]:
		if str(heir["id"]) == id:
			return heir
	return {}
