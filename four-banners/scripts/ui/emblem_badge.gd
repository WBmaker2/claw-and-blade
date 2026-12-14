class_name EmblemBadge
extends Control

## Small vector badge for a house emblem. Used on the map, will card and
## seal report so colour is never the only clue.

var house_id := "red"
var diameter := 24.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_size()


func setup(id: String, d: float) -> void:
	house_id = id
	diameter = d
	_apply_size()
	queue_redraw()


func _apply_size() -> void:
	custom_minimum_size = Vector2(diameter, diameter)
	if size.x < diameter or size.y < diameter:
		size = Vector2(diameter, diameter)


func _draw() -> void:
	EmblemArt.draw_badge(self, house_id, size * 0.5, minf(size.x, size.y) * 0.5 - 0.5)
