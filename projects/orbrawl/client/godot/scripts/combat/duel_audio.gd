extends Node
## The bus is local to battle. Pause the impacts with the room, but let the
## picker keep its own voices so opening a card never cuts off a parry.
static var enabled := true
const CUES := { # gain (dB), minimum separation in frames at 60 Hz
	"jelly":[-9,3], "whip":[-12,6], "crag":[-10,6],
	"wisp":[-14,6], "fuse":[-13,6], "mooncap":[-14,6],
	"blade":[-9,5], "slice":[-11,4], "pierce":[-10,4], "strike":[-13,4],
	"maul":[-8,8], "anvil":[-16,8], "parry":[-9,5], "burst":[-10,6], "hurt":[-12,6],
	"bow":[-16,6], "swish":[-16,6], "bolt":[-21,5], "rail":[-24,5],
	"guard":[-13,5], "bloom":[-15,6], "chime":[-17,8], "gate":[-15,8],
	"open":[-13,2], "learn":[-12,2], "snap":[-18,2], "chain":[-18,24],
	"peal":[-10,18], "surge":[-10,18], "shower":[-11,18], "scatter":[-17,7]
}
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var last_played := {}
var variation := 0
var bed_until := -1
var launch_until := -1
var accent_until := -1
const CHARACTER := ["jelly","whip","crag","wisp","fuse","mooncap"]
const ACCENTS := ["surge","peal","shower"]
const LAUNCH := ["rail","bolt","swish","bow"]

func prepare() -> void:
	if not sounds.is_empty():
		return
	for key in CUES:
		sounds[key] = load("res://assets/combat/foley/" + key + ".wav")
	for i in 14:
		var voice := AudioStreamPlayer.new()
		if i in [8,9]: voice.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice)
		voices.append(voice)

func silence() -> void:
	last_played.clear()
	bed_until = -1
	launch_until = -1
	accent_until = -1
	for voice in voices:
		voice.stop()
		voice.stream = null

func play(key: String, pitch := 1.0) -> void:
	if not enabled or voices.is_empty(): return
	var ui := key in ["learn","open","snap"]
	var now := Engine.get_process_frames() if ui else Engine.get_physics_frames()
	var cue: Array = CUES[key]
	if now - int(last_played.get(key,-100)) < int(cue[1]): return
	# Collapse simultaneous pellet hits and share a launch budget across all
	# auxiliaries. The simulation still resolves every projectile.
	var quiet := key == "scatter" or key in LAUNCH
	if quiet and (now < bed_until or (key in LAUNCH and now < launch_until)): return
	if key in ["chain","chime","bloom"] and now < accent_until: return
	var signature := key in CHARACTER
	if key in ACCENTS or signature:
		# Keep a brief opening for each rebound. Never duck a warning,
		# the enemy's actual hit, a major payoff or a menu response.
		accent_until = maxi(accent_until, now + (7 if signature else 22))
		bed_until = maxi(bed_until, now + (5 if signature else 10))
		for i in range(2,6):
			if voices[i].playing: voices[i].volume_db = minf(-23.0 if signature else -26.0,voices[i].volume_db)
	elif key in ["maul","burst","hurt","gate","blade","parry","pierce"]:
		bed_until = maxi(bed_until,now + 4)

	var start := 0
	const CHANNELS := 2
	if ui:
		start = 8
	elif signature:
		start = 12
	elif key in ACCENTS:
		start = 10
	elif key == "scatter":
		start = 2
	elif key in LAUNCH:
		start = 4
	elif key in ["parry","burst","gate","chain"]:
		start = 6
	elif key in ["bloom","chime","guard"]:
		start = 2
	var voice := voices[start]
	for i in range(start,start+CHANNELS):
		if not voices[i].playing:
			voice = voices[i]
			break
		if voices[i].get_playback_position() > voice.get_playback_position(): voice = voices[i]
	if quiet and voice.playing and voice.get_playback_position() < 0.08: return
	if key in LAUNCH:
		launch_until = now + (8 if key in ["rail","bolt"] else 5)
		bed_until = now + 2
	if key == "scatter": bed_until = now + 5
	last_played[key] = now
	variation = (variation + 1) % 7
	voice.stream = sounds[key]
	voice.volume_db = float(cue[0]) - (5.0 if quiet and now < accent_until else 0.0)
	voice.pitch_scale = pitch * (1.0 if ui or key=="jelly" else 1.0 + (variation-3) * 0.023)
	voice.play()
