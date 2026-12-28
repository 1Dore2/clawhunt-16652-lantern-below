class_name AudioSynth
extends Node

## Procedural sound effects: every clip is synthesised at boot into an
## AudioStreamWAV (16-bit mono, 22050 Hz). No audio files are shipped.

const MIX_RATE := 22050

const SFX_DEFS := {
	"step": {"freq": 220.0, "dur": 0.05, "wave": "square", "vol": 0.10},
	"hit": {"freq": 330.0, "dur": 0.09, "wave": "square", "vol": 0.18},
	"hurt": {"freq": 110.0, "dur": 0.16, "wave": "saw", "vol": 0.22},
	"pickup": {"freq": 880.0, "dur": 0.08, "wave": "sine", "vol": 0.20},
	"level_up": {"freq": 660.0, "dur": 0.30, "wave": "sine", "vol": 0.24, "slide": 880.0},
	"skill": {"freq": 520.0, "dur": 0.18, "wave": "sine", "vol": 0.20, "slide": 260.0},
	"talk": {"freq": 440.0, "dur": 0.06, "wave": "sine", "vol": 0.12},
	"select": {"freq": 600.0, "dur": 0.05, "wave": "sine", "vol": 0.15},
	"error": {"freq": 140.0, "dur": 0.12, "wave": "square", "vol": 0.16},
	"stairs": {"freq": 392.0, "dur": 0.22, "wave": "sine", "vol": 0.20, "slide": 523.0},
	"victory": {"freq": 523.0, "dur": 0.50, "wave": "sine", "vol": 0.24, "slide": 784.0},
	"defeat": {"freq": 196.0, "dur": 0.45, "wave": "saw", "vol": 0.22, "slide": 98.0},
	"boss": {"freq": 98.0, "dur": 0.35, "wave": "saw", "vol": 0.26, "slide": 65.0},
}

var _cache: Dictionary = {}
var _player: AudioStreamPlayer
var sfx_enabled: bool = true
var volume_percent: int = 70

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "SfxPlayer"
	add_child(_player)
	apply_volume()
	for sfx_id in SFX_DEFS:
		_cache[sfx_id] = build_stream(SFX_DEFS[sfx_id])

func apply_volume() -> void:
	if _player != null:
		var linear := clampf(float(volume_percent) / 100.0, 0.0, 1.0)
		_player.volume_db = linear_to_db(maxf(linear, 0.0001))

func set_volume(percent: int) -> void:
	volume_percent = clampi(percent, 0, 100)
	apply_volume()

func play(sfx_id: String) -> void:
	if not sfx_enabled:
		return
	if not _cache.has(sfx_id):
		return
	if _player == null:
		return
	_player.stream = _cache[sfx_id]
	_player.play()

static func build_stream(def: Dictionary) -> AudioStreamWAV:
	var freq: float = float(def.get("freq", 440.0))
	var dur: float = float(def.get("dur", 0.1))
	var vol: float = float(def.get("vol", 0.2))
	var wave: String = String(def.get("wave", "sine"))
	var slide: float = float(def.get("slide", 0.0))
	var count: int = maxi(1, int(dur * MIX_RATE))
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t: float = float(i) / float(MIX_RATE)
		var progress: float = float(i) / float(count)
		var f: float = freq
		if slide > 0.0:
			f = freq + (slide - freq) * progress
		var phase: float = t * f
		var sample := 0.0
		match wave:
			"square":
				sample = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"saw":
				sample = fmod(phase, 1.0) * 2.0 - 1.0
			_:
				sample = sin(phase * TAU)
		# simple attack/decay envelope
		var envelope: float = minf(1.0, progress * 20.0) * (1.0 - progress)
		var value: int = int(clampf(sample * envelope * vol, -1.0, 1.0) * 32767.0)
		if value < 0:
			value += 65536
		data[i * 2] = value & 0xFF
		data[i * 2 + 1] = (value >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream

static func sfx_ids() -> Array:
	return SFX_DEFS.keys()
