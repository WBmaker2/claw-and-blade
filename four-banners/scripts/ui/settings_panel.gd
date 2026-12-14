class_name SettingsPanel
extends Control

signal closed

var _music_slider: HSlider
var _sfx_slider: HSlider
var _muted_check: CheckButton
var _ink_check: CheckButton
var _motion_check: CheckButton
var _text_check: CheckButton
var _done_button: Button
var _syncing := false


func _ready() -> void:
	UI.full_rect(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()


func _build() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.04, 0.03, 0.02, 0.72)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var panel := Panel.new()
	panel.position = Vector2(320, 84)
	panel.size = Vector2(640, 552)
	panel.add_theme_stylebox_override("panel", _panel_box())
	add_child(panel)

	var title := UI.label("설정", 32, UI.CREAM, true)
	title.position = Vector2(30, 16)
	title.size = Vector2(420, 46)
	panel.add_child(title)

	var close := UI.texture_button(load("res://assets/art/gui/icon_close.png"))
	close.position = Vector2(558, 14)
	close.size = Vector2(64, 64)
	close.tooltip_text = "설정 닫기"
	close.pressed.connect(close_panel)
	panel.add_child(close)

	var content := VBoxContainer.new()
	content.position = Vector2(32, 76)
	content.size = Vector2(576, 452)
	content.add_theme_constant_override("separation", 6)
	panel.add_child(content)

	_add_slider(content, "음악", "music", true)
	_add_slider(content, "효과음", "sfx", false)
	_muted_check = _add_check(content, "소리 끄기", "muted")
	_ink_check = _add_check(content, "잉크 넉넉히 — 측량 4회", "extra_ink")
	_motion_check = _add_check(content, "움직임 줄이기", "reduced_motion")
	_text_check = _add_check(content, "글자 크게 (다음 화면부터)", "text_scale_big")

	var help := UI.label(
		"마우스·터치: 경계 클릭/드래그 · 키보드: 방향키, Space/Enter 경계, M 측량, R 되돌리기, C 지우기, S 봉인, H 힌트, Esc 멈춤",
		14,
		UI.MUTED,
		false,
		560,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	help.custom_minimum_size = Vector2(560, 64)
	content.add_child(help)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(footer)
	_done_button = UI.button("닫기", true)
	_done_button.custom_minimum_size = Vector2(240, 54)
	_done_button.pressed.connect(close_panel)
	footer.add_child(_done_button)

	_refresh()


func _panel_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = UI.WOOD
	box.set_corner_radius_all(16)
	box.set_border_width_all(3)
	box.border_color = UI.GOLD
	box.shadow_color = Color(0, 0, 0, 0.45)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 6)
	return box


func _add_slider(parent: VBoxContainer, text: String, key: String, play_on_release: bool) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(576, 44)
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var label := UI.label(text, 21, UI.CREAM, true)
	label.custom_minimum_size = Vector2(120, 40)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.custom_minimum_size = Vector2(360, 32)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value = float(GameState.get_setting(key, 0.7))
	row.add_child(slider)

	var value_label := UI.label("%d%%" % int(slider.value * 100), 18, UI.MUTED, false)
	value_label.custom_minimum_size = Vector2(54, 40)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value_label)

	slider.value_changed.connect(_on_slider_changed.bind(key, value_label))
	slider.drag_ended.connect(_on_slider_drag_ended.bind(play_on_release))

	if key == "music":
		_music_slider = slider
	elif key == "sfx":
		_sfx_slider = slider


func _on_slider_changed(value: float, key: String, value_label: Label) -> void:
	value_label.text = "%d%%" % int(value * 100)
	if _syncing:
		return
	GameState.set_setting(key, value, false)


func _on_slider_drag_ended(_changed: bool, play_on_release: bool) -> void:
	GameState.save_data()
	if play_on_release:
		Audio.play_sfx("click")


func _add_check(parent: VBoxContainer, text: String, key: String) -> CheckButton:
	var check := CheckButton.new()
	check.text = text
	check.custom_minimum_size = Vector2(576, 46)
	check.add_theme_font_override("font", UI.regular())
	check.add_theme_font_size_override("font_size", UI.s(21))
	check.add_theme_color_override("font_color", UI.INK)
	check.add_theme_color_override("font_hover_color", UI.INK)
	check.add_theme_color_override("font_pressed_color", UI.INK)
	check.focus_mode = Control.FOCUS_ALL
	var pressed := false
	if key == "text_scale_big":
		pressed = float(GameState.get_setting("text_scale", 1.0)) > 1.0
	else:
		pressed = bool(GameState.get_setting(key, false))
	check.button_pressed = pressed
	check.toggled.connect(_on_check.bind(key))
	parent.add_child(check)
	return check


func _on_check(value: bool, key: String) -> void:
	if _syncing:
		return
	Audio.play_sfx("click")
	if key == "text_scale_big":
		GameState.set_setting("text_scale", 1.15 if value else 1.0)
	else:
		GameState.set_setting(key, value)


func _refresh() -> void:
	if _music_slider == null:
		return
	_syncing = true
	_music_slider.value = float(GameState.get_setting("music", 0.65))
	_sfx_slider.value = float(GameState.get_setting("sfx", 0.8))
	_muted_check.button_pressed = bool(GameState.get_setting("muted", false))
	_ink_check.button_pressed = bool(GameState.get_setting("extra_ink", false))
	_motion_check.button_pressed = bool(GameState.get_setting("reduced_motion", false))
	_text_check.button_pressed = float(GameState.get_setting("text_scale", 1.0)) > 1.0
	_syncing = false


func open() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	_refresh()
	move_to_front()
	if _done_button != null:
		_done_button.grab_focus()


func close_panel() -> void:
	Audio.play_sfx("click")
	GameState.save_data()
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_panel()
