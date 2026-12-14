extends RefCounted

signal event(kind: String)
const Course := preload("res://game/course.gd")
const MAX_LIVES := 3
const SLIDE_DURATION := 0.84
const JUMP_DURATION := 0.82
var course: Course
var d := 0.0
var x := 0.0
var y := 0.0
var lane := 0
var speed := 0.0
var lean := 0.0
var jump_time := 0.0
var jump_buffer := 0.0
var ramp_start := -1.0
var crouch := 0.0
var slide := 0.0
var hit := 0.0
var immune := 0.0
var shield := false
var magnet := 0.0
var boost := 0.0
var lives := MAX_LIVES
var coins := 0
var points := 0
var finished := false
var lost := false


func _init(level: int, infinite: bool):
	course = Course.new(level, infinite)


func score() -> int:
	return int(d) + points + coins * 10


func move(dir: int):
	var target := clampi(lane + dir, -1, 1)
	if target != lane:
		lane = target
		event.emit("swipe")


func jump():
	if ramp_start < 0:
		jump_buffer = 0.16


func duck():
	if ramp_start >= 0:
		return
	jump_buffer = 0.0
	jump_time = 0.0
	y = 0.0
	slide = SLIDE_DURATION
	event.emit("slide")


func advance(dt: float):
	if finished or lost:
		return
	var base := (16.5 if course.summer else 14.0) + minf(d / 158.0, 9.0)
	speed = base * (1.0 - 0.56 * hit) * (1.38 if boost > 0 else 1.0)
	d = minf(d + speed * dt, course.length)
	course.extend(d)
	var target := lane * Course.LANE
	lean = lerpf(lean, clampf((target - x) * 0.75, -1, 1), 1.0 - exp(-dt * 14))
	x = move_toward(x, target, 15.8 * dt)
	magnet = maxf(0, magnet - dt)
	boost = maxf(0, boost - dt)
	immune = maxf(0, immune - dt)
	hit = maxf(0, hit - dt * 1.65)
	slide = maxf(0, slide - dt)
	_height(dt)
	crouch = move_toward(crouch, 1.0 if slide > 0 else 0.0, dt * 13.0)
	for item in course.items:
		if not item.done:
			_interact(item, dt)
			if lost:
				return
	if d >= course.length and not lost:
		finished = true
		event.emit("finish")


func _height(dt: float):
	if ramp_start >= 0:
		var travel := d - ramp_start
		if travel < 2:
			y = maxf(0, (travel + 2) * 0.3375)
		else:
			var t := clampf((travel - 2) / 16.25, 0.0, 1.0)
			y = 1.35 * (1.0 - t) + 10.5 * t * (1.0 - t)
			if t >= 1:
				ramp_start = -1
				event.emit("land")
		return
	if jump_buffer > 0 and jump_time <= 0:
		jump_time = JUMP_DURATION
		jump_buffer = 0
		slide = 0
		event.emit("jump")
	jump_buffer = maxf(0.0, jump_buffer - dt)
	if jump_time > 0:
		jump_time = maxf(0, jump_time - dt)
		var t := jump_time / JUMP_DURATION
		y = 7.6 * t * (1.0 - t)
		if jump_time == 0:
			event.emit("land")


func _interact(item: Course.Item, dt: float):
	var dz := item.d - d
	var dx := absf(item.lane * Course.LANE - x)
	if item.height > 0:
		_pickup(item, dt, dz, dx)
		return
	if item.kind == "ramp":
		if dz <= 2 and dz >= -0.5 and dx < 1.55 and y < 0.85:
			ramp_start = item.d
			jump_time = 0.0
			slide = 0
			item.done = true
			points += 50
			event.emit("ramp")
		return
	if dz > 0.84 or dz < -0.8 or dx > 1.51:
		return
	if (item.kind == "low" and y > 0.87) or (item.kind == "bar" and slide > 0) or y > 2.55:
		if dz <= 0.0:
			item.done = true
			points += 25
			event.emit("clear")
		return
	item.done = true
	if immune > 0 or boost > 0:
		return
	immune = 1.65
	if shield:
		shield = false
		event.emit("break")
		return
	hit = 1.0
	lives -= 1
	event.emit("hit")
	if lives == 0:
		lost = true
		event.emit("lose")


func _pickup(item: Course.Item, dt: float, dz: float, dx: float):
	if item.kind == "coin" and ((magnet > 0 and dz < 11 and dz > -1) or item.pull > 0):
		item.pull = minf(1, item.pull + dt * 4.7)
		if item.pull < 1 and dz > 0:
			return
	elif absf(dz) > 1.1 or dx > 1.45 or absf(item.height - y - 0.91) > 1.32:
		return
	item.done = true
	match item.kind:
		"coin":
			coins += 1
		"heart":
			if lives == MAX_LIVES:
				points += 100
				event.emit("heart_score")
				return
			lives = mini(lives + 1, MAX_LIVES)
		"shield":
			shield = true
		"magnet":
			magnet = 9.0
		"boost":
			boost = 5.0
	event.emit(item.kind)
