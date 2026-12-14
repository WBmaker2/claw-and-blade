class_name UI
extends RefCounted

## Shared palette, theme and small builders for the code-authored UI.
## All player-facing strings live in the scenes; this file only styles them.

const INK := Color("#2A1A10")
const CREAM := Color("#F5E6C8")
const PAPER := Color("#E9D5A9")
const GOLD := Color("#D9A441")
const GOLD_LIGHT := Color("#F3CB6B")
const GOLD_DARK := Color("#8B5A1C")
const WOOD := Color("#3B2417")
const WOOD_LIGHT := Color("#5A3A26")
const WOOD_DARK := Color("#24150D")
const GREEN := Color("#4F7A4A")
const GREEN_LIGHT := Color("#7FA36F")
const RED := Color("#A9443A")
const BLUE := Color("#3E5C78")
const MUTED := Color("#C9B99C")
const WHITE := Color("#FFFFFF")

static var text_scale := 1.0
static var _theme: Theme
static var _regular: Font
static var _bold: Font


static func s(size: int) -> int:
	return int(round(float(size) * text_scale))


static func regular() -> Font:
	if _regular == null:
		_regular = load("res://assets/fonts/NotoSansKR-Regular.ttf") as Font
	return _regular


static func bold() -> Font:
	if _bold == null:
		var base := regular()
		var variation := FontVariation.new()
		variation.base_font = base
		variation.variation_embolden = 0.55
		_bold = variation
	return _bold


static func refresh_theme() -> void:
	_theme = null


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = regular()
	t.default_font_size = s(22)
	t.set_font("font", "Label", regular())
	t.set_color("font_color", "Label", CREAM)
	t.set_font("font", "Button", bold())
	t.set_font_size("font_size", "Button", s(24))
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", INK)
	t.set_color("font_pressed_color", "Button", CREAM)
	t.set_color("font_focus_color", "Button", INK)
	t.set_color("font_disabled_color", "Button", Color("#B8A98F"))
	t.set_stylebox("normal", "Button", _button_style(GOLD, GOLD_DARK, 4))
	t.set_stylebox("hover", "Button", _button_style(GOLD_LIGHT, GOLD_DARK, 5))
	t.set_stylebox("pressed", "Button", _button_style(GOLD_DARK, GOLD_DARK, 1))
	t.set_stylebox("disabled", "Button", _button_style(Color("#6B5A48"), Color("#3A2C20"), 0))
	t.set_stylebox("focus", "Button", _focus_style())
	t.set_stylebox("panel", "Panel", _panel_style(WOOD, GOLD, 3))
	t.set_stylebox("panel", "PanelContainer", _panel_style(WOOD, GOLD, 3))
	t.set_font("font", "CheckButton", regular())
	t.set_font_size("font_size", "CheckButton", s(22))
	t.set_color("font_color", "CheckButton", CREAM)
	t.set_color("font_hover_color", "CheckButton", GOLD_LIGHT)
	t.set_color("font_pressed_color", "CheckButton", GOLD)
	t.set_stylebox("slider", "HSlider", _bar_style(WOOD_DARK, GOLD_DARK))
	t.set_stylebox("grabber_area", "HSlider", _bar_style(GOLD_DARK, GOLD))
	t.set_stylebox("grabber_area_highlight", "HSlider", _bar_style(GOLD, GOLD_LIGHT))
	t.set_font("font", "TooltipLabel", regular())
	t.set_font_size("font_size", "TooltipLabel", s(18))
	t.set_color("font_color", "TooltipLabel", CREAM)
	t.set_stylebox("panel", "TooltipPanel", _panel_style(WOOD_DARK, GOLD, 2))
	_theme = t
	return t


static func label(
	text: String,
	size: int = 22,
	color: Color = CREAM,
	is_bold: bool = false,
	wrap_width: int = 0,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", bold() if is_bold else regular())
	l.add_theme_font_size_override("font_size", s(size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = align
	if wrap_width > 0:
		l.custom_minimum_size.x = wrap_width
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func outlined_label(
	text: String,
	size: int = 22,
	color: Color = CREAM,
	outline: Color = WOOD_DARK,
	outline_size: int = 6,
	is_bold: bool = true
) -> Label:
	var l := label(text, size, color, is_bold)
	l.add_theme_constant_override("outline_size", outline_size)
	l.add_theme_color_override("font_outline_color", outline)
	return l


static func panel(
	bg: Color = WOOD,
	border: Color = GOLD,
	border_width: int = 3,
	radius: int = 12
) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style(bg, border, border_width, radius))
	return p


static func button(text: String, primary: bool = true) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, s(50))
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", bold())
	b.add_theme_font_size_override("font_size", s(24))
	if not primary:
		b.add_theme_stylebox_override("normal", _button_style(WOOD_LIGHT, GOLD, 3))
		b.add_theme_stylebox_override("hover", _button_style(WOOD, GOLD_LIGHT, 4))
		b.add_theme_stylebox_override("pressed", _button_style(WOOD_DARK, GOLD_DARK, 1))
		b.add_theme_stylebox_override("disabled", _button_style(WOOD_DARK, Color("#4A3A2A"), 0))
		b.add_theme_color_override("font_color", CREAM)
		b.add_theme_color_override("font_hover_color", GOLD_LIGHT)
		b.add_theme_color_override("font_pressed_color", GOLD)
		b.add_theme_color_override("font_focus_color", CREAM)
	return b


static func texture_button(
	normal: Texture2D,
	pressed: Texture2D = null,
	disabled: Texture2D = null
) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = normal
	b.texture_pressed = pressed
	b.texture_disabled = disabled
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


static func full_rect(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0


static func _button_style(bg: Color, border: Color, shadow_size: int) -> StyleBoxFlat:
	var sbox := StyleBoxFlat.new()
	sbox.bg_color = bg
	sbox.set_corner_radius_all(10)
	sbox.content_margin_left = 20
	sbox.content_margin_right = 20
	sbox.content_margin_top = 10
	sbox.content_margin_bottom = 10
	sbox.border_width_left = 2
	sbox.border_width_top = 2
	sbox.border_width_right = 2
	sbox.border_width_bottom = 2
	sbox.border_color = border
	sbox.shadow_color = Color(0, 0, 0, 0.35)
	sbox.shadow_size = shadow_size
	sbox.shadow_offset = Vector2(0, max(1, shadow_size / 2))
	return sbox


static func _focus_style() -> StyleBoxFlat:
	var sbox := StyleBoxFlat.new()
	sbox.bg_color = Color(1, 1, 1, 0)
	sbox.set_corner_radius_all(12)
	sbox.set_border_width_all(3)
	sbox.border_color = CREAM
	return sbox


static func _panel_style(
	bg: Color,
	border: Color,
	border_width: int,
	radius: int = 12
) -> StyleBoxFlat:
	var sbox := StyleBoxFlat.new()
	sbox.bg_color = bg
	sbox.set_corner_radius_all(radius)
	sbox.set_border_width_all(border_width)
	sbox.border_color = border
	sbox.shadow_color = Color(0, 0, 0, 0.28)
	sbox.shadow_size = 6
	sbox.shadow_offset = Vector2(0, 4)
	return sbox


static func _bar_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sbox := StyleBoxFlat.new()
	sbox.bg_color = bg
	sbox.set_corner_radius_all(6)
	sbox.set_border_width_all(1)
	sbox.border_color = border
	sbox.content_margin_top = 3
	sbox.content_margin_bottom = 3
	return sbox
