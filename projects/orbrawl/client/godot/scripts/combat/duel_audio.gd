extends Node
## The bus is local to battle. Pause the impacts with the room, but let the
## picker keep its own voices so opening a card never cuts off a parry.
static var enabled := true
const CUES := { # gain (dB), minimum separation in frames at 60 Hz
	"blade":[-9,5], "slice":[-11,4], "pierce":[-10,4], "strike":[-13,4],
	"anvil":[-9,7], "parry":[-9,5], "burst":[-10,6], "hurt":[-12,6],
	"bow":[-16,6], "swish":[-16,6], "bolt":[-21,5], "rail":[-24,5],
	"guard":[-13,5], "bloom":[-15,6], "chime":[-17,8], "gate":[-15,8],
	"open":[-13,2], "learn":[-12,2], "snap":[-18,2], "chain":[-16,18]
}
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var last_played := {}
var variation := 0

func prepare() -> void:
	if not sounds.is_empty():
		return
	for key in CUES:
		sounds[key] = load("res://assets/combat/foley/" + key + ".wav")
	for i in 10:
		var voice := AudioStreamPlayer.new()
		if i >= 8: voice.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice)
		voices.append(voice)

func silence() -> void:
	last_played.clear()
	for voice in voices:
		voice.stop()
		voice.stream = null

func play(key: String, pitch := 1.0) -> void:
	if not enabled or voices.is_empty(): return
	var ui := key in ["learn","open","snap"]
	var now := Engine.get_process_frames() if ui else Engine.get_physics_frames()
	var cue: Array = CUES[key]
	if now - int(last_played.get(key,-100)) < int(cue[1]): return
	# Reserve transients for the hero, impact and reward. Cheap repetitive
	# shots can't evict the gate, defeat or parry tail from the mixer.
	var start := 0
	var count := 4
	if ui:
		start = 8
		count = 2
	elif key in ["rail","bolt","swish","bow"]:
		start = 4
		count = 2
	elif key in ["parry","burst","gate","chain"]:
		start = 6
		count = 2
	var voice := voices[start]
	for i in range(start,start+count):
		if not voices[i].playing:
			voice = voices[i]
			break
		if voices[i].get_playback_position() > voice.get_playback_position(): voice = voices[i]
	if start == 4 and voice.playing and voice.get_playback_position() < 0.06: return
	last_played[key] = now
	variation = (variation + 1) % 7
	voice.stream = sounds[key]
	voice.volume_db = cue[0]
	voice.pitch_scale = pitch * (1.0 if ui else 1.0 + (variation-3) * 0.023)
	voice.play()
