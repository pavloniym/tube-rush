extends Node3D

const Scenery := preload("res://art/scenery.gd")
const TrackShader := preload("res://world/track.gdshader")
const SkyShader := preload("res://world/sky.gdshader")
const CHUNK := 24
const STEP := 2
const SIDES := [-1, 1]
var summer := false
var panorama := Node3D.new()
var scenery := Scenery.new()
var models := {}
var sections := {}
var track_mat := ShaderMaterial.new()
var bank_mat := StandardMaterial3D.new()
var cables: Array[Node3D] = []
var finish: Node3D
var last_chunk := -100
var clock := 0.0


static func center(d: float) -> float:
	return 8.5 * sin(d * 0.023) + 3.8 * sin(d * 0.047 + 1.7)


static func altitude(d: float) -> float:
	return -0.105 * d + 0.85 * sin(d * 0.056)


static func at(d: float, x := 0.0, h := 0.0) -> Vector3:
	return Vector3(center(d) + x, altitude(d) + h, -d)


static func facing(d: float) -> float:
	return -atan((center(d + 1) - center(d - 1)) * 0.5)


func _ready():
	track_mat.shader = TrackShader
	track_mat.set_shader_parameter("summer", summer)
	bank_mat.vertex_color_use_as_albedo = true
	bank_mat.vertex_color_is_srgb = true
	bank_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bank_mat.roughness = 1.0
	_lighting()
	add_child(panorama)
	_horizon()
	update_view(0.0, 0)


func _lighting():
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky := ShaderMaterial.new()
	sky.shader = SkyShader
	sky.set_shader_parameter("summer", summer)
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d2eaff") if summer else Color("c2daff")
	env.ambient_light_energy = 0.68
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 20.0
	env.fog_depth_end = 178.0
	env.fog_depth_curve = 1.6
	env.fog_light_color = Color("b3edff") if summer else Color("c2eaff")
	env.fog_sky_affect = 0.0
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-47, -38, 0)
	sun.light_energy = 0.94
	sun.light_color = Color("fff3d9")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	sun.shadow_opacity = 0.74
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 0.9
	add_child(sun)


func _mesh(parent: Node3D, model: Mesh, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = model
	node.position = pos
	parent.add_child(node)
	return node


func _model(
	parent: Node3D, kind: String, d: float, x: float, y: float, scale_by := 1.0, yaw := 0.0
) -> MeshInstance3D:
	if not models.has(kind):
		models[kind] = scenery.make(kind, summer)
	var obj := _mesh(parent, models[kind], at(d, x, y))
	obj.scale = Vector3.ONE * scale_by
	obj.rotation.y = yaw
	return obj


func _horizon():
	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 2:
		for i in range(-7, 8):
			var base := Vector3(
				i * 35.0 + rng.randf_range(-6, 6), -42, -178 + layer * 57 + rng.randf_range(-9, 9)
			)
			var peak := (
				base + Vector3(rng.randf_range(-13, 13), rng.randf_range(49, 87) - layer * 19, 0)
			)
			var radius := rng.randf_range(36, 58)
			var col := Color("709ad6") if layer == 0 else Color("577cc3")
			if summer:
				col = Color("78b9d1") if layer == 0 else Color("419c9e")
			var ring: Array[Vector3] = []
			var line: Array[Vector3] = []
			var middle: Array[Vector3] = []
			for j in 15:
				var a := j * TAU / 15
				var foot := base + Vector3(cos(a), 0, sin(a)) * radius * rng.randf_range(0.81, 1.16)
				ring.append(foot)
				var shoulder := foot.lerp(peak, 0.44) + Vector3(3, 0, 1.5)
				middle.append(shoulder)
				line.append(
					shoulder.lerp(
						peak, rng.randf_range(0.28, 0.76) if summer else rng.randf_range(0.04, 0.55)
					)
				)
			for j in 15:
				var k := (j + 1) % 15
				var shade := (
					(ring[j] - base).normalized().dot(Vector3(0.77, 0, 0.4))
					+ rng.randf_range(-0.24, 0.24)
				)
				var face := col.lerp(Color("daeeff"), clampf(0.16 + shade * 0.28, 0, 1))
				var cap := Color("a6c8f4").lerp(Color.WHITE, clampf(0.58 + shade * 0.75, 0, 1))
				_tri(st, peak, line[j], line[k], cap)
				_tri(st, line[j], line[k], middle[j], face)
				_tri(st, middle[j], middle[k], line[k], face)
				_tri(st, middle[j], middle[k], ring[j], face.darkened(0.07))
				_tri(st, ring[j], ring[k], middle[k], face.darkened(0.1))
	var mountain := _mesh(panorama, st.commit(), Vector3.ZERO)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.disable_fog = true
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mountain.material_override = mat
	mountain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var puff := SphereMesh.new()
	puff.radial_segments = 16
	puff.rings = 8
	var mist := StandardMaterial3D.new()
	mist.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mist.albedo_color = Color("fffefa")
	mist.disable_fog = true
	puff.material = mist
	for i in 12:
		var pos := Vector3(rng.randf_range(-163, 163), rng.randf_range(11, 44), -106)
		for j in range(-3, 4):
			var ob := _mesh(panorama, puff, pos + Vector3(j * 3, rng.randf_range(0, 1), 0))
			ob.scale = Vector3(11, rng.randf_range(7, 14) - 1.9 * abs(j), 8)
			ob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color):
	st.set_color(col)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


func update_view(d: float, dt: float):
	clock += dt
	panorama.position = Vector3(center(d) * 0.66, altitude(d), -d)
	for cabin in cables:
		cabin.position.x = center(cabin.get_meta("d")) + fposmod(clock * 2.4 + 13.0, 40.0) - 20.0
		cabin.rotation.z = sin(clock * 1.8) * 0.038
	var index := floori(d / CHUNK)
	if index == last_chunk:
		return
	last_chunk = index
	for id in sections.keys():
		if id < index - 1 or id > index + 7:
			for i in range(cables.size() - 1, -1, -1):
				if cables[i].get_parent() == sections[id]:
					cables.remove_at(i)
			sections[id].queue_free()
			sections.erase(id)
	for id in range(index - 1, index + 8):
		if not sections.has(id):
			sections[id] = _chunk(id)


func _chunk(id: int) -> Node3D:
	var chunk := Node3D.new()
	add_child(chunk)
	var start := id * CHUNK
	var rng := RandomNumberGenerator.new()
	rng.seed = 29378 + id * 731
	_ground(chunk, start)
	for side in SIDES:
		for i in 11:
			var d := start + rng.randf_range(0, CHUNK)
			var x: float = side * rng.randf_range(12.5, 35)
			var h := _bank_height(d, absf(x)) - 0.8
			var kind := "tree" if summer and i % 2 == 0 else "pine"
			_model(chunk, kind, d, x, h, rng.randf_range(0.85, 1.85), rng.randf_range(-PI, PI))
		var house: bool = (id + side) % 4 == 1 and not _has_bridge(id)
		for i in 4:
			var d := start + i * 6.0 + rng.randf_range(1, 4)
			var x := rng.randf_range(6.7, 10.8)
			if _has_bridge(id) and i in [1, 2]:
				continue
			if house and i in [1, 2]:
				if i == 1:
					_model(chunk, "cabin", start + 12, side * 9.85, 0.28, 1.0, -side * 0.92)
				continue
			var kind := "pine" if not summer or rng.randf() > 0.54 else "tree"
			_model(
				chunk,
				kind,
				d,
				side * x,
				_bank_height(d, x) - 0.38,
				rng.randf_range(0.80, 1.38),
				rng.randf_range(-PI, PI)
			)
		for i in 7:
			var d := start + i * 3.4 + rng.randf_range(0, 1.4)
			var x := rng.randf_range(5.5, 6.6)
			var kind := "rock" if i % 3 == 0 else "bush"
			_model(
				chunk,
				kind,
				d,
				side * x,
				_bank_height(d, x) - 0.22,
				rng.randf_range(0.47, 1.0),
				rng.randf_range(-PI, PI)
			)
		if (id + side) % 3 == 0:
			for i in 6:
				var d := start + i * 4.0 + 2.0
				_model(chunk, "fence", d, side * 5.48, 0.09, 1.0, facing(d)).rotation.x = -0.11
		if id % 2 == 0:
			_model(chunk, "flag", start + 3, side * 5.25, 0.1, 1.0, 0.0 if side > 0 else PI)
	if _has_bridge(id):
		_model(chunk, "bridge", start + 12, 0, 0, 1.0, facing(start + 12))
	elif not summer and id % 6 == 1:
		var d := start + 7.0
		var wire := BoxMesh.new()
		wire.size = Vector3(54, 0.066, 0.063)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("254463")
		wire.material = mat
		_mesh(chunk, wire, at(d, 0, 10.0))
		var gondola := _model(chunk, "gondola", d, 0, 6.5)
		gondola.set_meta("d", d)
		cables.append(gondola)
	return chunk


func _has_bridge(id: int) -> bool:
	return id > 0 and id % (8 if summer else 12) == (3 if summer else 6)


func _bank_height(d: float, x: float) -> float:
	if x < 5:
		return -0.06
	return (
		0.28
		+ maxf(x - 6, 0) * 0.072
		+ maxf(x - 11, 0) * (0.35 + 0.21 * sin(d * 0.17 + x * 0.12) + 0.13 * cos(d * 0.32 - x))
	)


func _ground(chunk: Node3D, start: int):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shore := SurfaceTool.new()
	shore.begin(Mesh.PRIMITIVE_TRIANGLES)
	var strips := [4.88, 5.58, 7.0, 10.0, 14.0, 20.0, 27.0, 36.0, 57.0, 82.0]
	for step in range(0, CHUNK, STEP):
		var d := start + step
		for v in [
			Vector2(-5.1, d),
			Vector2(-5.1, d + STEP),
			Vector2(5.1, d),
			Vector2(5.1, d),
			Vector2(-5.1, d + STEP),
			Vector2(5.1, d + STEP)
		]:
			st.set_uv(v)
			st.set_normal(Vector3(0, 1, -0.1).normalized())
			st.add_vertex(at(v.y, v.x))
		for side in SIDES:
			for k in strips.size() - 1:
				var x: float = strips[k]
				var x2: float = strips[k + 1]
				var a := at(d, side * x, _bank_height(d, x))
				var b := at(d, side * x2, _bank_height(d, x2))
				var c := at(d + STEP, side * x2, _bank_height(d + STEP, x2))
				var e := at(d + STEP, side * x, _bank_height(d + STEP, x))
				var color := Color("f5faff").lerp(Color("accff6"), clampf(x / 55, 0, 1))
				if summer:
					color = (
						Color("ffe094")
						if k == 0
						else Color("9cdc47").lerp(Color("248c5d"), minf(x / 28, 1))
					)
				if side > 0:
					_tri(shore, a, e, b, color)
					_tri(shore, b, e, c, color)
				else:
					_tri(shore, a, b, e, color)
					_tri(shore, b, c, e, color)
	shore.generate_normals()
	_mesh(chunk, shore.commit(), Vector3.ZERO).material_override = bank_mat
	_mesh(chunk, st.commit(), Vector3.ZERO).material_override = track_mat


func set_finish(distance: float):
	if is_instance_valid(finish):
		finish.queue_free()
	if is_inf(distance):
		return
	finish = Node3D.new()
	add_child(finish)
	finish.position = at(distance)
	finish.rotation.y = facing(distance)
	var colors := [Color("ff3e53"), Color("fff9e6"), Color("122859")]
	for side in SIDES:
		for i in 10:
			_box(Vector3(5.0 * side, i * 0.55 + 0.26, 0), Vector3(0.42, 0.56, 0.42), colors[i % 2])
	for i in 24:
		for j in 3:
			_box(
				Vector3((i - 11.5) * 0.44, 4.7 + j * 0.44, 0),
				Vector3(0.441, 0.441, 0.18),
				colors[(i + j) % 2 + 1]
			)
	_box(Vector3(0, 6.07, 0), Vector3(10.8, 0.22, 0.24), colors[0])


func _box(pos: Vector3, dimensions: Vector3, color: Color):
	var box := BoxMesh.new()
	box.size = dimensions
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	box.material = mat
	_mesh(finish, box, pos)
