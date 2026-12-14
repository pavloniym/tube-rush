extends RefCounted

## Each prop is a single, vertex-painted mesh. All coordinates are in metres.
const SNOW := Color("fbfeff")
const ICE := Color("b8e4ff")
const TIMBER := Color("894738")
const BARK := Color("5f3436")
const IRON := Color("263557")
const RED := Color("ed3543")
const GOLD := Color("ffbe36")
const CREAM := Color("fff3cd")

var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _frame := Transform3D.IDENTITY
var _material := StandardMaterial3D.new()


func _init() -> void:
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.roughness = 0.84


func make(kind: String, summer: bool) -> Mesh:
	_vertices.clear()
	_normals.clear()
	_colors.clear()
	_frame = Transform3D.IDENTITY
	match kind:
		"pine":
			_pine(summer)
		"tree":
			_tree()
		"cabin":
			_cabin(summer)
		"rock":
			_rock(summer)
		"bush":
			_bush(summer)
		"fence":
			_fence(summer)
		"flag":
			_flag()
		"gondola":
			_gondola()
		"bridge":
			_bridge(summer)
		_:
			push_error("Unknown scenery prop %s" % kind)
			return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, _material)
	return mesh


# Faces are specified counterclockwise here and emitted clockwise for Godot.
func _face(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	var normal := _frame.basis * (b - a).cross(c - a).normalized()
	_vertices.append(_frame * a)
	_vertices.append(_frame * c)
	_vertices.append(_frame * b)
	for i in 3:
		_colors.append(color)
		_normals.append(normal)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_face(a, b, c, color)
	_face(a, c, d, color)


func _box(center: Vector3, size: Vector3, color: Color, tilt := 0.0) -> void:
	var basis := Basis(Vector3.BACK, tilt)
	var x := basis.x * size.x * 0.5
	var y := basis.y * size.y * 0.5
	var z := basis.z * size.z * 0.5
	for sign_x in [-1.0, 1.0]:
		var ux: Vector3 = x * sign_x
		var uy: Vector3 = y * sign_x
		var uz: Vector3 = z * sign_x
		_quad(
			center + uz - ux - y,
			center + uz + ux - y,
			center + uz + ux + y,
			center + uz - ux + y,
			color
		)
		_quad(
			center + ux - uy - z,
			center + ux + uy - z,
			center + ux + uy + z,
			center + ux - uy + z,
			color
		)
		_quad(
			center + uy - uz - x,
			center + uy + uz - x,
			center + uy + uz + x,
			center + uy - uz + x,
			color
		)


func _rod(
	start: Vector3, end: Vector3, radius: float, color: Color, tip_radius := -1.0, sides := 7
) -> void:
	var axis := (end - start).normalized()
	var x := Vector3.RIGHT if absf(axis.x) < 0.8 else Vector3.BACK
	var z := x.cross(axis).normalized()
	x = axis.cross(z)
	if tip_radius < 0.0:
		tip_radius = radius
	for i in sides:
		var a := TAU * i / sides
		var b := TAU * (i + 1) / sides
		var u := x * cos(a) + z * sin(a)
		var v := x * cos(b) + z * sin(b)
		_quad(
			start + u * radius,
			end + u * tip_radius,
			end + v * tip_radius,
			start + v * radius,
			color
		)
		_face(end, end + v * tip_radius, end + u * tip_radius, color)
		_face(start, start + u * radius, start + v * radius, color)


# Cross-section points store radius, height and vertical droop of alternate tips.
func _lathe(
	center: Vector3,
	size: Vector3,
	profile: Array,
	palette: Array,
	phase: float,
	sides := 10,
	roughness := 0.0
) -> void:
	var previous := PackedVector3Array()
	for band in profile.size():
		var p: Vector3 = profile[band]
		var ring := PackedVector3Array()
		for i in sides:
			var a := TAU * i / sides + phase
			var rad := p.x * (1.0 + roughness * sin(3.0 * a + phase) + 0.05 * p.z * (i % 2))
			var height := p.y - p.z * (i % 2) + roughness * p.x * cos(3.0 * a)
			ring.append(center + size * Vector3(cos(a) * rad, height, sin(a) * rad))
		if band > 0:
			var color: Color = palette[band - 1]
			for i in sides:
				var j := (i + 1) % sides
				if p.x > 0:
					_face(previous[i], ring[i], ring[j], color)
				if profile[band - 1].x > 0:
					_face(previous[i], ring[j], previous[j], color)
		previous = ring


func _blob(center: Vector3, size: Vector3, color: Color, phase := 0.0, sides := 8) -> void:
	_lathe(
		center,
		size,
		[
			Vector3(0, -1, 0),
			Vector3(0.75, -0.68, 0),
			Vector3(1, -0.18, 0),
			Vector3(0.91, 0.42, 0),
			Vector3(0.62, 0.8, 0),
			Vector3(0, 1, 0),
		],
		[color.darkened(0.22), color.darkened(0.1), color, color, color.lightened(0.06)],
		phase,
		sides,
		0.045
	)


func _pine(summer: bool) -> void:
	_rod(Vector3.ZERO, Vector3(0, 2.4, 0), 0.29, TIMBER, 0.19)
	var needles := [Color("087d6b"), Color("119865"), Color("36b95d"), Color("76cd53")]
	if not summer:
		needles = [Color("09586a"), Color("08767d"), Color("17958a"), Color("31aaa0")]
	var heights := [1.05, 2.25, 3.36, 4.37]
	var widths := [1.64, 1.42, 1.13, 0.81]
	for level in 4:
		var foliage: Color = needles[level]
		var center := Vector3(0, heights[level], 0)
		var size := Vector3(widths[level], 2.1 - level * 0.15, widths[level])
		var phase := 0.41 * level
		if summer:
			_lathe(
				center,
				size,
				[
					Vector3(0, 0, 0),
					Vector3(0.94, 0.12, 0.16),
					Vector3(0.97, 0.18, 0.13),
					Vector3(0.58, 0.52, 0.045),
					Vector3(0.11, 0.96, 0),
					Vector3(0, 1, 0),
				],
				[foliage.darkened(0.32), foliage.darkened(0.12), foliage, foliage, foliage],
				phase,
				12,
				0.032
			)
		else:
			_lathe(
				center,
				size,
				[
					Vector3(0, 0, 0),
					Vector3(0.97, 0.11, 0.13),
					Vector3(0.78, 0.33, 0.11),
					Vector3(0.97, 0.30, 0.12),
					Vector3(0.96, 0.39, 0.11),
					Vector3(0.64, 0.56, 0.045),
					Vector3(0.21, 0.96, 0),
					Vector3(0, 1.02, 0),
				],
				[foliage.darkened(0.26), foliage, ICE, Color("d7f0ff"), SNOW, SNOW, SNOW],
				phase,
				12,
				0.035
			)


func _tree() -> void:
	_rod(Vector3.ZERO, Vector3(0.14, 3.8, 0), 0.32, TIMBER, 0.14)
	_rod(Vector3(0, 1.4, 0), Vector3(-1.16, 3.1, 0.2), 0.19, TIMBER, 0.1)
	_rod(Vector3(0.07, 1.88, 0), Vector3(1.13, 3.3, -0.17), 0.17, TIMBER, 0.1)
	_blob(Vector3(-0.25, 3.2, -0.48), Vector3(1.72, 1.3, 1.29), Color("159455"))
	_blob(Vector3(-1.2, 3.09, 0.22), Vector3(1.08, 1.02, 1.13), Color("54bc45"), 0.6)
	_blob(Vector3(1.21, 3.32, 0.17), Vector3(1.05, 1.16, 1.15), Color("6dc73a"), 1.2)
	_blob(Vector3(0.12, 3.58, 0.91), Vector3(1.05, 0.84, 0.94), Color("74d33e"), 0.3)
	_blob(Vector3(-0.25, 4.16, 0), Vector3(1.35, 1.11, 1.27), Color("a3db3a"), 1.4)


func _rock(summer: bool) -> void:
	var base := Color("897375") if summer else Color("556991")
	var top := Color("bba397") if summer else SNOW
	var rim := Color("998587") if summer else ICE
	_lathe(
		Vector3.ZERO,
		Vector3(1.53, 1.56, 1.18),
		[
			Vector3(0, 0, 0),
			Vector3(1, 0.09, 0),
			Vector3(0.88, 0.57, 0.07),
			Vector3(0.92, 0.66, 0.12),
			Vector3(0.64, 0.91, 0.02),
			Vector3(0, 1.01, 0),
		],
		[base.darkened(0.2), base, rim, top, top],
		0.19,
		8,
		0.105
	)


func _bush(summer: bool) -> void:
	_blob(
		Vector3(-0.53, 0.27, 0.04),
		Vector3(0.68, 0.45, 0.6),
		Color("46b844") if summer else Color("dfedff")
	)
	_blob(
		Vector3(0.58, 0.19, -0.03),
		Vector3(0.56, 0.38, 0.65),
		Color("7ecd34") if summer else SNOW,
		0.67
	)
	_blob(
		Vector3(0.08, 0.32, 0.12),
		Vector3(0.67, 0.56, 0.62),
		Color("9bdd3c") if summer else SNOW,
		0.24
	)
	if summer:
		for i in 6:
			var a := TAU * i / 6.0
			var pos := Vector3(0.82 * cos(a), 0.66 + 0.12 * sin(a * 2.0), 0.53 * sin(a))
			_rod(pos - Vector3.UP * 0.27, pos, 0.022, Color("329845"), 0.022, 4)
			var petal := Color("ff4589") if i % 2 == 0 else CREAM
			_rod(pos, pos + Vector3.UP * 0.09, 0.07, petal, 0.16, 7)
			_rod(pos + Vector3.UP * 0.09, pos + Vector3.UP * 0.14, 0.074, GOLD, 0.04, 5)


func _fence(summer: bool) -> void:
	for z in [-1, 1]:
		_box(Vector3(0, 0.55, z), Vector3(0.21, 1.1, 0.22), TIMBER)
		_box(Vector3(0, 1.08, z), Vector3(0.25, 0.08, 0.26), BARK)
		if not summer:
			_blob(Vector3(0, 1.12, z), Vector3(0.18, 0.1, 0.18), SNOW, 0, 6)
	for y in [0.33, 0.82]:
		_box(Vector3(0, y, 0), Vector3(0.15, 0.2, 4), Color("ba6840"))
		if not summer:
			_box(Vector3(0, y + 0.12, 0), Vector3(0.19, 0.07, 4), SNOW)


func _flag() -> void:
	_rod(Vector3.ZERO, Vector3(0, 2.67, 0), 0.067, IRON)
	_rod(Vector3.ZERO, Vector3(0, 0.65, 0), 0.14, RED, 0.12)
	_rod(Vector3(0, 0.4, 0), Vector3(0, 0.54, 0), 0.143, SNOW)
	_blob(Vector3(0, 2.66, 0), Vector3.ONE * 0.1, GOLD, 0, 6)
	var edges := [
		Vector3(0, 2.53, 0),
		Vector3(0.37, 2.6, 0.13),
		Vector3(0.58, 2.6, 0.1),
		Vector3(0.88, 2.54, -0.04),
		Vector3(1.26, 2.61, 0.04),
	]
	for i in 4:
		var a: Vector3 = edges[i]
		var b: Vector3 = edges[i + 1]
		var c := b - Vector3.UP * 0.77
		var d := a - Vector3.UP * 0.77
		var color := SNOW if i == 1 else RED
		if i == 3:
			var notch := (a + d) * 0.5 + Vector3(0.1, 0, 0.02)
			_face(a, notch, b, RED)
			_face(a, b, notch, RED)
			_face(d, c, notch, RED)
			_face(d, notch, c, RED)
			_face(a, d, notch, RED)
			_face(a, notch, d, RED)
		else:
			_quad(a, b, c, d, color)
			_quad(d, c, b, a, color)


func _window(x: float, z: float, shutters: Color, summer: bool) -> void:
	var pos := Vector3(x, 1.68, z)
	var light := Color("71e4ff") if summer else Color("ffce46")
	_box(pos, Vector3(1.09, 1.34, 0.13), BARK)
	_box(pos + Vector3(0, 0, 0.06), Vector3(0.91, 1.15, 0.08), light)
	_box(pos + Vector3(0, 0, 0.11), Vector3(0.058, 1.23, 0.07), CREAM)
	_box(pos + Vector3(0, 0.06, 0.11), Vector3(1.03, 0.065, 0.07), CREAM)
	for s in [-1, 1]:
		_box(pos + Vector3(s * 0.7, 0, 0), Vector3(0.32, 1.22, 0.1), shutters)
		for y in [-0.39, 0.39]:
			_box(
				pos + Vector3(s * 0.7, y, 0.055),
				Vector3(0.32, 0.087, 0.06),
				shutters.darkened(0.22)
			)
	_box(pos + Vector3(0, -0.69, 0.07), Vector3(1.34, 0.13, 0.31), BARK)
	if summer:
		_box(pos + Vector3(0, -0.54, 0.11), Vector3(1.19, 0.2, 0.24), Color("38a43b"))
		for i in 4:
			_blob(
				pos + Vector3(i * 0.26 - 0.39, -0.42, 0.21),
				Vector3.ONE * 0.11,
				Color("ff4872") if i % 2 == 0 else GOLD,
				0,
				5
			)
	else:
		_box(pos + Vector3(0, -0.6, 0.12), Vector3(1.33, 0.1, 0.26), SNOW)


func _cabin(summer: bool) -> void:
	var shutters := Color("139f99") if summer else Color("c73740")
	var roof := Color("c64039") if summer else Color("773131")
	var wood := Color("ec9b4e") if summer else Color("cb7240")
	var stone := Color("6b5c6e")
	_box(Vector3(0, 0.18, 0), Vector3(5.58, 0.36, 4.5), stone)
	for i in 10:
		_box(
			Vector3(0, 0.474 + i * 0.266, 0),
			Vector3(5.5, 0.267, 4.4),
			wood if i % 2 == 0 else wood.darkened(0.067)
		)
	for side in [-1, 1]:
		for z in [-2.15, 2.15]:
			_box(Vector3(2.69 * side, 1.62, z), Vector3(0.25, 2.85, 0.24), TIMBER)
		_frame = Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3.ZERO)
		_window(-1.0, 2.78, shutters, summer)
		_window(1.0, 2.78, shutters, summer)
		_frame = Transform3D(Basis(Vector3.UP, 0.0 if side == 1 else PI), Vector3.ZERO)
		_face(Vector3(-2.75, 2.95, 2.2), Vector3(2.75, 2.95, 2.2), Vector3(0, 4.66, 2.2), wood)
		_box(Vector3(0, 2.95, 2.23), Vector3(5.6, 0.19, 0.17), TIMBER)
		_rod(Vector3(0, 3.55, 2.19), Vector3(0, 3.55, 2.29), 0.41, TIMBER, 0.41, 12)
		_rod(Vector3(0, 3.55, 2.27), Vector3(0, 3.55, 2.32), 0.32, GOLD, 0.32, 12)
		_box(Vector3(0, 3.55, 2.33), Vector3(0.66, 0.07, 0.05), CREAM)
		_box(Vector3(0, 3.55, 2.33), Vector3(0.07, 0.66, 0.05), CREAM)
		_window(-1.68, 2.23, shutters, summer)
		_window(1.68, 2.23, shutters, summer)
		if side == 1:
			_box(Vector3(0, 1.37, 2.21), Vector3(1.3, 2.14, 0.15), BARK)
			_box(Vector3(0, 1.33, 2.3), Vector3(1.05, 2.01, 0.08), shutters)
			_box(Vector3(0, 1.88, 2.35), Vector3(0.64, 0.47, 0.05), CREAM)
			_box(Vector3(0, 1.88, 2.38), Vector3(0.51, 0.34, 0.03), GOLD)
			_blob(Vector3(0.38, 1.22, 2.39), Vector3.ONE * 0.082, GOLD)
			_box(Vector3(0, 0.1, 2.59), Vector3(1.8, 0.2, 0.82), TIMBER)
			_box(Vector3(0, 0.26, 2.43), Vector3(1.65, 0.15, 0.48), wood)
		for i in 13:
			var x := i * 0.41 - 2.46
			var y := 2.61 + 0.04 * x * x
			var lights := [Color("ff574f"), Color("ffd546"), Color("58f3d9")]
			_box(Vector3(x, 0.5 * (2.91 + y), 2.36), Vector3(0.03, 2.91 - y, 0.03), BARK)
			_rod(
				Vector3(x, y - 0.086, 2.36),
				Vector3(x, y + 0.082, 2.36),
				0.091,
				lights[i % 3],
				0.072,
				5
			)
	_frame = Transform3D.IDENTITY
	for side in [-1, 1]:
		var angle: float = -side * atan(0.61)
		var center := Vector3(1.64 * side, 3.67, 0)
		_box(center, Vector3(3.88, 0.28, 5.26), roof, angle)
		for z in [-2.62, 2.62]:
			_box(center + Vector3(0, -0.058, z), Vector3(3.97, 0.23, 0.12), CREAM, angle)
		if summer:
			for i in 7:
				_box(
					center + Vector3(0, 0.17, i * 0.81 - 2.43),
					Vector3(3.88, 0.05, 0.09),
					roof.lightened(0.14),
					angle
				)
		else:
			_box(center + Vector3(0, 0.255, 0), Vector3(3.99, 0.26, 5.4), SNOW, angle)
			for i in 7:
				_blob(
					Vector3(side * 3.26, 2.89, i * 0.75 - 2.25),
					Vector3(0.185, 0.215, 0.53),
					SNOW,
					i * 0.65,
					6
				)
	_box(Vector3(1.58, 4.32, -0.85), Vector3(0.68, 1.88, 0.65), Color("af5140"))
	_box(Vector3(1.58, 5.18, -0.85), Vector3(0.87, 0.23, 0.79), BARK)
	if not summer:
		_box(Vector3(1.58, 5.35, -0.85), Vector3(0.9, 0.14, 0.82), SNOW)


func _gondola() -> void:
	var corners := [
		Vector3(1.28, 0, 0.66),
		Vector3(1.01, 0, 0.93),
		Vector3(-1.01, 0, 0.93),
		Vector3(-1.28, 0, 0.66),
		Vector3(-1.28, 0, -0.66),
		Vector3(-1.01, 0, -0.93),
		Vector3(1.01, 0, -0.93),
		Vector3(1.28, 0, -0.66),
	]
	var heights := [0, 0.17, 0.32, 0.88, 0.96, 1.56, 1.85, 1.94, 2.03, 2.18]
	var radii := [0.71, 0.87, 0.98, 1, 1, 0.98, 0.94, 0.99, 0.99, 0.86]
	var colors := [
		IRON,
		Color("a7203a"),
		RED,
		CREAM,
		Color("164268"),
		Color("347da0"),
		IRON,
		RED,
		Color("ff5251")
	]
	for i in 8:
		var a: Vector3 = corners[i]
		var b: Vector3 = corners[(i + 1) % 8]
		for band in colors.size():
			var h1 := Vector3.UP * float(heights[band])
			var h2 := Vector3.UP * float(heights[band + 1])
			var r1: float = radii[band]
			var r2: float = radii[band + 1]
			_quad(a * r1 + h1, a * r2 + h2, b * r2 + h2, b * r1 + h1, colors[band])
		_face(Vector3.ZERO, a * radii[0], b * radii[0], IRON)
		var top := Vector3.UP * 2.18
		_face(top, top + b * radii[-1], top + a * radii[-1], RED)
		_rod(a + Vector3.UP * 0.93, a * 0.94 + Vector3.UP * 1.9, 0.06, IRON, 0.06, 5)
		if i % 2 == 1:
			var middle := (a + b) * 0.5
			_rod(middle + Vector3.UP * 0.93, middle * 0.94 + Vector3.UP * 1.9, 0.05, IRON)
	for side in [-1, 1]:
		_box(Vector3(0, 0.63, side * 0.925), Vector3(0.28, 0.28, 0.035), CREAM, PI / 4.0)
		_box(Vector3(0, 0.63, side * 0.95), Vector3(0.13, 0.13, 0.03), RED, PI / 4.0)
		_rod(Vector3(side * 0.77, 2.12, 0), Vector3(0, 2.6, 0), 0.087, IRON)
		_rod(Vector3(side * 0.28, 3.38, -0.11), Vector3(side * 0.28, 3.38, 0.11), 0.12, IRON)
	_box(Vector3(0, 2.25, 0), Vector3(0.79, 0.16, 0.7), IRON)
	_box(Vector3(0, 2.82, 0), Vector3(0.16, 1.12, 0.19), IRON)
	_box(Vector3(0, 3.33, 0), Vector3(0.69, 0.16, 0.18), IRON)


func _bridge(summer: bool):
	var wood := Color("bd6341") if summer else TIMBER
	for side in [-1, 1]:
		var x: float = side * 6.28
		for z in [-1.25, 1.25]:
			_rod(Vector3(x, -0.6, z), Vector3(x, 9.76, z), 0.38, wood, 0.28, 10)
			for y in [0.85, 1.12, 6.85, 7.83, 9.42]:
				_rod(Vector3(x, y, z), Vector3(x, y + 0.15, z), 0.39, IRON)
			_box(Vector3(x, 9.82, z), Vector3(0.82, 0.18, 0.82), GOLD if summer else SNOW)
			_rod(Vector3(x, 3.8, z), Vector3(x * 0.58, 7.23, z), 0.25, wood)
			_rod(Vector3(x, 3.8, z), Vector3(x * 1.63, 7.23, z), 0.25, wood)
			_box(Vector3(0, 7.31, z), Vector3(34, 0.53, 0.43), BARK)
			for i in range(-8, 9):
				_box(Vector3(i * 1.9, 8.52, z), Vector3(0.15, 1.68, 0.15), wood)
			_box(Vector3(0, 9.20, z), Vector3(34, 0.21, 0.26), wood)
			if not summer:
				_box(Vector3(0, 9.37, z), Vector3(34, 0.19, 0.33), SNOW)
		_box(Vector3(x, 1.0, 0), Vector3(0.6, 0.42, 3.1), BARK)
		_box(Vector3(x, 7.12, 0), Vector3(0.6, 0.42, 3.1), BARK)
	for i in 60:
		_box(
			Vector3((i - 29.5) * 0.56, 7.68, 0),
			Vector3(0.54, 0.24, 3.7),
			wood.lightened(i % 3 * 0.063)
		)
	for i in range(-9, 10):
		var x := i * 0.60
		var p := Vector3(x, 7.12 - 0.56 * cos(x * 0.25), 1.69)
		var a := p - Vector3(0.285, 0, 0)
		var b := p + Vector3(0.285, 0, 0)
		var c := p - Vector3(0, 0.67, 0.06)
		var col: Color = [GOLD, RED, Color("11dbdf"), CREAM][posmod(i, 4)]
		_face(a, c, b, col)
		_face(a, b, c, col)
		_rod(p - Vector3(0.33, 0, 0), p + Vector3(0.33, 0, 0), 0.034, IRON)
