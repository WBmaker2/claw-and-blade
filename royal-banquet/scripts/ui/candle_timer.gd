class_name CandleTimer
extends Control

## Diegetic timer: the candle burns down as the guests wait.

var _body: Panel
var _wick: ColorRect
var _flame: TextureRect
var _holder: Panel
var _warning: Label
var _relaxed_label: Label
var _light: PointLight2D
var _ratio := 1.0
var _reduced := false
var _time := 0.0

const BODY_X := 37.0
const BODY_WIDTH := 26.0
const BODY_TOP := 78.0
const BODY_MAX_HEIGHT := 132.0


func _ready() -> void:
	custom_minimum_size = Vector2(100, 230)
	size = Vector2(100, 230)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reduced = bool(GameState.get_setting("reduced_motion", false))

	_flame = TextureRect.new()
	_flame.texture = load("res://assets/art/tools/fire.png")
	_flame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_flame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_flame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_flame.size = Vector2(64, 64)
	_flame.position = Vector2(18, 10)
	_flame.pivot_offset = Vector2(32, 48)
	_flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flame)

	_body = Panel.new()
	_body.position = Vector2(BODY_X, BODY_TOP)
	_body.size = Vector2(BODY_WIDTH, BODY_MAX_HEIGHT)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var body_box := StyleBoxFlat.new()
	body_box.bg_color = Color("#F2E2BC")
	body_box.set_corner_radius_all(6)
	body_box.border_width_left = 2
	body_box.border_width_right = 2
	body_box.border_color = Color("#C9A971")
	_body.add_theme_stylebox_override("panel", body_box)
	add_child(_body)

	_wick = ColorRect.new()
	_wick.color = Color("#2A1A10")
	_wick.position = Vector2(49, 70)
	_wick.size = Vector2(3, 12)
	_wick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_wick)

	_holder = Panel.new()
	_holder.position = Vector2(22, 208)
	_holder.size = Vector2(56, 14)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder_box := StyleBoxFlat.new()
	holder_box.bg_color = UI.GOLD_DARK
	holder_box.set_corner_radius_all(4)
	_holder.add_theme_stylebox_override("panel", holder_box)
	add_child(_holder)

	_warning = UI.label("서둘러요!", 16, UI.RED, true)
	_warning.position = Vector2(0, 102)
	_warning.size = Vector2(100, 24)
	_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warning.add_theme_constant_override("outline_size", 3)
	_warning.add_theme_color_override("font_outline_color", UI.WOOD_DARK)
	_warning.visible = false
	add_child(_warning)

	_relaxed_label = UI.label("느긋한 만찬", 16, UI.GOLD_LIGHT, true)
	_relaxed_label.position = Vector2(0, 110)
	_relaxed_label.size = Vector2(100, 24)
	_relaxed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relaxed_label.visible = false
	add_child(_relaxed_label)

	_light = PointLight2D.new()
	var glow := GradientTexture2D.new()
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.72, 0.35, 0.55))
	gradient.set_color(1, Color(1.0, 0.55, 0.2, 0.0))
	glow.gradient = gradient
	glow.width = 128
	glow.height = 128
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	_light.texture = glow
	_light.color = Color(1.0, 0.8, 0.55)
	_light.energy = 0.55
	_light.texture_scale = 2.4
	_light.position = Vector2(50, 34)
	_light.shadow_enabled = false
	add_child(_light)

	set_ratio(1.0)


func set_ratio(value: float) -> void:
	_ratio = clampf(value, 0.0, 1.0)
	if _body == null:
		return
	var height := 18.0 + (BODY_MAX_HEIGHT - 18.0) * _ratio
	_body.size = Vector2(BODY_WIDTH, height)
	_body.position = Vector2(BODY_X, BODY_TOP + (BODY_MAX_HEIGHT - height))
	var flame_y := _body.position.y - 52.0
	_flame.position.y = flame_y
	_wick.position.y = _body.position.y - 8.0
	_light.position = Vector2(50, _body.position.y - 22.0)
	_warning.visible = _ratio <= 0.22 and not _relaxed_label.visible
	_flame.modulate = Color(1.0, 1.0, 1.0) if _ratio > 0.22 else Color(1.0, 0.72, 0.6)


func set_relaxed(value: bool) -> void:
	if _body == null:
		return
	_body.visible = not value
	_flame.visible = not value
	_wick.visible = not value
	_holder.visible = not value
	_warning.visible = false
	_light.visible = not value
	_relaxed_label.visible = value


func set_reduced_motion(value: bool) -> void:
	_reduced = value
	if value:
		_flame.scale = Vector2.ONE
		_flame.rotation = 0.0
		_light.energy = 0.55


func _process(delta: float) -> void:
	if _reduced or not _flame.visible:
		return
	_time += delta
	var speed := 9.0 if _ratio > 0.22 else 15.0
	_flame.scale = Vector2(
		1.0 + 0.05 * sin(_time * speed),
		1.0 + 0.09 * sin(_time * speed + 1.3)
	)
	_flame.rotation = 0.04 * sin(_time * (speed * 0.7))
	_light.energy = 0.5 + 0.12 * sin(_time * 7.0)
