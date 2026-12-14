extends RefCounted

# Distances are in metres. Only a short stretch of the course is active at a time.
const LANE := 3.2
const LENGTHS := [1260.0, 1590.0]
const NAMES := ["Снежный перевал", "Горная река"]
const BONUS := ["magnet", "heart", "shield", "boost"]
const PATTERNS := [
	["tall", "", "low"],
	["", "bar", ""],
	["low", "low", "low"],
	["bar", "tall", ""],
	["tall", "", "tall"],
	["", "low", "bar"],
	["bar", "bar", "bar"],
	["tall", "low", ""],
	["", "tall", "tall"],
]


class Item:
	var d: float
	var lane: int
	var kind: String
	var height: float
	var done := false
	var view: Node3D
	var pull := 0.0

	func _init(z: float, x: int, type: String, y: float):
		d = z
		lane = x
		kind = type
		height = y


var items: Array[Item] = []
var summer: bool
var length: float
var rng := RandomNumberGenerator.new()
var row := 0
var next := 40.0
var previous := 0
var last_pattern := -1


func _init(level: int, infinite: bool):
	summer = level == 1
	length = INF if infinite else LENGTHS[level]
	if infinite:
		rng.randomize()
	else:
		rng.seed = 7321 + level
	for i in 6:
		items.append(Item.new(12 + i * 3.3, 0, "coin", 0.96))
	extend(0.0)


func extend(distance: float):
	while next < distance + 146.0 and next < length - 26.0:
		_add_row()


func _add_row():
	var pattern: Array
	var route := 0
	var mir := -1 if rng.randi_range(0, 1) else 1
	var spacing := 30.0 if row < 8 else 27.0
	if row < 5:
		pattern = [
			["", "tall", ""],
			["low", "low", "low"],
			["bar", "bar", "bar"],
			["tall", "ramp", "tall"],
			["", "tall", "low"]
		][row]
		mir = -1 if summer else 1
		route = [-1, -1, 0, 0, -1][row] * mir
	elif row % 6 == 3:
		route = rng.randi_range(-1, 1)
		pattern = ["low", "tall", "low"]
		pattern[route * mir + 1] = "ramp"
	else:
		var index := rng.randi_range(0, PATTERNS.size() - 1)
		if index == last_pattern:
			index = (index + 1) % PATTERNS.size()
		last_pattern = index
		pattern = PATTERNS[index]
		if pattern.has(""):
			route = (pattern.find("") - 1) * mir
		else:
			route = previous
	var action: String = pattern[route * mir + 1]
	var bonus := ""
	if row % 4 == 1:
		bonus = BONUS[(row / 4) % BONUS.size()]
	for lane in range(-1, 2):
		var kind: String = pattern[1 + lane * mir]
		if not kind.is_empty():
			items.append(Item.new(next, lane, kind, 0))
	for i in 3:
		var pos := next - 10.0 + i * 3.2
		var h := 0.97
		if action == "low" and i == 2:
			h = 2.2
		if action == "bar" and i == 2:
			h = 0.54
		items.append(Item.new(pos, route, "coin", h))
	if action == "ramp":
		spacing = 37.0
		for i in 6:
			var t := i / 5.0
			var kind := bonus if i == 3 and bonus != "" else "coin"
			items.append(
				Item.new(
					next + 2.0 + 3.25 * i,
					route,
					kind,
					0.96 + 1.35 * (1.0 - t) + 10.5 * t * (1.0 - t)
				)
			)
		for lane in range(-1, 2):
			items.append(Item.new(next + 11.0, lane, "low", 0.0))
	else:
		if action != "bar":
			items.append(Item.new(next, route, "coin", 2.68 if action == "low" else 0.96))
		for i in 3:
			var kind := bonus if i == 2 and bonus != "" else "coin"
			var h := 2.0 if action == "low" and i == 0 else 0.96
			items.append(Item.new(next + 3.6 + i * 3.2, route, kind, h))
	previous = route
	next += spacing
	row += 1
