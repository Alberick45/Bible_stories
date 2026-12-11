extends RefCounted
## Tiny procedural audio so the port needs no sound files: discovery chime and a soft wind bed.

static func _wav(data: PackedByteArray, rate: int, loop: bool) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = data.size() / 2
	return w

static func chime_stream() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 1.8)
	var d := PackedByteArray()
	d.resize(n * 2)
	var notes := [523.25, 659.25, 783.99, 1046.5]
	for i in n:
		var t := float(i) / rate
		var s := 0.0
		for k in notes.size():
			var start: float = k * 0.07
			if t >= start:
				var tt: float = t - start
				s += sin(TAU * notes[k] * tt) * exp(-tt * 2.6) * 0.22
		d.encode_s16(i * 2, int(clamp(s, -1.0, 1.0) * 32000))
	return _wav(d, rate, false)

static func wind_stream() -> AudioStreamWAV:
	var rate := 16000
	var n := rate * 6
	var d := PackedByteArray()
	d.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var t := float(i) / rate
		lp += (rng.randf_range(-1, 1) - lp) * 0.04
		lp2 += (lp - lp2) * 0.12
		var swell := 0.55 + 0.45 * sin(TAU * t / 6.0 * 1.0) * sin(TAU * t / 3.0 + 1.0)
		d.encode_s16(i * 2, int(clamp(lp2 * 5.0 * swell, -1.0, 1.0) * 14000))
	return _wav(d, rate, true)

static func rain_stream() -> AudioStreamWAV:
	var rate := 16000
	var n := rate * 4
	var d := PackedByteArray()
	d.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var prev := 0.0
	for i in n:
		var x := rng.randf_range(-1.0, 1.0)
		var hp := x - prev * 0.55  # tilt toward high frequencies: hiss of rain
		prev = x
		var tick := 1.0 + (0.6 if rng.randf() < 0.002 else 0.0)  # occasional drops
		d.encode_s16(i * 2, int(clamp(hp * 0.55 * tick, -1.0, 1.0) * 12000))
	return _wav(d, rate, true)

static func thunder_stream() -> AudioStreamWAV:
	var rate := 16000
	var n := rate * 5
	var d := PackedByteArray()
	d.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var t := float(i) / rate
		lp += (rng.randf_range(-1, 1) - lp) * 0.02
		lp2 += (lp - lp2) * 0.05
		var env := exp(-t * 0.9) * (0.5 + 0.5 * sin(t * 9.0 + 2.0 * sin(t * 3.0)))
		var crack := exp(-t * 14.0) * rng.randf_range(-1.0, 1.0) * 0.5
		d.encode_s16(i * 2, int(clamp((lp2 * 14.0 * env + crack), -1.0, 1.0) * 30000))
	return _wav(d, rate, false)

static func splash_stream() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 0.7)
	var d := PackedByteArray()
	d.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var lp := 0.0
	for i in n:
		var t := float(i) / rate
		lp += (rng.randf_range(-1, 1) - lp) * 0.35
		var env := exp(-t * 7.0) * (1.0 - exp(-t * 90.0))
		d.encode_s16(i * 2, int(clamp(lp * 1.6 * env, -1.0, 1.0) * 26000))
	return _wav(d, rate, false)

static func play_splash(host: Node, volume_db := -6.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = splash_stream()
	p.volume_db = volume_db
	host.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

static func play_thunder(host: Node) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = thunder_stream()
	p.volume_db = -3.0
	host.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

static func play_chime(host: Node, volume_db := -6.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = chime_stream()
	p.volume_db = volume_db
	host.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

static func add_wind(host: Node, volume_db := -17.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = wind_stream()
	p.volume_db = volume_db
	host.add_child(p)
	p.play()
	return p
