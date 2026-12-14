extends Node3D
const Land := preload("res://world/landscape.gd")
const Rider := preload("res://art/rider.gd")
const Props := preload("res://art/props.gd")
const Run := preload("res://game/run.gd")

var camera: Camera3D
var landscape: Land
var rider: Rider
var bubble := MeshInstance3D.new()
var shadow := MeshInstance3D.new()
var models := {}
var props := Props.new()
var objects := Node3D.new()
var spray: Array[CPUParticles3D] = []
var time := 0.0
var cam_x := 0.0
var cam_y := 0.0


func _ready():
	add_child(objects)
	for side in [-1, 1]:
		var trail := CPUParticles3D.new()
		trail.emitting = false
		trail.amount = 65
		trail.lifetime = 0.34
		trail.direction = Vector3(1.7 * side, 2, 1.3)
		trail.spread = 32
		trail.gravity = Vector3(0, -12, 0)
		trail.initial_velocity_min = 2.0
		trail.initial_velocity_max = 5.0
		trail.scale_amount_min = 0.015
		trail.scale_amount_max = 0.096
		trail.scale_amount_curve = Curve.new()
		trail.scale_amount_curve.add_point(Vector2(0, 1))
		trail.scale_amount_curve.add_point(Vector2(1, 0))
		var flake := SphereMesh.new()
		flake.radial_segments = 5
		flake.rings = 3
		flake.material = _flat(Color.WHITE)
		trail.mesh = flake
		add_child(trail)
		spray.append(trail)
	var globe := SphereMesh.new()
	globe.height = 2.9
	globe.radius = 1.45
	var shell := ShaderMaterial.new()
	shell.shader = preload("res://world/shield.gdshader")
	globe.material = shell
	bubble.mesh = globe
	add_child(bubble)
	bubble.visible = false
	var disc := CylinderMesh.new()
	disc.height = 0.006
	disc.top_radius = 1.05
	disc.bottom_radius = 1.05
	disc.material = _flat(Color("12306548"))
	shadow.mesh = disc
	add_child(shadow)


func _flat(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if tint.a < 1:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


func set_level(summer: bool, color: Color):
	if landscape:
		remove_child(landscape)
		landscape.queue_free()
	landscape = Land.new()
	landscape.summer = summer
	add_child(landscape)
	set_color(color)
	for kind in ["tall", "low", "bar", "ramp", "coin", "heart", "shield", "magnet", "boost"]:
		models[kind] = props.make(kind, summer)


func set_color(color: Color):
	if rider:
		rider.queue_free()
	rider = Rider.new()
	rider.summer = landscape.summer
	rider.tube_color = color
	add_child(rider)


func reset(length := INF):
	for item in objects.get_children():
		item.queue_free()
	landscape.set_finish(length)
	landscape.update_view(0, 0)
	bubble.visible = false
	for trail in spray:
		trail.emitting = false
		trail.restart()
		trail.emitting = false
	cam_x = 0.0
	cam_y = 0.0


func menu(dt: float):
	time += dt
	landscape.update_view(0.0, dt)
	var offset := 0.94
	rider.position = Land.at(0, offset, 0.02 + 0.023 * sin(time * 2.7))
	rider.rotation = Vector3(-0.06, PI - 0.18 + sin(time * 0.68) * 0.065, 0.0)
	rider.scale = Vector3.ONE
	rider.pose(time, 0, 0, 0, true)
	shadow.position = Land.at(0, offset, 0.022)
	shadow.scale = Vector3.ONE
	shadow.rotation.x = -0.058
	camera.fov = 40
	camera.position = Land.at(0, offset - 1.31, 1.81) + Vector3(0, 0, 4.73)
	camera.look_at(Land.at(0, offset - 1.31, 1.095))


func race(run: Run, dt: float, countdown := 0.0):
	time += dt
	var d := run.d
	landscape.update_view(d, dt)
	var plane := Land.at(d, run.x)
	var air := minf(1.0, run.y / 2.5)
	rider.position = plane + Vector3.UP * (run.y + 0.026 + 0.022 * sin(time * 9.6))
	rider.scale = Vector3(1 + run.crouch * 0.14, 1 - run.crouch * 0.42, 1)
	var pitch := atan((Land.altitude(d + 1) - Land.altitude(d - 1)) * 0.5)
	var yaw := Land.facing(d)
	var spin := 0.0
	if run.ramp_start > 0:
		var t := clampf((run.d - run.ramp_start - 2.0) / 16.25, 0, 1)
		spin = TAU * smoothstep(0.0, 1.0, t)
		pitch += 0.34 - 0.58 * t
	else:
		pitch += run.y * (run.jump_time - 0.41) * 0.34
	rider.rotation = Vector3(pitch, yaw - run.lean * 0.20 + spin + PI * countdown, -run.lean * 0.11)
	rider.pose(time, run.lean, air, run.hit, run.finished)
	shadow.position = plane + Vector3.UP * 0.036
	shadow.rotation = Vector3(pitch if run.y == 0 else -0.1, yaw, 0)
	shadow.scale = Vector3.ONE * (1.0 - 0.32 * air)
	bubble.position = rider.position + Vector3.UP * 0.91
	bubble.visible = run.shield or run.boost > 0 or run.immune > 0.08 and fmod(time, 0.22) > 0.10
	for i in 2:
		var trail := spray[i]
		trail.position = plane + Vector3(-0.81 if i == 0 else 0.81, 0.13, 0.42)
		trail.emitting = run.y < 0.16 and run.d > 0 and not run.lost
		trail.color = Color("ffdd63") if run.boost > 0 else Color.WHITE
	cam_x = lerpf(cam_x, run.x, 1 - exp(-dt * 5.2))
	cam_y = lerpf(cam_y, run.y * 0.35, 1 - exp(-dt * 6.8))
	var shake := sin(time * 75) * run.hit * 0.16
	camera.fov = 56.0 + smoothstep(0, 0.65, run.boost) * 5.0 - 12 * countdown
	camera.position = (
		Land.at(d, cam_x * 0.62 + shake, 4.35 + cam_y - countdown * 2.08)
		+ Vector3(0, 0, 6.35 - countdown * 2.1).rotated(Vector3.UP, yaw)
	)
	camera.look_at(Land.at(d + 6.0, cam_x * 0.37, 1.31 + cam_y * 0.47 - countdown * 1.14))
	camera.rotate_object_local(Vector3.BACK, -run.lean * 0.019)
	_objects(run)


func _objects(run: Run):
	var items := run.course.items
	for i in range(items.size() - 1, -1, -1):
		var item := items[i]
		# Retire missed pickups before they cross the chase camera.
		var gap := item.d - run.d
		var passed := gap < (-1.25 if item.height > 0 else -4.25)
		var collected := item.done and item.height > 0
		if passed or collected:
			if item.view:
				item.view.queue_free()
			items.remove_at(i)
			continue
		if item.d > run.d + 108:
			continue
		var point := Land.at(item.d, item.lane * Run.Course.LANE, item.height)
		if not item.view:
			var obj := MeshInstance3D.new()
			obj.mesh = models[item.kind]
			obj.position = point
			obj.rotation.y = Land.facing(item.d)
			if item.kind == "ramp":
				obj.rotation.x = -0.105
			objects.add_child(obj)
			item.view = obj
		if gap < -0.3 and item.height == 0 and item.kind != "ramp":
			item.view.scale.y = maxf(0.01, smoothstep(-3.2, -0.3, gap))
		if item.height > 0:
			var phase := time * 3.2 + item.d * 0.18
			item.view.rotation.y = 0.65 * sin(phase) if item.kind == "coin" else 0.32 * sin(phase)
			point.y += 0.088 * cos(phase)
			item.view.position = point.lerp(rider.position + Vector3.UP, item.pull)
