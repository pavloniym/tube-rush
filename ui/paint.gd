extends Control

const FACE := preload("res://fonts/RubikOne.ttf")
const INK := Color("102b58")
const SKY := Color("217bf0")
const ICE := Color("bdf6ff")
const GOLD := Color("ffda32")
const WHITE := Color.WHITE
const RED := Color("ff3858")
const NAVY := Color("122f60f4")
var body := FontVariation.new()
var zones := {}
var hovered := ""
var pressed := ""
var boxes := {}


func _ready():
	body.base_font = preload("res://fonts/Nunito.ttf")
	body.variation_opentype = {0x77676874: 920.0}
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1280, 720)


func pick(p: Vector2) -> String:
	for id in zones:
		if zones[id].has_point(p):
			return id
	return ""


func box(rect: Rect2, tint: Color, radius: int, edge := Color.TRANSPARENT, border := 0):
	var key := [tint, radius, edge, border]
	if not boxes.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = tint
		style.set_corner_radius_all(radius)
		style.set_border_width_all(border)
		style.border_color = edge
		style.corner_detail = 12
		boxes[key] = style
	draw_style_box(boxes[key], rect)


func label_at(
	s: String,
	p: Vector2,
	height: int,
	tint := WHITE,
	outline := 0,
	stroke := INK,
	font: Font = FACE
):
	var baseline := p + Vector2(0, (font.get_ascent(height) - font.get_descent(height)) * 0.5)
	baseline.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, height).x * 0.5
	if outline > 0:
		draw_string_outline(
			font, baseline, s, HORIZONTAL_ALIGNMENT_LEFT, -1, height, outline, stroke
		)
	draw_string(font, baseline, s, HORIZONTAL_ALIGNMENT_LEFT, -1, height, tint)


func star(p: Vector2, r: float, col: Color, count := 5, inner := 0.53, angle := 0.0):
	if r < 0.9:
		return
	var pts := PackedVector2Array()
	for i in count * 2:
		pts.append(p + Vector2.UP.rotated(angle + i * PI / count) * r * (inner if i % 2 else 1.0))
	draw_colored_polygon(pts, col)


func coin(p: Vector2, r: float):
	draw_circle(p, r + 2, INK, true, -1, true)
	draw_circle(p, r, Color("ff9c15"), true, -1, true)
	draw_circle(p - Vector2(0, 1.5), r * 0.95, GOLD, true, -1, true)
	draw_circle(p - Vector2(0, 1), r * 0.75, Color("f2940d"), true, -1, true)
	star(p - Vector2(0, 1), r * 0.72, Color("fff998"))


func heart(p: Vector2, r: float, active: bool):
	var pts := PackedVector2Array()
	for i in 48:
		var t := TAU * i / 48
		pts.append(
			(
				p
				+ (
					Vector2(
						16 * pow(sin(t), 3),
						-13 * cos(t) + 5 * cos(2 * t) + 2 * cos(3 * t) + cos(4 * t) - 2
					)
					* r
					/ 16
				)
			)
		)
	draw_colored_polygon(pts, RED if active else Color("506688"))
	pts.append(pts[0])
	draw_polyline(pts, Color("ff9a92") if active else Color("849bb4"), 2.2, true)
	if active:
		draw_arc(p - Vector2(r * 0.48, r * 0.35), r * 0.24, PI, 4.87, 8, WHITE, 3.2, true)


func _arrow(p: Vector2, dir: float, color: Color):
	var a := p - Vector2(dir * 4, 11)
	var b := p + Vector2(dir * 6, 0)
	var c := p - Vector2(dir * 4, -11)
	draw_polyline(PackedVector2Array([a, b, c]), color, 6, true)
	for point in [a, b, c]:
		draw_circle(point, 3, color, true, -1, true)


func _icon(name: String, p: Vector2, col: Color):
	match name:
		"play":
			draw_colored_polygon(
				PackedVector2Array(
					[p + Vector2(-12, -17), p + Vector2(16, 0), p + Vector2(-12, 17)]
				),
				col
			)
		"prev", "next":
			_arrow(p, 1 if name == "next" else -1, col)
		"help":
			label_at("?", p, 35, col)
		"pause":
			for s in [-1, 1]:
				box(Rect2(p + Vector2(7 * s - 4, -13), Vector2(8, 26)), col, 3)
		"close":
			for s in [-1, 1]:
				draw_line(p - Vector2(s * 10, 10), p + Vector2(s * 10, 10), col, 5, true)
		"size":
			for s in [-1, 1]:
				for t in [-1, 1]:
					draw_polyline(
						PackedVector2Array(
							[
								p + Vector2(s * 4, t * 12),
								p + Vector2(s * 12, t * 12),
								p + Vector2(s * 12, t * 4)
							]
						),
						col,
						4,
						true
					)
		"sound", "silent":
			draw_colored_polygon(
				PackedVector2Array(
					[
						p + Vector2(-16, -5),
						p + Vector2(-10, -5),
						p + Vector2(-2, -13),
						p + Vector2(-2, 13),
						p + Vector2(-10, 5),
						p + Vector2(-16, 5)
					]
				),
				col
			)
			if name == "sound":
				for r in [8, 15]:
					draw_arc(p + Vector2(-1, 0), r, -0.87, 0.87, 12, col, 3.2, true)
			else:
				for s in [-1, 1]:
					draw_line(p + Vector2(4, 6 * s), p + Vector2(15, -6 * s), col, 3, true)
		"tube":
			draw_arc(p, 13, 0, TAU, 36, Color("f84245"), 11, true)
			for i in 4:
				draw_arc(p, 13, i * PI / 2 - 0.31, i * PI / 2 + 0.31, 8, WHITE, 11, true)
		"snow":
			for i in 6:
				var v := Vector2.UP.rotated(i * TAU / 6)
				draw_line(p, p + v * 17, col, 3.2, true)
				for s in [-1, 1]:
					draw_line(p + v * 9, p + v * 9 + v.rotated(s * 0.84) * 7, col, 2.4, true)
		"sun":
			draw_circle(p, 10, col, true, -1, true)
			for i in 8:
				var v := Vector2.UP.rotated(i * PI / 4)
				draw_line(p + v * 13, p + v * 18, col, 3, true)


func button(id: String, r: Rect2, title := "", icon := "", gold := false, fs := 26, rounded := 22):
	zones[id] = r.grow(3)
	var active := hovered == id
	var down := pressed == id
	var color := GOLD if gold else SKY
	if active:
		color = color.lightened(0.13)
	var shift := 5.0 if down else (-2.0 if active else 0.0)
	r.position.y += shift
	var rim := r.grow(3)
	rim.size.y += 6.0 - shift
	box(Rect2(rim.position + Vector2(0, 4), rim.size), Color("0a254442"), rounded + 4)
	box(rim, INK, rounded + 4)
	var base := r
	base.size.y += 4.0 - shift * 0.8
	box(base, Color("ef9411") if gold else Color("1046ae"), rounded)
	box(r, color, rounded, Color("fff58a") if gold else Color("70c5ff"), 3)
	draw_line(
		r.position + Vector2(rounded, 3),
		r.position + Vector2(r.size.x - rounded, 3),
		Color("ffffff63"),
		2,
		true
	)
	var col := INK if gold else WHITE
	if title != "":
		label_at(title, r.get_center() + Vector2(22 if icon else 0, 0), fs, col)
	if icon != "":
		_icon(
			icon,
			(
				r.get_center()
				- Vector2(
					(
						0
						if title == ""
						else (
							FACE.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5
							+ 13
						)
					),
					0
				)
			),
			col
		)


func round_button(id: String, p: Vector2, icon: String):
	button(id, Rect2(p - Vector2(27, 27), Vector2(54, 54)), "", icon, false, 26, 27)
