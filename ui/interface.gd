extends "res://ui/paint.gd"

const Run := preload("res://game/run.gd")
const Course := preload("res://game/course.gd")
const Profile := preload("res://game/profile.gd")
const CENTER := Vector2(640, 360)

var state := "menu"
var profile: Profile
var run: Run
var time := 0.0
var count := 0.0
var message := ""
var message_time := 0.0
var coin_time := 0.0
var new_record := false
var preview := 0
var result_time := 0.0
var particles: Array[Dictionary] = []


func tick(dt: float):
	time += dt
	message_time = maxf(0, message_time - dt)
	coin_time = maxf(0, coin_time - dt)
	for i in range(particles.size() - 1, -1, -1):
		var part := particles[i]
		part.life -= dt
		part.v.y += 690 * dt
		part.p += part.v * dt
		if part.life < 0:
			particles.remove_at(i)
	queue_redraw()


func burst(p: Vector2, tint: Color, amount := 10):
	for i in amount:
		particles.append(
			{
				"p": p,
				"v": Vector2(randf_range(-220, 220), randf_range(-310, 20)),
				"life": randf_range(0.25, 0.56),
				"tint": tint
			}
		)


func notice(text: String):
	message = text
	message_time = 1.0


func _draw():
	zones.clear()
	if not profile:
		return
	if state in ["menu", "shop", "help"]:
		_weather()
		if state == "menu":
			_menu()
		if state == "shop":
			_shop()
		if state == "help":
			_help()
	else:
		if state in ["running", "countdown"]:
			_hud()
		if state == "paused":
			_pause()
		if state == "result":
			_result()
	for part in particles:
		star(part.p, 10.0 * minf(1, part.life * 5), part.tint, 4, 0.38, part.life * 4.0)


func _weather():
	if profile.level == 1:
		return
	for i in 76:
		var y := fposmod(i * 254.3 + time * (37 + i % 37), 765) - 20
		var x := fposmod(i * 481.1 + sin(y * 0.01 + i) * 43 + time * 19, 1330) - 25
		draw_circle(Vector2(x, y), 1.35 + i % 4 * 0.69, Color("ffffffb5"), true, -1, true)


func _logo():
	var transform := Transform2D(
		-0.085, Vector2(1, 1), 0.17, Vector2(336, 225 + sin(time * 2.9) * 3)
	)
	draw_set_transform_matrix(transform)
	for y in [-32, -5, 22]:
		var start := -235.0 if y == -5 else -215.0
		draw_colored_polygon(
			PackedVector2Array([Vector2(start, y), Vector2(-112, y - 13), Vector2(-122, y + 10)]),
			INK
		)
		draw_line(Vector2(start + 29, y), Vector2(-150, y - 2), ICE, 5, true)
	for i in 2:
		var word := "TUBE" if i == 0 else "RUSH"
		var pos := Vector2(0, -54) if i == 0 else Vector2(13, 44)
		label_at(word, pos + Vector2(1, 12), 120, INK, 26, INK)
		label_at(word, pos - Vector2(0, 5), 120, INK, 26, INK)
		label_at(
			word, pos + Vector2(0, 5), 120, Color("1960ce") if i == 0 else Color("ee6518"), 19, INK
		)
		label_at(word, pos, 120, Color("b5eaff") if i == 0 else Color("ff9222"), 6, INK)
		label_at(word, pos - Vector2(0, 5), 120, WHITE if i == 0 else GOLD, 0)
	draw_set_transform(Vector2.ZERO)
	for pos in [Vector2(511, 123), Vector2(553, 266), Vector2(153, 154)]:
		star(pos, 19, INK, 4, 0.35, 0.12)
		star(pos, 13, GOLD if pos.x > 500 else WHITE, 4, 0.35, 0.12)


func _wallet():
	box(Rect2(36, 29, 127, 45), NAVY, 23)
	coin(Vector2(50, 51), 22)
	label_at(str(profile.wallet), Vector2(111, 51), 24)


func _menu():
	_wallet()
	button("shop", Rect2(182, 25, 178, 48), "ТЮБИНГИ", "tube", false, 18, 24)
	round_button("help", Vector2(1068, 49), "help")
	round_button("mute", Vector2(1146, 49), "silent" if profile.muted else "sound")
	round_button("size", Vector2(1224, 49), "size")
	_logo()
	box(Rect2(112, 365, 466, 84), INK, 33)
	box(Rect2(117, 369, 456, 73), Color("164781"), 31, Color("427fd0"), 2)
	round_button("prev", Vector2(127, 404), "prev")
	round_button("next", Vector2(563, 404), "next")
	_icon("sun" if profile.level else "snow", Vector2(193, 406), GOLD if profile.level else ICE)
	label_at(Course.NAMES[profile.level], Vector2(366, 405), 30, WHITE, 0, INK, body)
	var mode := Rect2(147, 466, 396, 47)
	box(mode, INK, 24)
	for i in 2:
		var r := Rect2(151 + 194 * i, 470, 194, 39)
		var id := "endless" if i else "race"
		zones[id] = r
		var selected := profile.infinite == bool(i)
		if selected:
			box(r, Color("d9f9ff"), 20)
		elif hovered == id:
			box(r, Color("245e97"), 20)
		var caption := "Без конца" if i else "Заезд  ·  %d м" % Course.LENGTHS[profile.level]
		label_at(caption, r.get_center(), 19, INK if selected else WHITE, 0, INK, body)
	button("play", Rect2(151, 539, 388, 84), "ИГРАТЬ", "play", true, 40, 37)
	var record: int = profile.records[profile.record_id()]
	if record > 0:
		label_at("Рекорд  •  %d" % record, Vector2(345, 666), 22, WHITE, 6, INK, body)
		if profile.wins[profile.level] and not profile.infinite:
			star(Vector2(232, 666), 14, GOLD)
	else:
		label_at("Пробел — старт", Vector2(345, 665), 20, WHITE, 5, INK, body)


func _shop():
	_wallet()
	box(Rect2(69, 113, 545, 503), INK, 39)
	box(Rect2(75, 119, 533, 491), Color("17519a"), 36, Color("67cbff"), 3)
	label_at("ТЮБИНГИ", Vector2(341, 180), 41, WHITE, 5)
	round_button("back", Vector2(588, 140), "close")
	for i in Profile.PAINT.size():
		var p := Vector2(151 + i * 95, 282)
		var id := "paint" + str(i)
		zones[id] = Rect2(p - Vector2(44, 44), Vector2(88, 88))
		draw_circle(
			p, 43, GOLD if i == preview else (ICE if hovered == id else INK), true, -1, true
		)
		draw_circle(p, 38, INK, true, -1, true)
		draw_arc(p, 24, 0, TAU, 48, Profile.PAINT[i], 20, true)
		for j in 4:
			draw_arc(p, 24, PI * j / 2 - 0.27, PI * j / 2 + 0.27, 12, WHITE, 20, true)
		if i not in profile.owned:
			coin(p + Vector2(-20, 67), 11)
			label_at(str(Profile.PRICES[i]), p + Vector2(13, 67), 18, WHITE, 0, INK, body)
	label_at(Profile.NAMES[preview], Vector2(341, 422), 36, WHITE, 0, INK, body)
	var title := "ВЫБРАТЬ"
	if preview == profile.color:
		title = "ВЫБРАНО"
	elif preview not in profile.owned:
		if profile.wallet < Profile.PRICES[preview]:
			label_at(
				"Нужно ещё %d монет" % (Profile.PRICES[preview] - profile.wallet),
				Vector2(341, 522),
				26,
				ICE,
				0,
				INK,
				body
			)
			return
		title = "КУПИТЬ ЗА %d" % Profile.PRICES[preview]
	button("buy", Rect2(172, 485, 338, 70), title, "", true, 29, 31)


func _shade():
	draw_rect(Rect2(0, 0, 1280, 720), Color("082148a8"))


func _help():
	_shade()
	box(Rect2(227, 63, 826, 594), INK, 40, Color("5bb9ff"), 4)
	label_at("КАК ИГРАТЬ", Vector2(640, 126), 43, GOLD)
	round_button("back", Vector2(1020, 93), "close")
	var keys := ["A / D", "W / Пробел", "S", "Esc / P"]
	var actions := [
		"Сменить полосу", "Прыгнуть через пень или бревно", "Пригнуться под перекладиной", "Пауза"
	]
	for i in 4:
		box(Rect2(286, 179 + 57 * i, 181, 45), Color("2868ac"), 14)
		label_at(keys[i], Vector2(376, 201 + i * 57), 23, WHITE, 0, INK, body)
		label_at(actions[i], Vector2(736, 201 + i * 57), 24, WHITE, 0, INK, body)
	label_at(
		"Работают также стрелки и свайпы в четырёх направлениях.",
		Vector2(640, 442),
		22,
		ICE,
		0,
		INK,
		body
	)
	draw_line(Vector2(288, 478), Vector2(992, 478), Color("356197"), 2)
	label_at(
		"Объезжай снеговиков и камни. На трамплине прыжок автоматический.",
		Vector2(640, 513),
		20,
		WHITE,
		0,
		INK,
		body
	)
	label_at(
		"Сердце вернёт жизнь. Щит защитит от одного удара.",
		Vector2(640, 555),
		22,
		WHITE,
		0,
		INK,
		body
	)
	label_at(
		"Магнит притянет монеты, молния даст скорость и защиту.",
		Vector2(640, 596),
		22,
		WHITE,
		0,
		INK,
		body
	)


func _hud():
	box(Rect2(26, 22, 179, 56), NAVY, 28)
	for i in 3:
		heart(Vector2(65 + i * 50, 51), 18, run.lives > i)
	box(Rect2(224, 22, 138, 56), NAVY, 28)
	coin(Vector2(253, 50), 19 + coin_time * 30)
	label_at(str(run.coins), Vector2(310, 50), 26)
	var length := run.course.length
	if not is_inf(length):
		box(Rect2(446, 27, 388, 20), INK, 10)
		var fill := clampf(run.d / length, 0, 1)
		box(Rect2(450, 31, maxf(12, 380 * fill), 12), GOLD, 6)
		for j in 4:
			for k in 3:
				draw_rect(Rect2(814 + j * 7, 20 + k * 7, 7, 7), WHITE if (j + k) % 2 else INK)
		draw_line(Vector2(814, 19), Vector2(814, 51), INK, 3)
	var distance := "%d м" % int(run.d)
	if not is_inf(length):
		distance += "  /  %d м" % int(length)
	label_at(distance, Vector2(640, 66 if not is_inf(length) else 47), 22, WHITE, 6)
	label_at("%06d" % run.score(), Vector2(1072, 49), 37, WHITE, 8)
	round_button("pause", Vector2(1223, 50), "pause")
	var y := 115
	for s in [
		"Щит" if run.shield else "",
		"Магнит  %d" % ceili(run.magnet) if run.magnet > 0 else "",
		"Турбо  %d" % ceili(run.boost) if run.boost > 0 else ""
	]:
		if s != "":
			box(Rect2(30, y - 19, 148, 38), INK, 19)
			label_at(s, Vector2(104, y), 21, GOLD, 0, INK, body)
			y += 48
	if state == "countdown":
		label_at(str(ceili(count)), Vector2(640, 139), 96, GOLD, 22)
		label_at(
			"Смена полосы  A / D     •     Прыжок  W     •     Пригнуться  S",
			Vector2(640, 682),
			22,
			WHITE,
			7,
			INK,
			body
		)
		return
	if run.hit > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.065, 0.12, run.hit * 0.23))
	if run.boost > 0:
		for i in 36:
			var v := Vector2.UP.rotated(i * 2.4)
			var p := CENTER + v * Vector2(640, 360) * (0.77 + fposmod(time * 2.4 + i * 0.6, 0.5))
			draw_line(p, p + v * 105, Color("fff9bc90"), 2.8, true)
	if message_time > 0:
		label_at(message, Vector2(640, 160 - 28 * (1 - message_time)), 35, GOLD, 8)
	var hint := ""
	if run.d < 39:
		hint = "A  /  D     СМЕНА ПОЛОСЫ"
	elif run.d > 49 and run.d < 70:
		hint = "W     ПРЫЖОК"
	elif run.d > 78 and run.d < 100:
		hint = "S     ПРИГНУТЬСЯ"
	elif run.d > 108 and run.d < 130:
		hint = "НА ТРАМПЛИН!"
	if hint:
		label_at(hint, Vector2(640, 671), 23, WHITE, 7)


func _pause():
	_shade()
	box(Rect2(405, 128, 470, 468), INK, 36, Color("5bb9ff"), 4)
	label_at("ПАУЗА", Vector2(640, 203), 53)
	round_button("mute", Vector2(824, 175), "silent" if profile.muted else "sound")
	button("resume", Rect2(461, 267, 358, 74), "ПРОДОЛЖИТЬ", "", true, 30, 30)
	button("retry", Rect2(461, 370, 358, 70), "ЗАНОВО")
	button("home", Rect2(461, 466, 358, 70), "В МЕНЮ")


func _result():
	_shade()
	box(Rect2(367, 87, 546, 546), INK, 40, Color("5bb9ff"), 4)
	if run.finished:
		for i in 70:
			var p := Vector2(
				fposmod(i * 727.4 + sin(time + i) * 34, 1280),
				fposmod(i * 391.2 + time * (130 + i), 810) - 55
			)
			if absf(p.x - 640) > 288:
				star(p, 9, [GOLD, WHITE, RED, ICE][i % 4], 4, 0.5, time + i)
	var title := "ФИНИШ!" if run.finished else "ЗАЕЗД ОКОНЧЕН"
	label_at(title, Vector2(640, 161), 49 if run.finished else 43, GOLD)
	label_at(Course.NAMES[profile.level], Vector2(640, 217), 25, ICE, 0, INK, body)
	label_at("%d" % run.score(), Vector2(640, 284), 65)
	label_at(
		"Новый рекорд!" if new_record else "Рекорд   %d" % profile.records[profile.record_id()],
		Vector2(640, 342),
		25,
		GOLD,
		0,
		INK,
		body
	)
	coin(Vector2(500, 397), 19)
	label_at("+%d" % run.coins, Vector2(567, 398), 27)
	label_at("%d м" % run.d, Vector2(724, 398), 27)
	button("retry", Rect2(453, 449, 374, 67), "ЕЩЁ РАЗ", "play", true, 30, 28)
	button("home", Rect2(449, 542, 175, 53), "В МЕНЮ", "", false, 20)
	button("switch", Rect2(644, 542, 191, 53), "ДРУГАЯ ТРАССА", "", false, 17)
