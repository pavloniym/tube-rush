extends RefCounted
## Smooth, vertex-painted surfaces. Each independently animated part is one mesh.

var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()


func build(parent: Node3D, material: Material, label: String, at := Vector3.ZERO) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = at
	parent.add_child(part)
	return part


# Join elliptical rings, wrapping the final column back to the first.
func _connect(start: int, columns: int, rows: int) -> void:
	for j in rows:
		var offset := start + j * columns
		for i in columns:
			var a := offset + i
			var b := offset + (i + 1) % columns
			var across := _points[b] - _points[offset + posmod(i - 1, columns)]
			var along := (
				_points[a + columns if j < rows - 1 else a] - _points[a - columns if j > 0 else a]
			)
			_normals.append(across.cross(along).normalized())
			if j < rows - 1:
				_indices.append(a)
				_indices.append(a + columns)
				_indices.append(b)
				_indices.append(b)
				_indices.append(a + columns)
				_indices.append(b + columns)


func oval(
	at: Vector3, radii: Vector3, color: Color, angles := Vector3.ZERO, sides := 20, power := 1.0
) -> void:
	var basis := Basis.from_euler(angles).scaled_local(radii)
	var start := _points.size()
	var rings := sides >> 1
	for row in rings + 1:
		var pitch := (float(row) / rings - 0.5) * PI
		var radius := pow(maxf(0.001, cos(pitch)), power)
		var y := signf(pitch) * pow(absf(sin(pitch)), power)
		for i in sides:
			var a := TAU * i / sides
			var x := signf(sin(a)) * pow(absf(sin(a)), power)
			var z := signf(cos(a)) * pow(absf(cos(a)), power)
			_points.append(at + basis * Vector3(x * radius, y, z * radius))
			_colors.append(color)
	_connect(start, sides, rings + 1)


# The w component stores the radius of each section.
func sweep(
	path: Array[Vector4],
	colors: Array[Color],
	cross_axis := Vector3.RIGHT,
	depth := 1.0,
	sides := 16
) -> void:
	var start := _points.size()
	for i in path.size():
		var p := path[i]
		var d := path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]
		var tangent := Vector3(d.x, d.y, d.z).normalized()
		var z := cross_axis.cross(tangent).normalized()
		var x := tangent.cross(z)
		for k in sides:
			var a := TAU * k / sides
			_points.append(
				Vector3(p.x, p.y, p.z) + maxf(p.w, 0.0001) * (sin(a) * x + cos(a) * depth * z)
			)
			_colors.append(colors[mini(i, colors.size() - 1)])
	_connect(start, sides, path.size())


func tube(radius: float, width: float, height: float, y: float, colors: Array[Color]) -> void:
	var start := _points.size()
	const SIDES := 32
	const PANELS := 8
	const COLUMNS := 16
	for j in PANELS * COLUMNS + 1:
		# Closely spaced edge loops keep the painted stripes sharp.
		var step := j % COLUMNS
		var edge := 0.0
		if step == 5 or step == 10:
			edge = 0.47
		elif step == 6 or step == 11:
			edge = -0.47
		var angle := TAU * (j + edge) / (PANELS * COLUMNS)
		var radial := Vector3(sin(angle), 0.0, cos(angle))
		for i in SIDES:
			var a := TAU * i / SIDES
			_points.append(radial * (radius - cos(a) * width) + Vector3.UP * (y + height * sin(a)))
			var base := colors[1] if step >= 6 and step <= 10 else colors[0]
			if i > 16:
				base = colors[2] if i <= 18 else colors[3]
			_colors.append(base)
	_connect(start, SIDES, PANELS * COLUMNS + 1)
