extends Node

const RaceView := preload("res://world/race_view.gd")
const Run := preload("res://game/run.gd")
const Interface := preload("res://ui/interface.gd")
const Sound := preload("res://game/sound.gd")
const Profile := preload("res://game/profile.gd")

var view := RaceView.new()
var ui := Interface.new()
var audio := Sound.new()
var profile := Profile.new()
var run: Run
var state := "menu"
var previous := "menu"
var count := 0.0
var touch := -1
var touch_origin := Vector2.ZERO
var touch_action := ""
var joy_axis := Vector2.ZERO
var pointing := false


func _ready():
	get_tree().auto_accept_quit = false
	view.camera = $World/Camera
	$World.add_child(view)
	$Interface.add_child(ui)
	ui.profile = profile
	add_child(audio)
	audio.mute(profile.muted)
	_load_level()
	_menu()


func _load_level():
	view.set_level(profile.level == 1, Profile.PAINT[profile.color])
	audio.theme(profile.level)


func _state(next: String):
	state = next
	ui.state = next
	ui.zones.clear()
	ui.pressed = ""
	ui.hovered = ""
	ui.queue_redraw()
	audio.music.volume_db = -18.0 if next in ["paused", "result"] else -12.0


func _menu():
	run = null
	ui.run = null
	view.reset()
	view.menu(0)
	_state("menu")


func _start():
	run = Run.new(profile.level, profile.infinite)
	run.event.connect(_event)
	ui.run = run
	ui.message_time = 0
	ui.coin_time = 0
	ui.particles.clear()
	count = 3.0
	ui.count = count
	view.reset(run.course.length)
	view.race(run, 0, 1.0)
	_state("countdown")
	audio.play("tick")


func _event(kind: String):
	audio.play(kind)
	match kind:
		"coin":
			ui.coin_time = 0.13
			ui.burst(
				view.camera.unproject_position(view.rider.position + Vector3.UP), Color("ffdc2b"), 6
			)
		"hit":
			ui.notice("−1 ЖИЗНЬ")
		"magnet":
			ui.notice("МАГНИТ!")
		"boost":
			ui.notice("ТУРБО!")
		"heart":
			ui.notice("+1 ЖИЗНЬ")
		"heart_score":
			audio.play("heart")
			ui.notice("+100")
		"shield":
			ui.notice("ЩИТ!")
		"break":
			ui.notice("ЩИТ СПАС!")
		"ramp":
			ui.notice("ВЗЛЁТ!  +50")
		"clear":
			ui.notice("+25")
		"finish", "lose":
			var index := profile.record_id()
			ui.new_record = run.score() > profile.records[index]
			profile.records[index] = maxi(run.score(), profile.records[index])
			if run.finished:
				profile.wins[profile.level] = true
			profile.wallet += run.coins
			profile.save()
			ui.result_time = 0
			_state("result")


func _physics_process(dt: float):
	if state == "running":
		run.advance(dt)
	elif state == "countdown":
		var tick := ceili(count)
		count -= dt * 1.35
		ui.count = count
		if count <= 0:
			_state("running")
			audio.play("go")
			ui.notice("ПОЕХАЛИ!")
		elif ceili(count) != tick:
			audio.play("tick")


func _process(dt: float):
	if state in ["menu", "shop", "help"]:
		view.menu(dt)
	elif state in ["running", "countdown"]:
		view.race(run, dt, smoothstep(0.35, 3.0, count))
	elif state == "result":
		if ui.result_time == 0:
			view.race(run, 0)
		ui.result_time += dt
	ui.tick(dt)
	var id := ui.pick(ui.get_local_mouse_position())
	if id != ui.hovered:
		ui.hovered = id
	if pointing != (id != ""):
		pointing = id != ""
		Input.set_default_cursor_shape(
			Input.CURSOR_POINTING_HAND if pointing else Input.CURSOR_ARROW
		)


func _notification(what: int):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# Let the audio mixer release active streams before closing the window.
		process_mode = Node.PROCESS_MODE_DISABLED
		audio.stop_all()
		var until := Time.get_ticks_msec() + 100
		while Time.get_ticks_msec() < until:
			await get_tree().process_frame
		get_tree().quit()
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state in ["running", "countdown"]:
		_action("pause")


func _action(id: String):
	if id == "":
		return
	audio.play("click")
	match id:
		"mute":
			profile.muted = not profile.muted
			audio.mute(profile.muted)
			profile.save()
		"size":
			var window := get_window()
			window.mode = (
				Window.MODE_WINDOWED
				if window.mode == Window.MODE_FULLSCREEN
				else Window.MODE_FULLSCREEN
			)
		"help":
			_state("help")
		"back":
			if state == "shop":
				view.set_color(Profile.PAINT[profile.color])
			_state("menu")
		"shop":
			ui.preview = profile.color
			_state("shop")
		"buy":
			profile.select(ui.preview)
			_state("menu")
		"prev", "next", "switch":
			profile.level = 1 - profile.level
			profile.save()
			_load_level()
			_menu()
		"race", "endless":
			profile.infinite = id == "endless"
			profile.save()
		"play", "retry":
			_start()
		"pause":
			previous = state
			_state("paused")
		"resume":
			_state(previous)
		"home":
			_menu()
		_:
			if id.begins_with("paint"):
				ui.preview = int(id.trim_prefix("paint"))
				view.set_color(Profile.PAINT[ui.preview])


func _direction(dir: Vector2):
	if state == "menu":
		if dir.x:
			_action("next")
		elif dir.y:
			_action("race" if profile.infinite else "endless")
	elif state == "shop":
		if dir.x:
			_action("paint" + str(posmod(ui.preview + int(dir.x), Profile.PAINT.size())))
	elif state == "running":
		if dir.x:
			run.move(int(dir.x))
		elif dir.y < 0:
			run.jump()
		elif dir.y > 0:
			run.duck()


func _accept():
	match state:
		"menu":
			_action("play")
		"result":
			if ui.result_time > 0.4:
				_action("retry")
		"paused":
			_action("resume")
		"running":
			run.jump()
		"help":
			_action("back")
		"shop":
			if ui.preview in profile.owned or Profile.PRICES[ui.preview] <= profile.wallet:
				_action("buy")


func _back():
	match state:
		"running", "countdown":
			_action("pause")
		"paused":
			_action("resume")
		"help", "shop":
			_action("back")
		"result":
			_action("home")
		"menu":
			if get_window().mode == Window.MODE_FULLSCREEN:
				_action("size")


func _input(e: InputEvent):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_LEFT, KEY_A:
				_direction(Vector2.LEFT)
			KEY_RIGHT, KEY_D:
				_direction(Vector2.RIGHT)
			KEY_UP, KEY_W:
				_direction(Vector2.UP)
			KEY_DOWN, KEY_S:
				_direction(Vector2.DOWN)
			KEY_ENTER, KEY_SPACE, KEY_KP_ENTER:
				_accept()
			KEY_P, KEY_ESCAPE:
				_back()
			KEY_M:
				_action("mute")
			KEY_F11:
				_action("size")
			KEY_R:
				if state in ["result", "paused"]:
					_action("retry")
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_A:
				_accept()
			JOY_BUTTON_B, JOY_BUTTON_START:
				_back()
			JOY_BUTTON_DPAD_LEFT:
				_direction(Vector2.LEFT)
			JOY_BUTTON_DPAD_RIGHT:
				_direction(Vector2.RIGHT)
			JOY_BUTTON_DPAD_UP:
				_direction(Vector2.UP)
			JOY_BUTTON_DPAD_DOWN:
				_direction(Vector2.DOWN)
	elif e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var val: float = e.axis_value
		if absf(val) > 0.65 and joy_axis[e.axis] == 0:
			joy_axis[e.axis] = signf(val)
			_direction(Vector2(joy_axis.x, 0) if e.axis == 0 else Vector2(0, joy_axis.y))
		elif absf(val) < 0.32:
			joy_axis[e.axis] = 0
	elif (
		e is InputEventMouseButton
		and e.button_index == MOUSE_BUTTON_LEFT
		and e.device != InputEvent.DEVICE_ID_EMULATION
	):
		_pointer(e.position, e.pressed, -2)
	elif e is InputEventScreenTouch:
		_pointer(e.position, e.pressed, e.index)
	elif e is InputEventScreenDrag and e.index == touch:
		_swipe(e.position)
	elif e is InputEventMouseMotion and touch == -2:
		_swipe(e.position)


func _pointer(point: Vector2, down: bool, index: int):
	if down and touch == -1:
		touch = index
		touch_origin = point
		touch_action = ui.pick(point)
		ui.pressed = touch_action
	elif not down and touch == index:
		_swipe(point)
		touch = -1
		ui.pressed = ""
		if touch_action == ui.pick(point):
			_action(touch_action)
		touch_action = ""


func _swipe(point: Vector2):
	var delta := point - touch_origin
	if touch_action == "" and delta.length() > 36:
		touch_action = "dragged"
		_direction(
			(
				Vector2(signf(delta.x), 0)
				if absf(delta.x) > absf(delta.y)
				else Vector2(0, signf(delta.y))
			)
		)
