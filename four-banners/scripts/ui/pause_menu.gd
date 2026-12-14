class_name PauseMenu
extends Control

signal resume_requested
signal restart_requested
signal settings_requested
signal title_requested

var _resume_button: Button


func _ready() -> void:
	UI.full_rect(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()


func _build() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.03, 0.02, 0.02, 0.7)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var panel := Panel.new()
	panel.position = Vector2(380, 96)
	panel.size = Vector2(520, 528)
	var box := StyleBoxFlat.new()
	box.bg_color = UI.WOOD
	box.set_corner_radius_all(16)
	box.set_border_width_all(3)
	box.border_color = UI.GOLD
	box.shadow_color = Color(0, 0, 0, 0.45)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 6)
	panel.add_theme_stylebox_override("panel", box)
	add_child(panel)

	var title := UI.label("잠시 멈춤", 34, UI.CREAM, true)
	title.position = Vector2(0, 30)
	title.size = Vector2(520, 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(title)

	var sub := UI.label("유언장을 다시 펼쳐요.", 18, UI.MUTED, false)
	sub.position = Vector2(0, 78)
	sub.size = Vector2(520, 28)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(sub)

	var column := VBoxContainer.new()
	column.position = Vector2(56, 130)
	column.size = Vector2(408, 370)
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)

	_resume_button = UI.button("계속하기", true)
	_resume_button.pressed.connect(func(): resume_requested.emit())
	column.add_child(_resume_button)

	var restart := UI.button("다시 측량", false)
	restart.pressed.connect(func(): restart_requested.emit())
	column.add_child(restart)

	var settings := UI.button("설정", false)
	settings.pressed.connect(func(): settings_requested.emit())
	column.add_child(settings)

	var title_button := UI.button("처음으로", false)
	title_button.pressed.connect(func(): title_requested.emit())
	column.add_child(title_button)

	var hint := UI.label("Esc 로 계속하기", 15, UI.MUTED, false)
	hint.position = Vector2(0, 492)
	hint.size = Vector2(520, 22)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(hint)


func open() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	move_to_front()
	if _resume_button != null:
		_resume_button.grab_focus()


func close() -> void:
	visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()
