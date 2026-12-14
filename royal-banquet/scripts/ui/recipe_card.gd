class_name RecipeCard
extends Control

## The will/recipe card: shows the 4-serving ratio only, never the scaled
## answer. The player must work out the target for the current guest count.

var _built := false
var _recipe: BanquetRecipe
var _icons := PackedStringArray()
var _note := ""
var _reduced_motion := false

var _rows: VBoxContainer
var _note_label: Label
var _ring: PulseRing


func set_reduced_motion(value: bool) -> void:
	_reduced_motion = value
	if _ring != null:
		_ring.set_reduced_motion(value)


func set_recipe(recipe: BanquetRecipe, icons: PackedStringArray, note: String) -> void:
	_recipe = recipe
	_icons = icons
	_note = note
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

	var column := VBoxContainer.new()
	column.position = Vector2(38, 24)
	column.size = Vector2(308, 330)
	column.add_theme_constant_override("separation", 4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)

	var title := UI.label("오늘의 조리법", 27, UI.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var subtitle := UI.label("4인분 기준", 18, Color(UI.INK, 0.72), false)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)

	var divider := ColorRect.new()
	divider.color = Color(UI.GOLD_DARK, 0.65)
	divider.custom_minimum_size = Vector2(0, 2)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(divider)

	_note_label = UI.label(_note, 17, Color(UI.INK, 0.95), false, 300)
	_note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note_label.custom_minimum_size = Vector2(300, UI.s(48))
	column.add_child(_note_label)

	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 2)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_rows)

	_ring = PulseRing.new()
	_ring.position = Vector2(-6, -6)
	_ring.size = Vector2(396, 396)
	_ring.corner_radius = 12
	_ring.border_width = 4
	_ring.set_reduced_motion(_reduced_motion)
	add_child(_ring)
	_ring.set_active(false)

	_rebuild()


func _rebuild() -> void:
	if not _built or _recipe == null:
		return
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	for i in _recipe.parts.size():
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(308, 62)
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(60, 60)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if i < _icons.size():
			icon.texture = load(_icons[i])
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)

		var name_label := UI.label(_recipe.names[i], 23, UI.INK, true)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)

		var amount := UI.label("%d몫" % _recipe.parts[i], 24, UI.GOLD_DARK, true)
		amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(amount)
		_rows.add_child(row)

	_note_label.text = _note
	_note_label.custom_minimum_size = Vector2(300, UI.s(48))
	_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func highlight(value: bool) -> void:
	if _ring != null:
		_ring.set_active(value)
