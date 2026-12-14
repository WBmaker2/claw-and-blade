class_name MapCanvas
extends Control

## Two custom-drawn layers sandwich the house sprites: the under layer draws
## the tile grid/highlights/shadows, the over layer draws fences and the cursor.

enum Layer { UNDER, OVER }

var layer: int = Layer.UNDER
var map: Node


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	size = Vector2(SurveyData.COLS * SurveyData.TILE, SurveyData.ROWS * SurveyData.TILE)


func _draw() -> void:
	if map == null:
		return
	if layer == Layer.UNDER:
		map.call("draw_under", self)
	else:
		map.call("draw_over", self)
