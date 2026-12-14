class_name DigitDisplay
extends HBoxContainer

## Renders an integer with the pack's 0-9 pixel icons (no font dependencies).

const DIGIT_SIZE := Vector2(32, 32)

var _digits: Array[TextureRect] = []
var _textures: Array[Texture2D] = []
var _value := 0


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 0)
	custom_minimum_size = Vector2(0, 36)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_textures()
	_refresh()


func _ensure_textures() -> void:
	if not _textures.is_empty():
		return
	for i in 10:
		_textures.append(load("res://assets/art/gui/digit_%d.png" % i) as Texture2D)


func set_value(value: int) -> void:
	_value = max(0, value)
	_refresh()


func get_value() -> int:
	return _value


func _refresh() -> void:
	_ensure_textures()
	var text := str(_value)
	while _digits.size() < text.length():
		var rect := TextureRect.new()
		rect.custom_minimum_size = DIGIT_SIZE
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(rect)
		_digits.append(rect)
	for i in _digits.size():
		if i < text.length():
			_digits[i].texture = _textures[int(text[i])]
			_digits[i].visible = true
		else:
			_digits[i].visible = false
