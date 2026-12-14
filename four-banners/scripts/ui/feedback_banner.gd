class_name FeedbackBanner
extends Control

## Short cause message shown above the table. It never blocks play.

var _label: Label
var _tween: Tween
var _base_position := Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(384, 128)
	size = Vector2(384, 128)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base_position = position

	var paper := TextureRect.new()
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.texture = load("res://assets/art/gui/banner_paper_wide.png")
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)

	_label = UI.label("", 19, UI.INK, true, 324, HORIZONTAL_ALIGNMENT_CENTER)
	_label.position = Vector2(30, 10)
	_label.size = Vector2(324, 106)
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_label)
	visible = false


func show_message(text: String, tone: String = "neutral") -> void:
	if _label == null:
		return
	_label.text = text
	match tone:
		"good":
			_label.add_theme_color_override("font_color", UI.GREEN)
		"bad":
			_label.add_theme_color_override("font_color", UI.RED)
		_:
			_label.add_theme_color_override("font_color", UI.INK)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	visible = true
	modulate.a = 0.0
	var reduced := bool(GameState.get_setting("reduced_motion", false))
	position = _base_position if reduced else _base_position + Vector2(0, -10)
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(self, "modulate:a", 1.0, 0.18)
	if not reduced:
		_tween.tween_property(self, "position", _base_position, 0.18)
	_tween.set_parallel(false)
	_tween.tween_interval(2.6)
	_tween.tween_property(self, "modulate:a", 0.0, 0.25)
	_tween.tween_callback(func(): visible = false)


func hide_now() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	visible = false
