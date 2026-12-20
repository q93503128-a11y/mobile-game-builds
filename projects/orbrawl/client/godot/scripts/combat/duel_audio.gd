extends Node
## Short, original cues synthesized once on first battle. Isolated from
## gameplay RNG and from the system's audio settings.
static var enabled := true
const RATE := 22050
const PITCH := {"rail": 810.0, "strike": 452.0, "parry": 1320.0, "burst": 147.0, "bolt": 890.0, "gate": 660.0}
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var next := 0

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
	for voice in voices:
		voice.stop()
		voice.stream = null

func play(key: String, pitch := 1.0) -> void:
	if not enabled or voices.is_empty():
		return
	var voice := voices[next]
	next = (next + 1) % voices.size()
	voice.stream = sounds[key]
	voice.volume_db = -18 if key == "rail" else -12
	voice.pitch_scale = pitch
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
	for i in samples:
		var t := float(i) / RATE
		var phase := TAU * t * hz
		var env := exp(-5 * t / duration) * minf(t * 900, 1.0) * minf((duration - t) * 300, 1.0)
		var value := 0.6 * sin(phase) + 0.28 * sin(phase * 2.01)
		match key:
			"gate":
				value = (sin(phase) + sin(phase * 1.25) + sin(phase * 1.5)) / 3
			"strike", "burst":
				var metal := sin(phase * 2.73) + sin(phase * 4.11)
				value = 0.21 * metal + 0.45 * sin(phase * 0.42 + 10 * (1 - exp(-90 * t)))
				value += noise.randf_range(-0.32, 0.32) * exp(-50 * t)
			"bolt":
				value = 0.48 * sin(phase * (1 - t * 3.5)) + 0.17 * noise.randf_range(-1, 1)
		bytes.encode_s16(i * 2, roundi(clampf(value * env, -1.0, 1.0) * 31000))
	sound.data = bytes
	return sound
