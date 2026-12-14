class_name PulseRing
extends Control

## Gold ring used for the "next required action" affordance.
## Animation is disabled by the Reduced Motion setting.

var color := UI.GOLD_LIGHT
var corner_radius := 14
var border_width := 4
var active := false

var _time := 0.0
var _reduced := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(_update_pivot)
	_update_pivot()
	visible = active
	set_process(active)


func set_active(value: bool) -> void:
	active = value
	visible = value
	set_process(value)
	if not value:
		modulate.a = 1.0
		scale = Vector2.ONE


func set_reduced_motion(value: bool) -> void:
	_reduced = value
	if value:
		modulate.a = 0.8
		scale = Vector2.ONE


func _update_pivot() -> void:
	pivot_offset = size * 0.5


func _process(delta: float) -> void:
	if not active:
		return
	if _reduced:
		modulate.a = 0.8
		scale = Vector2.ONE
		return
	_time += delta
	modulate.a = 0.5 + 0.3 * sin(_time * 5.0)
	scale = Vector2.ONE * (1.0 + 0.012 * sin(_time * 5.0))


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0)
	box.set_border_width_all(border_width)
	box.border_color = color
	box.set_corner_radius_all(corner_radius)
	box.shadow_color = Color(color, 0.35)
	box.shadow_size = 6
	draw_style_box(box, Rect2(Vector2.ZERO, size))
