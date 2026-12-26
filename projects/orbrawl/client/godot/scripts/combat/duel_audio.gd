extends Node
## Short, original cues synthesized once on first battle. Isolated from
## gameplay RNG and from the system's audio settings.
static var enabled := true
const RATE := 22050
const PITCH := {"bow":310.0,"guard":630.0,"bloom":387.0,"swish":219.0,"rail": 810.0, "anvil": 178.0, "slice": 555.0, "chime": 815.0, "strike": 452.0, "parry": 1320.0, "burst": 147.0, "bolt": 890.0, "gate": 660.0}
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var next := 0
var last_played := {}
const VOLUME := {"bolt":-24,"rail":-21,"swish":-15,"bow":-16,"guard":-15,"bloom":-17,"strike":-12,"burst":-10,"chime":-16,"slice":-17}
const INTERVAL := {"bolt":5,"rail":3,"strike":4,"guard":4,"anvil":5,"chime":6,"slice":3,"bloom":6}

func prepare() -> void:
	if not sounds.is_empty():
		return
	for key in PITCH:
		sounds[key] = _render(key, PITCH[key])
	for i in 6:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func silence() -> void:
	last_played.clear()
	for voice in voices:
		voice.stop()
		voice.stream = null

func play(key: String, pitch := 1.0) -> void:
	if not enabled or voices.is_empty():
		return
	# Keep the first transient of a cluster. Use physics ticks so offline
	# renders and real-time output hear the same cooldown.
	var now := Engine.get_physics_frames()
	if now - int(last_played.get(key,-100)) < int(INTERVAL.get(key,1)):
		return
	last_played[key] = now
	var voice := voices[next]
	next = (next + 1) % voices.size()
	voice.stream = sounds[key]
	voice.volume_db = VOLUME.get(key,-12)
	voice.pitch_scale = pitch * (1.0 + (next%3 - 1)*0.035 if INTERVAL.has(key) else 1.0)
	voice.play()

func _render(key: String, hz: float) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.mix_rate = RATE
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var duration := 0.47 if key == "gate" else (0.12 if key == "rail" or key == "bolt" else 0.26)
	var noise := RandomNumberGenerator.new()
	noise.seed = 417
	var samples := roundi(duration * RATE)
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	var low := 0.0
	for i in samples:
		var t := float(i) / RATE
		var phase := TAU * t * hz
		var env := exp(-5 * t / duration) * minf(t * 900, 1.0) * minf((duration - t) * 300, 1.0)
		var value := 0.6 * sin(phase) + 0.28 * sin(phase * 2.01)
		var white := noise.randf_range(-1,1)
		low = lerpf(low,white,0.18)
		match key:
			"gate":
				value = (sin(phase) + sin(phase * 1.25) + sin(phase * 1.5)) / 3
			"chime":
				value = 0.38 * sin(phase) + 0.24 * sin(phase * 2.08) + 0.08 * sin(phase * 4.9)
			"anvil":
				value = 0.62 * sin(phase * 0.61 - 4 * exp(-62 * t)) + 0.16 * sin(phase * 5.03)
				value += noise.randf_range(-0.34, 0.34) * exp(-30 * t)
			"slice":
				value = sin(phase * 1.4) * 0.21 + noise.randf_range(-0.42, 0.42) * exp(-16 * t)
			"strike","burst":
				var body := 104 if key == "strike" else 69
				value = 0.70 * sin(TAU * t * body - 7.5 * exp(-115*t))
				value += (0.13 * sin(phase * 3.27) + 0.15 * sin(phase * 4.93)) * exp(-17*t)
				value += (1.40 * low + 0.27 * white) * exp(-39*t)
			"rail":
				value = (0.38*sin(phase*0.55)+0.18*sin(phase*1.62)+low)*exp(-60*t)
			"guard":
				value = 0.36*sin(phase) + 0.23*sin(phase*2.71) + 0.17*sin(phase*4.52)
				value += white * 0.63 * exp(-90*t)
			"bow":
				value = 0.48*sin(phase - 2.3*exp(-55*t)) + 0.17*sin(phase*3.1)
				value += (white*0.28 + low) * exp(-45*t)
			"bloom":
				value = 0.44*sin(phase*(1.0+t*1.28)) + 0.36*low
				if t>0.024: value += 0.30*sin(phase*1.57)
			"swish":
				value = low * minf(2, t*132) + 0.20*white
				value += 0.29*sin(phase * (1.6-2.8*t))
			"bolt":
				value = 0.88*low + 0.13*white + 0.15*sin(phase*0.69)*exp(-65*t)
		bytes.encode_s16(i * 2, roundi(clampf(value * env, -1.0, 1.0) * 31000))
	sound.data = bytes
	return sound
