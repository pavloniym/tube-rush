extends RefCounted

const PATH := "user://progress.cfg"
const PAINT := [Color("ff443b"), Color("13cc9b"), Color("2371ff"), Color("ab48ff"), Color("ffab0b")]
const PRICES := [0, 80, 150, 240, 400]
const NAMES := ["Коралл", "Мята", "Океан", "Аметист", "Манго"]

var wallet := 0
var color := 0
var owned := [0]
var records := [0, 0, 0, 0]
var wins := [false, false]
var muted := false
var level := 0
var infinite := false


func _init():
	var file := ConfigFile.new()
	if file.load(PATH) != OK:
		return
	wallet = maxi(0, file.get_value("game", "wallet", 0))
	muted = file.get_value("game", "muted", false)
	level = clampi(file.get_value("game", "level", 0), 0, 1)
	infinite = file.get_value("game", "infinite", false)
	for i in PAINT.size():
		if i > 0 and file.get_value("tubes", str(i), false):
			owned.append(i)
	var selected: int = file.get_value("game", "color", 0)
	if selected in owned:
		color = selected
	for i in records.size():
		records[i] = file.get_value("best", str(i), 0)
	for i in wins.size():
		wins[i] = file.get_value("finish", str(i), false)


func record_id() -> int:
	return level + (2 if infinite else 0)


func select(index: int):
	if index not in owned:
		if wallet < PRICES[index]:
			return
		wallet -= PRICES[index]
		owned.append(index)
	color = index
	save()


func save():
	var file := ConfigFile.new()
	for key in ["wallet", "muted", "level", "infinite", "color"]:
		file.set_value("game", key, get(key))
	for i in owned:
		file.set_value("tubes", str(i), true)
	for i in records.size():
		file.set_value("best", str(i), records[i])
	for i in wins.size():
		file.set_value("finish", str(i), wins[i])
	var error := file.save(PATH)
	if error != OK:
		push_warning("Progress: " + error_string(error))
