extends RefCounted
## Small synthesised interface sounds (hover tick, click, confirm chime) so the menu needs no audio files.

static var _cache := {}

static func stream(kind: String) -> AudioStreamWAV:
	if _cache.has(kind):
		return _cache[kind]
	var rate := 22050
	var secs := 0.09 if kind == "hover" else (0.16 if kind == "click" else 1.2)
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
