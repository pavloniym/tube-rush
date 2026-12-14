extends Node3D
## A small articulated fox. All measurements are in metres, with -Z forward.

const Shapes := preload("res://art/rider_mesh.gd")
const FUR := Color("ff7a19")
const LIGHT_FUR := Color("ff9c34")
const CHOCOLATE := Color("692b24")
const CREAM := Color("fff3d4")
const INK := Color("1e2242")
const BLUE := Color("24417c")
const TEAL := Color("00d4ce")
const PETROL := Color("008299")
const GOLD := Color("ffb713")

var summer := false
var tube_color := Color("#ff443b")

var _matte := StandardMaterial3D.new()
var _gloss := StandardMaterial3D.new()
var _body := Node3D.new()
var _head := Node3D.new()
var _eyes: Node3D
var _arms: Array[Node3D] = []
var _tail: Node3D
var _scarf: Node3D


func _ready() -> void:
	for material in [_matte, _gloss]:
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
	_matte.roughness = 0.81
	_gloss.roughness = 0.27
	_body.name = "Fox"
	_head.name = "Head"
	add_child(_body)
	_body.add_child(_head)
	_body.position.y = 0.52
	_head.position.y = 0.85
	_make_tube()
	_make_body()
	_make_head()
	_make_goggles()


func pose(time: float, lean: float, air: float, hit: float, celebrating: bool) -> void:
	var bob := sin(3.6 * time)
	var shake := hit * sin(36.0 * time)
	_body.position.y = 0.52 + bob * 0.012 - hit * 0.035
	_body.rotation = Vector3(0.07 * air, -0.15 * lean, -0.23 * lean + 0.09 * shake)
	_head.rotation = Vector3(0.03 * bob + 0.12 * air, -0.19 * lean, -0.09 * lean)
	if celebrating:
		_head.rotation += Vector3(0.22, 0.13 * sin(time * 1.7), 0.10 * bob)
	var blink := clampf(absf(fmod(time + 1.0, 3.95) - 2.0) * 13.0, 0.09, 1.0)
	_eyes.scale.y = minf(blink, 1.0 - 0.88 * hit)
	_arms[0].rotation.z = -1.37 * air
	_arms[1].rotation.z = 1.37 * air
	if celebrating:
		_arms[0].rotation.z = -0.78 + 0.23 * sin(7.5 * time)
	_tail.rotation = Vector3(0.11 * bob + 0.18 * air, 0.23 * sin(5.1 * time) - lean * 0.41, 0)
	_scarf.rotation = Vector3(
		0.11 * sin(8.0 * time) - 0.21 * air, 0.15 * sin(4.0 * time) - 0.66 * lean, 0
	)


func _make_tube() -> void:
	var mesh := Shapes.new()
	mesh.tube(0.743, 0.332, 0.288, 0.301, [tube_color, CREAM, tube_color.darkened(0.32), INK])
	mesh.oval(Vector3(0, 0.21, 0), Vector3(0.52, 0.10, 0.52), INK)
	for s in [-1.0, 1.0]:
		var x: float = 0.745 * s
		(
			mesh
			. sweep(
				[
					Vector4(x, 0.55, -0.286, 0.058),
					Vector4(x, 0.658, -0.255, 0.054),
					Vector4(x, 0.679, -0.211, 0.054),
					Vector4(x, 0.679, 0.11, 0.054),
					Vector4(x, 0.655, 0.164, 0.054),
					Vector4(x, 0.55, 0.196, 0.058),
				],
				[INK]
			)
		)
		for z in [-0.275, 0.19]:
			mesh.oval(Vector3(x, 0.56, z), Vector3(0.100, 0.05, 0.098), INK)
			mesh.oval(Vector3(x, 0.599, z), Vector3(0.07, 0.025, 0.07), GOLD)
	mesh.build(self, _gloss, "Tube")


func _make_body() -> void:
	var coat := Shapes.new()
	var coat_color := GOLD if summer else BLUE
	coat.oval(Vector3(0, 0.14, 0), Vector3(0.425, 0.414, 0.36), coat_color)
	coat.oval(Vector3(0, 0.19, -0.328), Vector3(0.17, 0.225, 0.053), CREAM)
	for s in [-1.0, 1.0]:
		var side: float = s
		var arm := Shapes.new()
		arm.oval(
			Vector3(0.17 * side, -0.061, 0),
			Vector3(0.286, 0.145, 0.152),
			FUR if summer else BLUE,
			Vector3(0, 0, -0.27 * side)
		)
		arm.oval(
			Vector3(0.292 * side, -0.09, 0),
			Vector3(0.066, 0.149, 0.145),
			GOLD,
			Vector3(0, 0, -0.27 * side)
		)
		var paw := CHOCOLATE if summer else TEAL
		arm.oval(Vector3(0.409 * side, -0.13, -0.011), Vector3(0.15, 0.141, 0.138), paw)
		arm.oval(Vector3(0.38 * side, -0.055, -0.10), Vector3(0.074, 0.085, 0.069), paw)
		_arms.append(arm.build(_body, _matte, "Paw", Vector3(0.314 * side, 0.32, -0.086)))
		var x := 0.224 * side
		coat.oval(Vector3(x, 0.114, -0.385), Vector3(0.171, 0.17, 0.257), BLUE)
		coat.oval(
			Vector3(x, 0.19, -0.60),
			Vector3(0.192, 0.224, 0.167),
			CHOCOLATE if summer else INK,
			Vector3(0.16, 0, -0.22 * side)
		)
		coat.oval(
			Vector3(x, 0.187, -0.706),
			Vector3(0.17, 0.20, 0.075),
			GOLD,
			Vector3(0.16, 0, -0.22 * side)
		)
		for y in [0.13, 0.213, 0.29]:
			coat.oval(
				Vector3(x, y, -0.774 + (y - 0.19) * 0.16),
				Vector3(0.115, 0.016, 0.014),
				Color("c85523"),
				Vector3(0.16, 0, -0.22 * side),
				12
			)
	coat.oval(Vector3(0, 0.427, 0), Vector3(0.473, 0.139, 0.41), PETROL)
	coat.oval(Vector3(0, 0.494, 0), Vector3(0.48, 0.128, 0.428), TEAL, Vector3(0, 0, 0.10))
	coat.oval(Vector3(-0.233, 0.446, 0.34), Vector3(0.17, 0.131, 0.136), TEAL)
	coat.build(_body, _matte, "Jacket")
	var scarf := Shapes.new()
	for i in 2:
		var length := 1.0 if i == 0 else 0.72
		var dx := -0.40 if i == 0 else 0.15
		var dy := -0.18 if i == 0 else -0.26
		scarf.sweep(
			[
				Vector4(0, 0, 0, 0.09),
				Vector4(dx * 0.4, dy * 0.4, 0.3, 0.113),
				Vector4(dx * 0.75, dy, 0.55 * length, 0.135),
				Vector4(dx * 0.80, dy + 0.01, 0.66 * length, 0.13),
				Vector4(dx * 0.81, dy + 0.02, 0.69 * length, 0.13),
				Vector4(dx * 0.86, dy + 0.065, 0.78 * length, 0.13),
				Vector4(dx * 0.88, dy + 0.078, 0.81 * length, 0.13),
				Vector4(dx, dy + 0.11, 0.93 * length, 0.125),
				Vector4(dx, dy + 0.12, length, 0.001)
			],
			[PETROL, TEAL, TEAL, TEAL, CREAM, CREAM, TEAL],
			Vector3.RIGHT,
			0.23
		)
	_scarf = scarf.build(_body, _matte, "Scarf", Vector3(-0.23, 0.45, 0.355))
	var tail := Shapes.new()
	tail.sweep(
		[
			Vector4(0, 0, 0, 0.12),
			Vector4(0.094, 0.04, 0.20, 0.171),
			Vector4(0.23, 0.12, 0.415, 0.236),
			Vector4(0.34, 0.19, 0.559, 0.238),
			Vector4(0.36, 0.20, 0.58, 0.235),
			Vector4(0.482, 0.345, 0.71, 0.166),
			Vector4(0.534, 0.502, 0.74, 0.056),
			Vector4(0.52, 0.56, 0.736, 0.001)
		],
		[CHOCOLATE, FUR, FUR, FUR, CREAM],
		Vector3.RIGHT,
		1.0,
		24
	)
	_tail = tail.build(_body, _matte, "Tail", Vector3(0.095, 0.177, 0.21))


func _make_head() -> void:
	var face := Shapes.new()
	var eyes := Shapes.new()
	face.oval(Vector3.ZERO, Vector3(0.587, 0.486, 0.48), FUR, Vector3.ZERO, 40, 0.92)
	face.oval(Vector3(0, -0.216, -0.274), Vector3(0.42, 0.218, 0.21), CREAM, Vector3.ZERO, 32)
	for s in [-1.0, 1.0]:
		var x: float = s
		face.sweep(
			[
				Vector4(0.335 * x, 0.202, 0.005, 0.213),
				Vector4(0.399 * x, 0.347, 0.005, 0.206),
				Vector4(0.452 * x, 0.532, 0.005, 0.155),
				Vector4(0.457 * x, 0.545, 0.005, 0.15),
				Vector4(0.489 * x, 0.7, 0.005, 0.078),
				Vector4(0.497 * x, 0.751, 0.005, 0.046),
				Vector4(0.495 * x, 0.77, 0.005, 0.001)
			],
			[FUR, FUR, FUR, CHOCOLATE],
			Vector3.RIGHT,
			0.73,
			24
		)
		face.sweep(
			[
				Vector4(0.38 * x, 0.34, -0.132, 0.11),
				Vector4(0.418 * x, 0.435, -0.12, 0.115),
				Vector4(0.468 * x, 0.59, -0.086, 0.062),
				Vector4(0.486 * x, 0.681, -0.069, 0.006)
			],
			[Color("ffb28e")],
			Vector3.RIGHT,
			0.4
		)
		face.oval(
			Vector3(0.36 * x, -0.164, -0.271),
			Vector3(0.251, 0.151, 0.151),
			CREAM,
			Vector3(0, -0.24 * x, 0.30 * x),
			24
		)
		face.sweep(
			[
				Vector4(0.415 * x, -0.15, -0.24, 0.113),
				Vector4(0.555 * x, -0.106, -0.223, 0.084),
				Vector4(0.675 * x, -0.03, -0.195, 0.001)
			],
			[CREAM],
			Vector3.UP
		)
		face.oval(
			Vector3(0.38 * x, -0.122, -0.425),
			Vector3(0.071, 0.031, 0.018),
			Color("ff906e"),
			Vector3(0, -0.48 * x, 0.05 * x)
		)
		var eye_x := 0.228 * x
		var rotation_y := -x * 0.37
		eyes.oval(
			Vector3(eye_x, 0, -0.442),
			Vector3(0.090, 0.123, 0.047),
			INK,
			Vector3(0, rotation_y, 0),
			24
		)
		eyes.oval(
			Vector3(eye_x, -0.062, -0.479),
			Vector3(0.048, 0.037, 0.009),
			Color("414778"),
			Vector3(0, rotation_y, 0)
		)
		eyes.oval(
			Vector3(eye_x + 0.029, 0.046, -0.486 + x * 0.008),
			Vector3(0.03, 0.033, 0.017),
			Color.WHITE
		)
		eyes.oval(
			Vector3(eye_x - 0.018, -0.045, -0.485 - x * 0.006),
			Vector3.ONE * 0.012,
			Color.WHITE,
			Vector3.ZERO,
			12
		)
		face.oval(
			Vector3(eye_x + 0.013 * x, 0.158, -0.409),
			Vector3(0.078, 0.024, 0.021),
			CHOCOLATE,
			Vector3(0, rotation_y, -0.14 * x)
		)
	face.oval(Vector3(0, -0.232, -0.479), Vector3(0.124, 0.097, 0.038), Color("5b1d32"))
	face.oval(Vector3(0, -0.274, -0.508), Vector3(0.072, 0.041, 0.019), Color("ff6380"))
	for x in [-0.105, 0.105]:
		face.oval(Vector3(x, -0.152, -0.451), Vector3(0.157, 0.092, 0.108), CREAM)
	face.oval(Vector3(0, -0.099, -0.552), Vector3(0.097, 0.063, 0.066), INK)
	face.oval(Vector3(0.019, -0.073, -0.613), Vector3(0.029, 0.011, 0.007), Color("9699b4"))
	face.build(_head, _matte, "Fur")
	_eyes = eyes.build(_head, _gloss, "Eyes", Vector3(0, -0.005, 0))


func _make_goggles() -> void:
	var hat := Shapes.new()
	var glasses := Shapes.new()
	if summer:
		for x in [-0.075, 0.075]:
			hat.sweep(
				[
					Vector4(x, 0.378, 0, 0.13),
					Vector4(x, 0.48, 0.02, 0.112),
					Vector4(x + 0.114, 0.595 + x * 0.5, 0.08, 0.006)
				],
				[LIGHT_FUR]
			)
	else:
		hat.oval(Vector3(0, 0.269, 0.025), Vector3(0.563, 0.334, 0.489), BLUE, Vector3.ZERO, 32)
		hat.oval(Vector3(0, 0.402, 0.025), Vector3(0.535, 0.077, 0.462), TEAL, Vector3.ZERO, 32)
		hat.oval(Vector3(0, 0.662, 0.053), Vector3.ONE * 0.147, GOLD)
		hat.oval(
			Vector3(0, 0.189, 0.03), Vector3(0.595, 0.147, 0.513), BLUE, Vector3.ZERO, 32, 0.82
		)
	var band := Vector3(0.548, 0.069, 0.449) if summer else Vector3(0.608, 0.084, 0.541)
	hat.oval(Vector3(0, 0.23, -0.003), band, INK, Vector3.ZERO, 40, 0.84)
	hat.oval(
		Vector3(0, 0.23, -0.003), band * Vector3(1.012, 0.4, 1.012), GOLD, Vector3.ZERO, 40, 0.84
	)
	hat.build(_head, _matte, "Hat")
	var frame := GOLD if summer else CREAM
	glasses.oval(Vector3(0, 0.347, -0.451), Vector3(0.123, 0.056, 0.098), frame)
	for s in [-1.0, 1.0]:
		var side: float = s
		var angle := Vector3(0.30, -0.367 * side, 0.029 * side)
		var center := Vector3(0.221 * side, 0.334, -0.399)
		var power := 0.86 if summer else 0.61
		glasses.oval(center, Vector3(0.252, 0.163, 0.106), INK, angle, 32, power)
		glasses.oval(
			center + Vector3(0.009 * side, 0.01, -0.027),
			Vector3(0.248, 0.159, 0.097),
			frame,
			angle,
			32,
			power
		)
		glasses.oval(
			center + Vector3(0.028 * side, 0.024, -0.082),
			Vector3(0.209, 0.124, 0.065),
			Color("0788d0"),
			angle,
			32,
			power
		)
		for delta in [-0.06, 0.032]:
			var offset := Basis.from_euler(angle) * Vector3(delta, 0.006, -0.152)
			glasses.oval(
				center + Vector3(0, 0, -0.004) + offset,
				Vector3(0.016 if delta < 0 else 0.034, 0.088, 0.014),
				Color("bcf5ff"),
				angle + Vector3(0, 0, 0.41)
			)
	glasses.build(_head, _gloss, "Goggles")
