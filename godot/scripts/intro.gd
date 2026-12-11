extends Node3D
## The opening sequence, shown before the menu: a leather Bible lies in the dark among drifting golden dust. At a tap it opens,
## the pages sweep across, a column of light rises and a cross fills with gold; the light then floods the screen into the menu.

const Models := preload("res://scripts/models.gd")
const GOLD := Color(0.96, 0.74, 0.26)
const CREAM := Color(0.84, 0.77, 0.6)
const PHRASES := [[0, "Opening the Scriptures..."], [15, "Preparing the World..."], [30, "Illuminating the Pages..."],
	[45, "Gathering the Voices..."], [60, "Raising the Characters..."], [75, "Bringing History to Life..."], [90, "Preparing Your Journey..."]]

var cam: Camera3D
var look := Vector3(1.0, 0.2, 0.0)
var cover: Node3D
var left_block: MeshInstance3D
var quote: Label3D
var flips: Array = []
var cover_labels: Array = []
var _models := false
var _closed_model: Node3D
var _open_model: Node3D
var _page_y := 0.2905
var _page_x := 1.02
var beam: MeshInstance3D
var glow: OmniLight3D
var prompt: Label
var status: Label
var white: ColorRect
var pieces: Dictionary = {}
var started := false
var finished := false
var _t := 0.0
var _snd := {}
var _fade_tw: Tween

func _ready() -> void:
	_environment()
	_table()
	var before := get_child_count()
	_book()
	_use_models(get_children().slice(before))
	_cross()
	_dust()
	_ui()
	_audio()
	cam = Camera3D.new()
	cam.fov = 46.0
	cam.position = Vector3(1.0, 3.7, 5.6)
	cam.current = true
	add_child(cam)
	cam.look_at(look)
	# the first light of the title: fade up from black
	white.color = Color(0, 0, 0, 1)
	_fade_tw = create_tween()
	_fade_tw.tween_property(white, "color:a", 0.0, 1.8)

func _process(delta: float) -> void:
	_t += delta
	if not started:       # idle: the closed book breathes under the lamp
		cam.position.y = 3.7 + sin(_t * 0.6) * 0.05
		cam.position.x = 1.0 + sin(_t * 0.25) * 0.25
		prompt.modulate.a = 0.45 + 0.4 * (0.5 + 0.5 * sin(_t * 2.2))
	cam.look_at(look)

func _unhandled_input(event: InputEvent) -> void:
	var pressed: bool = (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed)
	if not pressed or finished:
		return
	if not started:
		started = true
		_play()
	else:
		_leave(0.5)

# ---------------------------------------------------------------- scene

func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.012, 0.02)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.4, 0.3)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 0.85
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var spot := SpotLight3D.new()
	spot.position = Vector3(2.6, 6.5, 3.8)
	spot.light_color = Color(1.0, 0.86, 0.62)
	spot.light_energy = 4.2
	spot.spot_range = 16.0
	spot.spot_angle = 26.0
	spot.spot_attenuation = 0.6
	spot.shadow_enabled = true
	add_child(spot)
	spot.look_at_from_position(spot.position, Vector3(1.0, 0.1, 0.0))
	glow = OmniLight3D.new()
	glow.position = Vector3(1.0, 1.2, 0.0)
	glow.light_color = Color(1.0, 0.8, 0.4)
	glow.light_energy = 0.0
	glow.omni_range = 9.0
	add_child(glow)

func _mat(c: Color, rough := 0.7, metal := 0.0, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m

func _box(parent: Node, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi

func _table() -> void:
	var p := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	p.mesh = pm
	p.position = Vector3(0, -0.01, 0)
	p.material_override = _mat(Color(0.09, 0.06, 0.05), 0.85)
	add_child(p)
	# a dark cloth runner under the book
	_box(self, Vector3(5.6, 0.012, 4.2), Vector3(0.9, 0.0, 0.0), _mat(Color(0.18, 0.05, 0.07), 0.95))

func _book() -> void:
	var leather := _mat(Color(0.30, 0.08, 0.06), 0.55)
	var gold := _mat(GOLD, 0.35, 0.9, 0.5)
	var paper := _mat(CREAM, 0.9)
	_box(self, Vector3(2.0, 0.06, 2.8), Vector3(1.0, 0.03, 0.0), leather)               # back cover
	_box(self, Vector3(1.92, 0.22, 2.7), Vector3(1.02, 0.17, 0.0), paper)               # the pages
	_box(self, Vector3(0.1, 0.34, 2.8), Vector3(-0.03, 0.17, 0.0), leather)             # spine
	for z in [-0.8, 0.0, 0.8]:                                                          # gold bands on the spine
		_box(self, Vector3(0.115, 0.36, 0.05), Vector3(-0.03, 0.17, z), gold)
	left_block = _box(self, Vector3(1.92, 0.22, 2.7), Vector3(-1.02, 0.17, 0.0), paper)
	left_block.visible = false
	_box(left_block, Vector3(2.0, 0.06, 2.8), Vector3(0.02, -0.14, 0.0), leather)
	# the front cover hinges on the spine
	cover = Node3D.new()
	cover.position = Vector3(0, 0.31, 0)
	add_child(cover)
	_box(cover, Vector3(2.0, 0.06, 2.8), Vector3(1.0, 0.0, 0.0), leather)
	_box(cover, Vector3(1.9, 0.005, 2.7), Vector3(1.0, -0.032, 0.0), paper)             # the endpaper inside
	for s in [-1.0, 1.0]:                                                               # gold frame
		_box(cover, Vector3(1.76, 0.008, 0.03), Vector3(1.0, 0.034, s * 1.25), gold)
		_box(cover, Vector3(0.03, 0.008, 2.5), Vector3(1.0 + s * 0.88, 0.034, 0.0), gold)
	_box(cover, Vector3(1.4, 0.006, 0.014), Vector3(1.0, 0.034, 0.0), gold)             # a gold rule under the title
	_box(cover, Vector3(0.06, 0.008, 0.44), Vector3(1.0, 0.034, -0.82), gold)          # a small cross above the title
	_box(cover, Vector3(0.24, 0.008, 0.06), Vector3(1.0, 0.034, -0.88), gold)
	var title := Label3D.new()
	title.text = "THE BIBLE GAME"
	title.font_size = 120
	title.pixel_size = 0.0032
	title.modulate = GOLD
	title.outline_size = 0
	title.rotation_degrees = Vector3(-90, 0, 0)
	title.position = Vector3(1.0, 0.04, -0.28)
	cover.add_child(title)
	cover_labels.append(title)
	var sub := Label3D.new()
	sub.text = "A journey through the book of Genesis"
	sub.font_size = 64
	sub.pixel_size = 0.0028
	sub.modulate = GOLD.darkened(0.15)
	sub.rotation_degrees = Vector3(-90, 0, 0)
	sub.position = Vector3(1.0, 0.04, 0.28)
	cover.add_child(sub)
	cover_labels.append(sub)
	# the quote on the left page, shown once the book is open
	quote = Label3D.new()
	quote.text = "“In the beginning was the Word,\nand the Word was with God,\nand the Word was God.”\n\nJohn 1:1"
	quote.font_size = 72
	quote.pixel_size = 0.0019
	quote.modulate = Color(0.32, 0.24, 0.14, 0.0)
	quote.outline_size = 0
	quote.visible = false
	quote.rotation_degrees = Vector3(-90, 0, 0)
	quote.position = Vector3(-1.0, 0.405, 0.0)
	add_child(quote)
	# loose pages that sweep across when the book opens
	for i in 5:
		var pv := Node3D.new()
		pv.position = Vector3(0.0, 0.286 + i * 0.004, 0.0)
		add_child(pv)
		_box(pv, Vector3(1.88, 0.004, 2.66), Vector3(0.96, 0.0, 0.0), _mat(CREAM.darkened(0.03 * i), 0.9))
		flips.append(pv)
	# the column of light that rises from the open book
	beam = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.2
	cm.bottom_radius = 0.45
	cm.height = 7.0
	cm.rings = 1
	beam.mesh = cm
	beam.position = Vector3(1.0, 3.8, 0.0)
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bmat.albedo_color = Color(1.0, 0.82, 0.45, 0.0)
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 1.0)])
	gt.gradient = gr
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	bmat.albedo_texture = gt
	beam.material_override = bmat
	beam.visible = false
	add_child(beam)

## One arm of the cross: grows from its anchor outwards (a gold fill over a dim bronze outline).
func _piece(key: String, anchor: Vector3, dir: Vector3, length: float) -> void:
	var w := 0.17
	var size := Vector3(w, 0.006, length) if abs(dir.z) > 0.5 else Vector3(length, 0.006, w)
	var off := dir * length * 0.5
	_box(self, size, anchor + off + Vector3(0, -0.0015, 0), _mat(Color(0.30, 0.2, 0.1), 0.9))
	var pv := Node3D.new()
	pv.position = anchor
	add_child(pv)
	_box(pv, size, off, _mat(GOLD, 0.3, 0.8, 1.5))
	pieces[key] = [pv, abs(dir.z) > 0.5]
	pv.scale = Vector3(1, 1, 0.001) if abs(dir.z) > 0.5 else Vector3(0.001, 1, 1)

## Swap the box-built Bible for the real models (Quaternius): a closed book that opens into an open one.
## `procedural` are the nodes _book() just made; they stay only if the models are missing.
func _use_models(procedural: Array) -> void:
	if not Models.has("Book3_Closed") or not Models.has("Book2_Open"):
		return
	var holder := Node3D.new()
	add_child(holder)
	var closed := Models.spawn(holder, "Book3_Closed", Vector3(0, -1.4, 0), 2.8)
	if closed == null:
		holder.queue_free()
		return
	holder.rotation.z = -PI / 2.0
	holder.position = Vector3(1.0, 0.31 * 2.8 / 0.81 * 0.5, 0.0)
	_closed_model = holder
	var open_h := 0.17 * (4.0 / 0.93)
	_open_model = Models.spawn(self, "Book2_Open", Vector3(0.0, 0.0, 0.0), open_h)
	_open_model.visible = false
	_page_y = open_h + 0.012
	_page_x = 1.0
	for n in procedural:
		if n != quote and n != beam:
			(n as Node3D).visible = false
	quote.position = Vector3(-1.0, _page_y + 0.09, 0.0)
	_models = true

func _cross() -> void:
	var cx := _page_x
	var y := _page_y
	var bar_z := -0.35
	_piece("lower", Vector3(cx, y, 0.95), Vector3(0, 0, -1), 0.95 - bar_z - 0.085)
	_piece("top", Vector3(cx, y, bar_z - 0.085), Vector3(0, 0, -1), 0.6)
	_piece("left", Vector3(cx - 0.085, y, bar_z), Vector3(-1, 0, 0), 0.55)
	_piece("right", Vector3(cx + 0.085, y, bar_z), Vector3(1, 0, 0), 0.55)
	var c := _box(self, Vector3(0.17, 0.006, 0.17), Vector3(cx, y, bar_z), _mat(GOLD, 0.3, 0.8, 1.5))
	c.scale = Vector3(0.001, 1, 0.001)
	pieces["center"] = [c, false]

func _set_progress(p: float) -> void:
	_grow("lower", clamp(p / 50.0, 0.0, 1.0))
	_grow("center", clamp((p - 50.0) / 5.0, 0.0, 1.0))
	_grow("left", clamp((p - 55.0) / 30.0, 0.0, 1.0))
	_grow("right", clamp((p - 55.0) / 30.0, 0.0, 1.0))
	_grow("top", clamp((p - 85.0) / 15.0, 0.0, 1.0))
	for ph in PHRASES:
		if p >= ph[0]:
			status.text = ph[1]
	if p >= 100.0:
		status.text = "Illuminated"

func _grow(key: String, f: float) -> void:
	var e: Variant = pieces[key]
	var n: Node3D = e[0]
	var s: float = max(f, 0.001)
	if key == "center":
		n.scale = Vector3(s, 1, s)
	elif e[1]:
		n.scale = Vector3(1, 1, s)
	else:
		n.scale = Vector3(s, 1, 1)

func _dust() -> void:
	var cp := CPUParticles3D.new()
	cp.amount = 160
	cp.lifetime = 10.0
	cp.preprocess = 10.0
	cp.position = Vector3(1.0, 2.0, 0.0)
	cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cp.emission_box_extents = Vector3(5.0, 2.6, 4.0)
	cp.direction = Vector3(0, 1, 0)
	cp.spread = 180.0
	cp.initial_velocity_min = 0.02
	cp.initial_velocity_max = 0.14
	cp.gravity = Vector3(0, 0.03, 0)
	cp.scale_amount_min = 0.4
	cp.scale_amount_max = 1.5
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 0.85, 0.5, 0.0), Color(1, 0.85, 0.5, 0.7), Color(1, 0.85, 0.5, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	cp.color_ramp = g
	var qm := QuadMesh.new()
	qm.size = Vector2(0.06, 0.06)
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dm.vertex_color_use_as_albedo = true
	var dt := GradientTexture2D.new()
	dt.fill = GradientTexture2D.FILL_RADIAL
	dt.fill_from = Vector2(0.5, 0.5)
	dt.fill_to = Vector2(0.5, 0.0)
	var dg := Gradient.new()
	dg.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	dt.gradient = dg
	dm.albedo_texture = dt
	qm.material = dm
	cp.mesh = qm
	add_child(cp)

func _ui() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 10
	add_child(cl)
	prompt = Label.new()
	prompt.text = "Tap or press any key to begin"
	prompt.add_theme_font_size_override("font_size", 22)
	prompt.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.position.y -= 60
	cl.add_child(prompt)
	status = Label.new()
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	status.grow_horizontal = Control.GROW_DIRECTION_BOTH
	status.position.y -= 56
	status.modulate.a = 0.0
	cl.add_child(status)
	white = ColorRect.new()
	white.set_anchors_preset(Control.PRESET_FULL_RECT)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(white)

# ---------------------------------------------------------------- sound (synthesised, no files)

func _wav(samples: PackedFloat32Array, rate: int) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clamp(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w

func _audio() -> void:
	var rate := 16000
	# a warm pad (A major) that swells with the opening
	var n := rate * 14
	var pad := PackedFloat32Array()
	pad.resize(n)
	var freqs := [110.0, 164.8, 220.0, 277.2, 329.6, 440.0]
	for i in n:
		var t := float(i) / rate
		var env: float = min(1.0, t / 4.0) * clamp((14.0 - t) / 2.5, 0.0, 1.0)
		var v := 0.0
		for k in freqs.size():
			v += sin(TAU * freqs[k] * t) * (0.5 / (k + 1.0)) + sin(TAU * freqs[k] * 1.004 * t) * (0.3 / (k + 1.0))
		pad[i] = v * env * (0.65 + 0.35 * sin(TAU * 0.18 * t)) * 0.32
	_snd["pad"] = _wav(pad, rate)
	# leather creak
	var cn := int(rate * 1.6)
	var creak := PackedFloat32Array()
	creak.resize(cn)
	var lp := 0.0
	for i in cn:
		var t := float(i) / rate
		lp += (randf_range(-1, 1) - lp) * 0.06
		var f := 62.0 + 28.0 * sin(t * 3.1)
		creak[i] = (sin(TAU * f * t) * 0.22 + lp * 0.5) * sin(PI * t / 1.6)
	_snd["creak"] = _wav(creak, rate)
	# paper rustle
	var rn := int(rate * 0.7)
	var rus := PackedFloat32Array()
	rus.resize(rn)
	var rl := 0.0
	for i in rn:
		var t := float(i) / rate
		rl += (randf_range(-1, 1) - rl) * 0.5
		rus[i] = (randf_range(-1, 1) - rl) * 0.4 * exp(-t * 5.0) * min(1.0, t * 60.0)
	_snd["rustle"] = _wav(rus, rate)
	# a bright chime
	var chn := rate * 4
	var chm := PackedFloat32Array()
	chm.resize(chn)
	for i in chn:
		var t := float(i) / rate
		chm[i] = (sin(TAU * 880.0 * t) * 0.5 + sin(TAU * 1318.5 * t) * 0.35 + sin(TAU * 1760.0 * t) * 0.2) * exp(-t * 1.3) * 0.5
	_snd["chime"] = _wav(chm, rate)

func _sound(key: String, db := -6.0) -> void:
	if not _snd.has(key):
		return
	var p := AudioStreamPlayer.new()
	p.stream = _snd[key]
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

# ---------------------------------------------------------------- the sequence

func _wait(s: float) -> bool:
	await get_tree().create_timer(s).timeout
	return is_inside_tree() and not finished

func _play() -> void:
	create_tween().tween_property(prompt, "modulate:a", 0.0, 0.4)
	_sound("pad", -9.0)
	_sound("creak", -10.0)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "position", Vector3(0.7, 3.5, 4.3), 3.0)
	tw.tween_property(self, "look", Vector3(0.9, 0.2, 0.0), 3.0)
	if _models:
		# light gathers on the closed book, then it opens (the real models swap with a flash)
		create_tween().tween_property(glow, "light_energy", 6.0, 1.3)
		if not await _wait(1.5):
			return
		_closed_model.visible = false
		_open_model.visible = true
		_open_model.scale = Vector3(0.4, 0.4, 1.0)
		create_tween().tween_property(_open_model, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_sound("rustle", -8.0)
		create_tween().tween_property(glow, "light_energy", 1.3, 1.2)
		quote.visible = true
		create_tween().tween_property(quote, "modulate:a", 0.85, 1.4)
		if not await _wait(1.8):
			return
		flips.clear()
	else:
		# the cover swings open
		var ct := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		ct.tween_method(_set_cover, 0.0, PI - 0.02, 2.4)
		if not await _wait(2.5):
			return
		quote.visible = true
		create_tween().tween_property(quote, "modulate:a", 0.85, 1.4)
	# the pages sweep across, one after another (box-built book only)
	for i in flips.size():
		var pv: Node3D = flips[i]
		var y0: float = pv.position.y
		var y1: float = 0.364 + i * 0.004
		var ft := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		ft.tween_method(_set_flip.bind(pv, y0, y1), 0.0, 1.0, 1.0)
		_sound("rustle", -12.0)
		if not await _wait(0.42):
			return
	if not await _wait(0.8):
		return
	# the light rises and the cross fills with gold
	beam.visible = true
	var bt := create_tween().set_parallel(true)
	bt.tween_property(beam.material_override, "albedo_color:a", 0.22, 2.2)
	bt.tween_property(glow, "light_energy", 1.3, 2.2)
	var ct2 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ct2.tween_property(cam, "position", Vector3(1.0, 2.7, 1.9), 4.5)
	ct2.tween_property(self, "look", Vector3(1.0, 0.3, -0.1), 4.5)
	create_tween().tween_property(status, "modulate:a", 1.0, 0.6)
	var pt := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pt.tween_method(_set_progress, 0.0, 100.0, 5.5)
	if not await _wait(5.8):
		return
	_sound("chime", -4.0)
	var ft2 := create_tween().set_parallel(true)
	ft2.tween_property(glow, "light_energy", 5.0, 1.2)
	if not await _wait(0.9):
		return
	_leave(1.4)

func _set_cover(a: float) -> void:
	cover.rotation.z = a
	left_block.visible = a > 1.5
	for n in cover_labels:
		n.visible = a < 1.5

func _set_flip(a: float, pv: Node3D, y0: float, y1: float) -> void:
	pv.rotation.z = a * PI
	pv.position.y = lerp(y0, y1, a) + sin(a * PI) * 0.35

func _leave(secs: float) -> void:
	if finished:
		return
	finished = true
	if _fade_tw:
		_fade_tw.kill()
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	white.color = Color(1.0, 0.95, 0.8, 0.0)
	t.tween_property(white, "color:a", 1.0, secs)
	t.tween_property(cam, "position", Vector3(cam.position.x, 0.9, cam.position.z - 0.9), secs)
	await t.finished
	if is_inside_tree():
		GameState.came_from_intro = true
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
