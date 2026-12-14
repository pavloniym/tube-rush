extends Node
var music := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var sounds := {}
var voice := 0
var chain := 0
var last_coin := 0


func _ready():
	add_child(music)
	for i in 12:
		var player := AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	for kind in [
		"click",
		"coin",
		"finish",
		"go",
		"heart",
		"hit",
		"jump",
		"land",
		"lose",
		"power",
		"ramp",
		"slide",
		"swipe",
		"tick"
	]:
		sounds[kind] = load("res://audio/" + kind + ".wav")


func theme(level: int):
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStreamOggVorbis = (
		preload("res://audio/summer.ogg") if level else preload("res://audio/winter.ogg")
	)
	stream.loop = true
	music.stream = stream
	music.volume_db = -12
	music.play()


func mute(muted: bool):
	AudioServer.set_bus_mute(0, muted)


func play(kind: String):
	if DisplayServer.get_name() == "headless":
		return
	if kind in ["shield", "magnet", "boost", "break"]:
		kind = "power"
	if not sounds.has(kind):
		return
	var player := voices[voice]
	voice = (voice + 1) % voices.size()
	player.stream = sounds[kind]
	player.volume_db = -10 if kind in ["coin", "swipe", "slide"] else -6
	player.pitch_scale = 1.0
	if kind == "coin":
		var now := Time.get_ticks_msec()
		chain = (chain + 1) % 6 if now - last_coin < 460 else 0
		last_coin = now
		player.pitch_scale = pow(2.0, chain / 12.0)
	player.play()


func stop_all():
	music.stop()
	for player in voices:
		player.stop()
