extends RefCounted
## Small synthesised interface sounds (hover tick, click, confirm chime, quiz right / wrong / well done) so they need no audio files.

# quiz tunes: [start seconds, frequency Hz, ring-out speed]
const TUNES := {
	"right": [[0.0, 523.3, 9.0], [0.09, 659.3, 9.0], [0.18, 784.0, 9.0], [0.27, 1046.5, 4.0], [0.36, 1568.0, 6.0]],
	"wrong": [[0.0, 220.0, 16.0], [0.14, 174.6, 16.0], [0.34, 87.3, 7.0]],      # "pa-du-dump"
	"cheer": [[0.0, 523.3, 7.0], [0.14, 523.3, 9.0], [0.24, 523.3, 9.0], [0.36, 659.3, 6.0], [0.55, 784.0, 6.0], [0.75, 1046.5, 2.5], [0.75, 659.3, 2.5], [0.75, 784.0, 2.5]],
}

static var _cache := {}

static func stream(kind: String) -> AudioStreamWAV:
	if _cache.has(kind):
		return _cache[kind]
	var rate := 22050
	var secs := 0.09 if kind == "hover" else (0.16 if kind == "click" else 1.2)
	if TUNES.has(kind):
		secs = 1.8 if kind == "cheer" else (0.8 if kind == "right" else 0.9)
	var n := int(rate * secs)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var v := 0.0
		match kind:
			"hover":
				v = sin(TAU * 1500.0 * t) * exp(-t * 55.0) * 0.18
			"click":
				v = (sin(TAU * (520.0 + 900.0 * t) * t) * 0.35 + sin(TAU * 1040.0 * t) * 0.15) * exp(-t * 26.0)
			"right", "wrong", "cheer":
				for note in TUNES[kind]:
					var u := t - float(note[0])
					if u >= 0.0:
						var f := float(note[1])
						var env := minf(u * 90.0, 1.0) * exp(-u * float(note[2]))
						v += (sin(TAU * f * u) + 0.35 * sin(TAU * f * 2.0 * u) + 0.12 * sin(TAU * f * 3.0 * u)) * env * 0.24
						if kind == "wrong":          # the skin of the drum: a short rough slap on each beat
							v += sin(u * 9137.0) * sin(u * 5711.0) * exp(-u * 45.0) * 0.35
			_:
				v = (sin(TAU * 660.0 * t) * 0.4 + sin(TAU * 990.0 * t) * 0.3 + sin(TAU * 1320.0 * t) * 0.18) * exp(-t * 3.2)
		data.encode_s16(i * 2, int(clamp(v, -1.0, 1.0) * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	_cache[kind] = w
	return w

static func play(parent: Node, kind: String, db := -8.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream(kind)
	p.volume_db = db
	parent.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
