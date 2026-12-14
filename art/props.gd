extends RefCounted

## Each prop is baked once as a single indexed surface. Obstacles face +Z.
const SNOW := Color("f4fbff")
const INK := Color("182844")
const RED := Color("f63743")
const CORAL := Color("ff6a42")
const GOLD := Color("ffce22")
const LEMON := Color("fff477")
const WOOD := Color("925032")
const BARK := Color("663637")
const CUT := Color("ffc06e")
const LEAF := Color("8ed935")
const OCEAN := Color("1268cb")
const AQUA := Color("36e0ff")

var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()


func make(kind: String, summer: bool) -> Mesh:
	_vertices.clear()
	_normals.clear()
	_colors.clear()
	_indices.clear()
	match kind:
		"tall":
			if summer:
				_boulder()
			else:
				_snowman()
		"low":
			if summer:
				_log()
			else:
				_stump()
		"bar":
			_bar(summer)
		"ramp":
			_ramp(summer)
		"coin":
			_coin()
		"heart":
			_heart()
		"magnet":
			_magnet()
		"shield":
			_shield()
		"boost":
			_boost()
		_:
			push_error("Unknown track prop: " + kind)
			return null

	var surface := []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = _vertices
	surface[Mesh.ARRAY_NORMAL] = _normals
	surface[Mesh.ARRAY_COLOR] = _colors
	surface[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.3 if kind in ["coin", "heart", "shield", "magnet", "boost"] else 0.79
	mesh.surface_set_material(0, material)
	return mesh


func _primitive(mesh: PrimitiveMesh, pos: Vector3, basis: Basis, tint: Color) -> void:
	var arrays := mesh.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normal_basis := basis.inverse().transposed()
	var offset := _vertices.size()
	for i in points.size():
		_vertices.append(pos + basis * points[i])
		_normals.append((normal_basis * normals[i]).normalized())
		_colors.append(tint)
	for index in indices:
		_indices.append(offset + index)


func _ball(
	pos: Vector3, radii: Vector3, tint: Color, segments := 10, basis := Basis.IDENTITY
) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = segments
	sphere.rings = maxi(3, segments >> 1)
	_primitive(sphere, pos, basis * Basis.from_scale(radii * 2.0), tint)


func _box(pos: Vector3, size: Vector3, tint: Color, basis := Basis.IDENTITY) -> void:
	var box := BoxMesh.new()
	box.size = size
	_primitive(box, pos, basis, tint)


func _tube(a: Vector3, b: Vector3, bottom: float, top: float, tint: Color, sides := 10) -> void:
	var cylinder := CylinderMesh.new()
	cylinder.height = a.distance_to(b)
	cylinder.bottom_radius = bottom
	cylinder.top_radius = top
	cylinder.radial_segments = sides
	cylinder.rings = 0
	_primitive(cylinder, (a + b) * 0.5, Basis(Quaternion(Vector3.UP, a.direction_to(b))), tint)


func _face(points: PackedVector3Array, outward: Vector3, tint: Color) -> void:
	var offset := _vertices.size()
	var normal := (points[1] - points[0]).cross(points[2] - points[0]).normalized()
	var clockwise := normal.dot(outward) < 0
	if clockwise:
		normal = -normal
	for p in points:
		_vertices.append(p)
		_normals.append(normal)
		_colors.append(tint)
	for i in range(1, points.size() - 1):
		_indices.append(offset)
		_indices.append(offset + i if clockwise else offset + i + 1)
		_indices.append(offset + i + 1 if clockwise else offset + i)


## Extrude a silhouette along Z, including both faces so pickups can rotate.
func _badge(
	shape: PackedVector2Array,
	radius: float,
	depth: float,
	tint: Color,
	center := Vector3.ZERO,
	bevel := 0.0
) -> void:
	if Geometry2D.is_polygon_clockwise(shape):
		shape.reverse()
	var triangles := Geometry2D.triangulate_polygon(shape)
	var rim := depth - bevel
	for side: float in [-1.0, 1.0]:
		var points := PackedVector3Array()
		for p in shape:
			points.append(
				center + Vector3(p.x * (radius - bevel), p.y * (radius - bevel), depth * side)
			)
		for i in range(0, triangles.size(), 3):
			_face(
				[points[triangles[i]], points[triangles[i + 1]], points[triangles[i + 2]]],
				Vector3.BACK * side,
				tint
			)
		for i in shape.size():
			var a := center + Vector3(shape[i - 1].x * radius, shape[i - 1].y * radius, rim * side)
			var b := center + Vector3(shape[i].x * radius, shape[i].y * radius, rim * side)
			var outward := (b - a).cross(Vector3.BACK)
			if bevel > 0.0:
				_face([a, b, points[i], points[i - 1]], outward, tint.lightened(0.13))
			if side > 0.0:
				var back := Vector3.FORWARD * rim * 2
				_face([a, b, b + back, a + back], outward, tint.darkened(0.24))


func _star() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 10:
		points.append(Vector2.DOWN.rotated(i * PI / 5) * (1.0 if i % 2 == 0 else 0.51))
	return points


func _coin() -> void:
	_tube(Vector3.FORWARD * 0.064, Vector3.BACK * 0.064, 0.435, 0.435, Color("f59614"), 32)
	for z: float in [-1.0, 1.0]:
		var axis := Vector3.BACK * z
		_tube(axis * 0.064, axis * 0.092, 0.435, 0.406, LEMON, 32)
		_tube(axis * 0.092, axis * 0.10, 0.40, 0.395, GOLD, 32)
		_tube(axis * 0.10, axis * 0.106, 0.339, 0.331, Color("d77613"), 32)
		_tube(axis * 0.106, axis * 0.11, 0.306, 0.306, Color("ffae11"), 32)
	_badge(_star(), 0.284, 0.141, LEMON, Vector3.UP * 0.018, 0.028)


func _heart() -> void:
	var shape := PackedVector2Array()
	for i in 32:
		var t := TAU * i / 32
		var y := 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)
		shape.append(Vector2(16 * pow(sin(t), 3), y + 2.5) / 16.0)
	_badge(shape, 0.54, 0.11, Color("bd1248"), Vector3.ZERO, 0.03)
	_badge(shape, 0.50, 0.165, Color("ff2544"), Vector3.ZERO, 0.05)
	for z: float in [-0.168, 0.168]:
		_ball(
			Vector3(-0.299, 0.256, z),
			Vector3(0.105, 0.047, 0.018),
			SNOW,
			10,
			Basis(Vector3.BACK, 0.6)
		)


func _magnet() -> void:
	for s: float in [-1.0, 1.0]:
		var shape := PackedVector2Array([Vector2(1.0 * s, 0.52)])
		for i in 11:
			var p := Vector2.RIGHT.rotated(-i * PI / 20)
			shape.append(Vector2(s * p.x, p.y))
		for i in range(10, -1, -1):
			var p := Vector2.RIGHT.rotated(-i * PI / 20)
			shape.append(Vector2(s * p.x, p.y) * 0.41)
		shape.append(Vector2(0.41 * s, 0.52))
		_badge(shape, 0.5, 0.15, RED if s < 0 else OCEAN, Vector3.ZERO, 0.027)
		_box(Vector3(0.353 * s, 0.286, 0), Vector3(0.298, 0.064, 0.303), INK)
		_box(Vector3(0.353 * s, 0.412, 0), Vector3(0.298, 0.193, 0.303), SNOW)


func _shield() -> void:
	var shape := PackedVector2Array(
		[
			Vector2(0, 1),
			Vector2(0.46, 0.8),
			Vector2(0.9, 0.72),
			Vector2(0.86, -0.07),
			Vector2(0.75, -0.39),
			Vector2(0.53, -0.67),
			Vector2(0, -1.03),
			Vector2(-0.53, -0.67),
			Vector2(-0.75, -0.39),
			Vector2(-0.86, -0.07),
			Vector2(-0.9, 0.72),
			Vector2(-0.46, 0.8)
		]
	)
	_badge(shape, 0.56, 0.09, OCEAN, Vector3.ZERO, 0.04)
	_badge(shape, 0.51, 0.132, AQUA, Vector3.ZERO, 0.035)
	_badge(shape, 0.415, 0.16, Color("1680e8"), Vector3.ZERO, 0.02)
	_badge(_star(), 0.30, 0.177, SNOW, Vector3.UP * 0.02)


func _boost() -> void:
	var shape := PackedVector2Array(
		[
			Vector2(0.15, 1),
			Vector2(0.78, 1),
			Vector2(0.2, 0.22),
			Vector2(0.74, 0.22),
			Vector2(-0.52, -1),
			Vector2(-0.19, -0.14),
			Vector2(-0.77, -0.14)
		]
	)
	_badge(shape, 0.605, 0.11, Color("f8670e"), Vector3.ZERO, 0.032)
	_badge(shape, 0.52, 0.155, Color("fff237"), Vector3.ZERO, 0.03)


func _snowman() -> void:
	_ball(Vector3(0, 0.45, 0), Vector3(0.79, 0.63, 0.74), SNOW, 18)
	_ball(Vector3(0, 1.067, 0), Vector3(0.61, 0.52, 0.57), SNOW, 16)
	_ball(Vector3(0, 1.743, 0), Vector3(0.514, 0.465, 0.503), SNOW, 18)
	for s: float in [-1, 1]:
		var hand := Vector3(s * 1.015, 1.53 + 0.10 * s, 0.12)
		var elbow := Vector3(s * 0.81, 1.227 + 0.06 * s, 0.11)
		_tube(Vector3(0, 1.05, 0), elbow, 0.069, 0.044, WOOD, 7)
		_tube(elbow, hand, 0.052, 0.028, WOOD, 7)
		_tube(elbow.lerp(hand, 0.37), hand + Vector3(0.165 * s, -0.123, 0), 0.037, 0.021, WOOD, 7)
		_ball(Vector3(0.187 * s, 1.784, 0.451), Vector3(0.062, 0.083, 0.042), INK)
		_ball(Vector3(0.187 * s - 0.012, 1.815, 0.488), Vector3.ONE * 0.018, SNOW, 6)
		_ball(
			Vector3(0.289 * s, 1.651, 0.397),
			Vector3(0.085, 0.042, 0.029),
			Color("ffa3a2"),
			8,
			Basis(Vector3.UP, 0.60 * s)
		)
	_tube(Vector3(0, 1.72, 0.45), Vector3(0.159, 1.755, 0.853), 0.093, 0.012, Color("ff7c15"), 10)
	for i in range(-2, 3):
		_ball(
			Vector3(i * 0.077, 1.579 + 0.016 * i * i, 0.479 - i * i * 0.002),
			Vector3.ONE * 0.025,
			INK,
			7
		)
	for p in [Vector3(0, 0.532, 0.728), Vector3(0, 0.879, 0.538), Vector3(0, 1.165, 0.553)]:
		_ball(p, Vector3.ONE * 0.076, INK, 8)
	# Ribbed cap and striped scarf.
	_ball(Vector3(0.035, 2.084, 0), Vector3(0.45, 0.288, 0.448), RED, 16)
	_ball(Vector3(0.175, 2.37, 0), Vector3.ONE * 0.135, GOLD)
	var tilt := Vector3(-0.109, 0.994, 0)
	_tube(Vector3(0, 2, 0) - tilt * 0.071, Vector3(0, 2, 0) + tilt * 0.071, 0.52, 0.493, RED, 20)
	_tube(Vector3(0, 2, 0) + tilt * 0.016, Vector3(0, 2, 0) + tilt * 0.056, 0.51, 0.501, GOLD, 20)
	_ball(Vector3(0, 1.419, 0), Vector3(0.558, 0.155, 0.522), RED, 20)
	var end := Vector3(0.417, 0.815, 0.542)
	var start := Vector3(0.213, 1.435, 0.454)
	var axis := end.direction_to(start)
	var basis := Basis(Quaternion(Vector3.UP, axis))
	_box((start + end) / 2, Vector3(0.228, start.distance_to(end), 0.13), RED, basis)
	for i in 2:
		_box(end + axis * (0.08 + i * 0.114), Vector3(0.232, 0.06, 0.135), GOLD, basis)


func _stump() -> void:
	_tube(Vector3(0, -0.08, 0), Vector3(0, 0.812, 0), 0.814, 0.715, WOOD, 12)
	for i in 12:
		var axis := Vector3.BACK.rotated(Vector3.UP, i * TAU / 12)
		var radius := 0.094 if i % 2 == 0 else 0.061
		_tube(
			axis * 0.781,
			axis * 0.687 + Vector3.UP * 0.768,
			radius,
			radius * 0.8,
			BARK if i % 3 == 0 else Color("af6337"),
			6
		)
		if i % 2 == 0:
			_tube(axis * 0.976, axis * 0.56 + Vector3.UP * 0.45, 0.159, 0.177, WOOD, 7)
		_ball(
			axis * 0.607 + Vector3.UP * 0.798,
			Vector3(0.236, 0.125 + (i % 3) * 0.047, 0.241),
			SNOW,
			8
		)
	_tube(Vector3.UP * 0.80, Vector3.UP * 0.92, 0.607, 0.614, CUT, 14)
	for i in 4:
		var radius := 0.341 - i * 0.082
		var point := Vector3.UP * (0.92 + i * 0.005)
		_tube(point, point + Vector3.UP * 0.005, radius, radius, WOOD if i % 2 == 0 else CUT, 13)


func _log() -> void:
	var axis := Vector3(0.975, 0.017, 0.218).normalized()
	var center := Vector3.UP * 0.327
	_tube(center - axis, center + axis, 0.423, 0.378, WOOD, 12)
	for i in 12:
		var normal := Vector3.DOWN.rotated(axis, i * TAU / 12)
		_tube(
			center - axis + normal * 0.397,
			center + axis + normal * 0.351,
			0.055,
			0.045,
			BARK if i % 3 == 0 else Color("b76732"),
			6
		)
	for s: float in [-1.0, 1.0]:
		var edge := axis * s
		for i in 5:
			var radius := 0.329 - i * 0.065
			_tube(
				center + edge * (1 + 0.004 * i),
				center + edge * (1.004 + 0.004 * i),
				radius,
				radius,
				WOOD if i % 2 != 0 else CUT,
				12
			)
		var base := center + axis * s * 0.45
		var tip := base + Vector3(0.21 * s, 0.575, s * 0.219)
		_tube(base, tip, 0.179, 0.102, WOOD, 8)
		_tube(tip, tip + Vector3.UP * 0.019, 0.087, 0.084, CUT, 8)
		var size := 0.473 if s < 0 else 0.437
		_tube(center + edge * 0.77, center + edge * 0.914, size, size - 0.004, GOLD, 16)
		_tube(center + edge * 0.696, center + edge * 0.766, size, size, RED, 16)


func _boulder() -> void:
	# Offset rings break up the outline. Flat-shaded facets catch the sunlight.
	var lower := PackedVector3Array()
	var levels := [
		Vector3(0, -0.15, 1.03),
		Vector3(-0.018, 0.84, 1.059),
		Vector3(-0.114, 1.687, 0.844),
		Vector3(-0.122, 1.824, 0.852),
		Vector3(-0.091, 2.116, 0.574),
		Vector3(-0.075, 2.243, 0.203)
	]
	var shades := [
		Color("53546c"), Color("787286"), Color("8a8ca2"), Color("53842c"), LEAF, Color("ade737")
	]
	for level in levels.size():
		var ring := PackedVector3Array()
		var base: Vector3 = levels[level]
		for i in 9:
			var t := TAU * i / 9 + sin(level * 1.57) * 0.15
			var radius := base.z * (0.975 + 0.058 * cos(i * 2.12))
			ring.append(
				Vector3(
					base.x + cos(t) * radius,
					base.y + sin(i * 2.04 + level) * 0.09,
					sin(t) * radius * 0.88
				)
			)
		if level > 0:
			for i in ring.size():
				var outward := lower[i] + lower[i - 1]
				outward.y = 0.0
				var tint: Color = shades[level]
				_face([lower[i - 1], lower[i], ring[i]], outward, tint.darkened(0.05 * (i % 3)))
				_face([lower[i - 1], ring[i], ring[i - 1]], outward, tint.lightened(0.06 * (i % 4)))
		lower = ring
	_face(lower, Vector3.UP, LEAF)
	for i in 3:
		var center := Vector3(-0.551 + i * 0.437, 2.044 + 0.167 * (i % 2), 0.45 - i * 0.049)
		_ball(
			center + Vector3(0.106, -0.038, 0),
			Vector3(0.151, 0.058, 0.081),
			Color("51a521"),
			7,
			Basis(Vector3.BACK, 0.71)
		)
		for j in 5:
			var axis := Vector3.UP.rotated(Vector3.BACK, TAU * j / 5)
			_ball(center + axis * 0.095, Vector3.ONE * 0.073, SNOW if i != 1 else CORAL, 6)
		_ball(center + Vector3.BACK * 0.058, Vector3.ONE * 0.068, GOLD, 6)


func _bar(summer: bool) -> void:
	for s: float in [-1, 1]:
		var post := Vector3.RIGHT * s * 1.409
		_box(post + Vector3.UP * 1.534, Vector3(0.201, 3.068, 0.294), INK)
		_box(post + Vector3.UP * 0.186, Vector3(0.262, 0.376, 0.413), RED)
		for y: float in [0.55, 1.15, 2.91]:
			_box(post + Vector3.UP * y, Vector3(0.222, 0.174, 0.323), GOLD)
		_ball(post + Vector3.UP * 3.094, Vector3(0.148, 0.17, 0.148), GOLD)
	_box(Vector3(0, 2.161, 0), Vector3(3.018, 1.362, 0.33), INK)
	_box(Vector3(0, 2.161, 0), Vector3(3.024, 1.219, 0.352), RED)
	for i in 5:
		var x := i * 0.533 - 1.435
		_face(
			[
				Vector3(x, 1.552, 0.178),
				Vector3(x + 0.237, 1.552, 0.178),
				Vector3(x + 0.648, 2.77, 0.178),
				Vector3(x + 0.411, 2.77, 0.178)
			],
			Vector3.BACK,
			SNOW
		)
	if not summer:
		_ball(Vector3(0, 2.807, 0), Vector3(1.47, 0.159, 0.257), SNOW, 16)
	_tube(Vector3(0, 2.291, 0.153), Vector3(0, 2.291, 0.262), 0.794, 0.791, INK, 24)
	_tube(Vector3(0, 2.291, 0.262), Vector3(0, 2.291, 0.284), 0.741, 0.733, SNOW, 24)
	_tube(Vector3(0, 2.291, 0.284), Vector3(0, 2.291, 0.305), 0.677, 0.67, OCEAN, 24)
	var arrow := PackedVector2Array(
		[
			Vector2(-0.355, 0.847),
			Vector2(0.355, 0.847),
			Vector2(0.355, 0.06),
			Vector2(0.954, 0.06),
			Vector2(0, -0.934),
			Vector2(-0.954, 0.06),
			Vector2(-0.355, 0.06)
		]
	)
	_badge(arrow, 0.612, 0.038, SNOW, Vector3(0, 2.291, 0.312))


func _ramp(summer: bool) -> void:
	var slope := Basis(Vector3.RIGHT, atan(1.35 / 4))
	var center := Vector3(0, 0.675, 0)
	var length := Vector2(4, 1.35).length()
	var deck := Color("09858f") if summer else OCEAN
	_box(center + slope * Vector3.DOWN * 0.064, Vector3(2.84, 0.128, length), deck, slope)
	for side: float in [-1.0, 1.0]:
		var x := 1.39 * side
		_face(
			[Vector3(x, 0, 2), Vector3(x, 0, -2), Vector3(x, 1.348, -2)], Vector3.RIGHT * side, INK
		)
		var rail := center + slope * Vector3(1.29 * side, 0.024, 0)
		_box(rail, Vector3(0.27, 0.17, length), RED, slope)
		_box(
			center + slope * Vector3(1.097 * side, 0.005, 0),
			Vector3(0.089, 0.015, length),
			SNOW,
			slope
		)
		for i in 6:
			_box(
				rail + slope * Vector3(0, 0, (i - 2.5) * 0.69),
				Vector3(0.275, 0.175, 0.332),
				SNOW,
				slope
			)
		for i in 3:
			var base := center + slope * Vector3(0, 0.014, i * 1.22 - 1.87)
			var corner := slope * Vector3(side * 0.91, 0, 0.612)
			var edge := base + slope * Vector3(0, 0, 0.136)
			var end := base + slope * Vector3(0, 0, 0.564)
			_face([edge, edge + corner, end + corner, end], Vector3.UP, GOLD)
			_face([base, base + corner, edge + corner, edge], Vector3.UP, LEMON)
	_box(Vector3(0, 0.637, -1.932), Vector3(2.795, 1.278, 0.128), INK)
