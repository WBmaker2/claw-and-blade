class_name Platter
extends Control

## One wooden serving board: title, food icons, count and + / - buttons.
## The game owns the count; this control only displays it and emits intent.

signal add_requested
signal remove_requested

const ICON_SIZE := Vector2(48, 48)
const GRID_COLUMNS := 3
const MAX_ICONS := 9

var index := 0
var title_text := ""
var icon_path := ""
var max_count := 9

var _reduced_motion := false
var _interactive := true
var _value := 0
var _built := false

var _title: Label
var _count: DigitDisplay
var _grid: GridContainer
var _icons: Array[TextureRect] = []
var _plus: TextureButton
var _minus: TextureButton
var _ring: PulseRing


func setup(
	p_index: int,
	p_title: String,
	p_icon_path: String,
	p_max_count: int,
	p_reduced_motion: bool
) -> void:
	index = p_index
	title_text = p_title
	icon_path = p_icon_path
	max_count = max(1, p_max_count)
	_reduced_motion = p_reduced_motion
	if is_inside_tree():
		_build()


func set_ingredient(p_title: String, p_icon_path: String) -> void:
	title_text = p_title
	icon_path = p_icon_path
	if not _built:
		return
	_title.text = p_title
	var texture := load(p_icon_path) as Texture2D
	for icon in _icons:
		icon.texture = texture


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	custom_minimum_size = Vector2(210, 270)
	size = Vector2(210, 270)
	pivot_offset = size * 0.5

	var background := Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = UI.WOOD
	box.set_corner_radius_all(12)
	box.set_border_width_all(3)
	box.border_color = UI.GOLD_DARK
	box.shadow_color = Color(0, 0, 0, 0.35)
	box.shadow_size = 6
	box.shadow_offset = Vector2(0, 4)
	background.add_theme_stylebox_override("panel", box)
	add_child(background)

	var column := VBoxContainer.new()
	column.position = Vector2(10, 6)
	column.size = Vector2(190, 258)
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)

	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(190, 34)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top)

	_title = UI.label(title_text, 22, UI.CREAM, true)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(_title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	_count = DigitDisplay.new()
	top.add_child(_count)

	var center := CenterContainer.new()
	center.custom_minimum_size = Vector2(190, 148)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(center)
	_grid = GridContainer.new()
	_grid.columns = GRID_COLUMNS
	_grid.add_theme_constant_override("h_separation", 2)
	_grid.add_theme_constant_override("v_separation", 2)
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_grid)

	var texture := load(icon_path) as Texture2D
	for i in MAX_ICONS:
		var icon := TextureRect.new()
		icon.custom_minimum_size = ICON_SIZE
		icon.size = ICON_SIZE
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.texture = texture
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.pivot_offset = ICON_SIZE * 0.5
		icon.visible = false
		_grid.add_child(icon)
		_icons.append(icon)

	var bottom := HBoxContainer.new()
	bottom.custom_minimum_size = Vector2(190, 64)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(bottom)

	_minus = UI.texture_button(
		load("res://assets/art/gui/icon_minus.png"),
		load("res://assets/art/gui/icon_minus_pressed.png"),
		load("res://assets/art/gui/icon_minus_disabled.png")
	)
	_minus.custom_minimum_size = Vector2(64, 64)
	_minus.tooltip_text = "한 몫 빼기"
	_minus.focus_mode = Control.FOCUS_NONE
	_minus.pressed.connect(_on_minus)
	bottom.add_child(_minus)

	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(gap)

	_plus = UI.texture_button(
		load("res://assets/art/gui/icon_plus.png"),
		load("res://assets/art/gui/icon_plus_pressed.png"),
		load("res://assets/art/gui/icon_plus_disabled.png")
	)
	_plus.custom_minimum_size = Vector2(64, 64)
	_plus.tooltip_text = "한 몫 더"
	_plus.focus_mode = Control.FOCUS_NONE
	_plus.pressed.connect(_on_plus)
	bottom.add_child(_plus)

	for button in [_minus, _plus]:
		button.focus_entered.connect(_on_button_focus.bind(button, true))
		button.focus_exited.connect(_on_button_focus.bind(button, false))
		button.mouse_entered.connect(_on_button_hover.bind(button, true))
		button.mouse_exited.connect(_on_button_hover.bind(button, false))

	_ring = PulseRing.new()
	_ring.position = Vector2(-5, -5)
	_ring.size = Vector2(220, 280)
	_ring.corner_radius = 16
	_ring.border_width = 4
	_ring.set_reduced_motion(_reduced_motion)
	add_child(_ring)
	_ring.set_active(false)

	_update_visuals()


func set_value(value: int, animate: bool = true) -> void:
	_value = clampi(value, 0, max_count)
	if not _built:
		return
	_count.set_value(_value)
	for i in _icons.size():
		var icon := _icons[i]
		var should_show := i < _value
		if should_show and not icon.visible:
			icon.visible = true
			if animate and not _reduced_motion:
				icon.scale = Vector2(0.4, 0.4)
				var tween := create_tween()
				tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
				tween.tween_property(icon, "scale", Vector2.ONE, 0.16)
		elif not should_show:
			icon.visible = false
	_update_buttons()


func get_value() -> int:
	return _value


func set_interactive(value: bool) -> void:
	_interactive = value
	_update_buttons()


func set_highlight(value: bool) -> void:
	if _ring != null:
		_ring.set_active(value)


func set_reduced_motion(value: bool) -> void:
	_reduced_motion = value
	if _ring != null:
		_ring.set_reduced_motion(value)


func _update_visuals() -> void:
	_count.set_value(_value)
	for i in _icons.size():
		_icons[i].visible = i < _value
	_update_buttons()


func _update_buttons() -> void:
	if _plus == null or _minus == null:
		return
	_plus.disabled = not _interactive or _value >= max_count
	_minus.disabled = not _interactive or _value <= 0


func _on_plus() -> void:
	if _interactive and _value < max_count:
		add_requested.emit()


func _on_minus() -> void:
	if _interactive and _value > 0:
		remove_requested.emit()


func _on_button_focus(button: BaseButton, focused: bool) -> void:
	button.modulate = Color(1.18, 1.18, 1.18) if focused else Color.WHITE


func _on_button_hover(button: BaseButton, hovered: bool) -> void:
	if button.has_focus():
		return
	button.modulate = Color(1.10, 1.10, 1.10) if hovered else Color.WHITE
