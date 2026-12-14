class_name WillCard
extends Control

## The parchment will. It shows the clauses and the total estate size, never
## the scaled tile targets; the player has to do the fraction arithmetic.

var _built := false
var _level: Dictionary = {}
var _column: VBoxContainer
var _rows: VBoxContainer


func set_level(level: Dictionary) -> void:
	_level = level
	if is_inside_tree():
		_build()
	_rebuild()


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	custom_minimum_size = Vector2(384, 384)
	size = Vector2(384, 384)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var shadow := Panel.new()
	shadow.position = Vector2(8, 10)
	shadow.size = Vector2(376, 376)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shadow_box := StyleBoxFlat.new()
	shadow_box.bg_color = Color(0, 0, 0, 0.28)
	shadow_box.set_corner_radius_all(10)
	shadow.add_theme_stylebox_override("panel", shadow_box)
	add_child(shadow)

	var paper := TextureRect.new()
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.texture = load("res://assets/art/gui/banner_paper_square.png")
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)

	_column = VBoxContainer.new()
	_column.position = Vector2(36, 22)
	_column.size = Vector2(312, 340)
	_column.add_theme_constant_override("separation", 3)
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_column)

	var title := UI.label("영주의 유언장", 26, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(title)

	var total := UI.label("전체 영지 %d칸" % SurveyData.TOTAL, 17, Color(UI.INK, 0.78), false)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(total)

	var divider := ColorRect.new()
	divider.color = Color(UI.GOLD_DARK, 0.65)
	divider.custom_minimum_size = Vector2(0, 2)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(divider)

	var note := UI.label(
		"남은 땅은 앞 순서가 가져간 뒤의 땅이에요.\n집은 반드시 자기 땅 안에 있어야 해요.",
		14,
		Color(UI.INK, 0.9),
		false,
		300
	)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.custom_minimum_size = Vector2(300, UI.s(40))
	_column.add_child(note)

	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 1)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(_rows)

	_rebuild()


func _rebuild() -> void:
	if not _built or _level.is_empty():
		return
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	for heir in _level["heirs"]:
		_rows.add_child(_make_row(heir))


func _make_row(heir: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(312, 48)
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var color_bar := ColorRect.new()
	color_bar.color = heir["color"]
	color_bar.custom_minimum_size = Vector2(6, 48)
	color_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(color_bar)

	var portrait := TextureRect.new()
	portrait.texture = load(str(heir["portrait"]))
	portrait.custom_minimum_size = Vector2(44, 44)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)

	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 0)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text)

	var name_label := UI.label(str(heir["name"]), 16, UI.INK, true)
	text.add_child(name_label)
	var clause := UI.label(str(heir["clause"]), 12, Color(UI.INK, 0.85), false)
	text.add_child(clause)
	return row
