class_name EmblemArt
extends RefCounted

## Vector house emblems so the four families are never told apart by colour
## alone: Sera = shield, Elin = leaf, Rohan = wave, Arthur = crown.

const HOUSE_IDS: Array[String] = ["red", "green", "blue", "yellow"]
const EMBLEM_NAMES := {
	"red": "방패",
	"green": "나뭇잎",
	"blue": "물결",
	"yellow": "왕관",
}
const HOUSE_COLORS := {
	"red": Color("#C84B4B"),
	"green": Color("#5B8C5A"),
	"blue": Color("#4E6F9B"),
	"yellow": Color("#D9A441"),
}


static func glyph_name(id: String) -> String:
	return str(EMBLEM_NAMES.get(id, ""))


static func house_color(id: String) -> Color:
	return HOUSE_COLORS.get(id, Color("#8B5A1C")) as Color


static func dark_bg(id: String) -> Color:
	return house_color(id).darkened(0.28)


static func draw_badge(
	canvas: CanvasItem,
	id: String,
	center: Vector2,
	radius: float,
	ring: Color = Color("#F5E6C8")
) -> void:
	canvas.draw_circle(center + Vector2(0, 1.5), radius + 1.5, Color(0, 0, 0, 0.32))
	canvas.draw_circle(center, radius, ring)
	canvas.draw_circle(center, maxf(1.0, radius - 1.6), dark_bg(id))
	draw_glyph(canvas, id, center, radius * 0.56, Color("#FFF4DA"))


static func draw_glyph(
	canvas: CanvasItem,
	id: String,
	center: Vector2,
	r: float,
	color: Color
) -> void:
	match id:
		"red":
			_draw_shield(canvas, center, r, color)
		"green":
			_draw_leaf(canvas, center, r, color)
		"blue":
			_draw_wave(canvas, center, r, color)
		"yellow":
			_draw_crown(canvas, center, r, color)
		_:
			canvas.draw_circle(center, r * 0.5, color)


static func _transform(points: Array, center: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(center + (p as Vector2) * r)
	return out


static func _draw_shield(canvas: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var pts := _transform([
		Vector2(-0.64, -0.72), Vector2(0.64, -0.72), Vector2(0.64, 0.02),
		Vector2(0.5, 0.42), Vector2(0.0, 0.82), Vector2(-0.5, 0.42),
		Vector2(-0.64, 0.02),
	], center, r)
	canvas.draw_colored_polygon(pts, color)
	# A narrow dark band inside the shield reads as heraldry, not a plain blob.
	var band := _transform([
		Vector2(-0.46, -0.16), Vector2(0.46, -0.16), Vector2(0.46, 0.04), Vector2(-0.46, 0.04),
	], center, r)
	canvas.draw_colored_polygon(band, dark_bg("red"))


static func _draw_leaf(canvas: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var steps := 10
	for i in steps + 1:
		var t := PI * float(i) / float(steps)
		pts.append(center + Vector2(-sin(t) * 0.56, -cos(t)) * r)
	for i in range(steps - 1, 0, -1):
		var t := PI * float(i) / float(steps)
		pts.append(center + Vector2(sin(t) * 0.56, -cos(t)) * r)
	canvas.draw_colored_polygon(pts, color)
	# Stem and central vein.
	canvas.draw_line(center + Vector2(0, 0.72) * r, center + Vector2(0, 1.18) * r, color, maxf(1.5, r * 0.2), true)
	canvas.draw_line(center + Vector2(0, -0.58) * r, center + Vector2(0, 0.62) * r, dark_bg("green"), maxf(1.0, r * 0.13), true)


static func _draw_wave(canvas: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var width := maxf(1.5, r * 0.23)
	for row in [-0.46, 0.0, 0.46]:
		var pts := PackedVector2Array()
		var steps := 16
		for i in steps + 1:
			var t := -1.0 + 2.0 * float(i) / float(steps)
			pts.append(center + Vector2(t * r, (float(row) + sin(t * TAU) * 0.19) * r))
		canvas.draw_polyline(pts, color, width, true)


static func _draw_crown(canvas: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	var pts := _transform([
		Vector2(-0.78, 0.36), Vector2(-0.9, -0.48), Vector2(-0.42, -0.14),
		Vector2(0.0, -0.86), Vector2(0.42, -0.14), Vector2(0.9, -0.48),
		Vector2(0.78, 0.36),
	], center, r)
	canvas.draw_colored_polygon(pts, color)
	# Crown base.
	canvas.draw_rect(
		Rect2(center + Vector2(-0.76, 0.5) * r, Vector2(1.52, 0.22) * r),
		color
	)
	# Three jewels (holes dark enough to stay visible on a tiny map badge).
	for x in [-0.42, 0.0, 0.42]:
		canvas.draw_circle(center + Vector2(float(x), -0.02) * r, maxf(1.0, r * 0.1), dark_bg("yellow"))
