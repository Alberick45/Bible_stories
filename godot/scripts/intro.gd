extends Node3D
## The opening sequence, shown before the menu: a leather Bible (our own model, made here) lies in the dark among drifting golden
## dust. At a tap the clasp lifts, the cover swings over, the pages riffle, a column of light rises and a cross fills with gold; the light then floods the screen into the menu.

const Lang := preload("res://scripts/lang.gd")
const LanguageScreen := preload("res://scripts/language_screen.gd")
const GOLD := Color(0.96, 0.74, 0.26)
const CREAM := Color(0.74, 0.67, 0.52)
const PAGE_W := 1.9          # one page, from the gutter to the outer edge
const PAGE_D := 2.7
const PAGE_Y := 0.06          # the pages rest on the back cover
const PAGE_T := 0.2          # how deep each block of pages is
const INK := Color(0.27, 0.19, 0.11)
const PHRASES := [[0, "Opening the Scriptures..."], [15, "Preparing the World..."], [30, "Illuminating the Pages..."],
	[45, "Gathering the Voices..."], [60, "Raising the Characters..."], [75, "Bringing History to Life..."], [90, "Preparing Your Journey..."]]

var cam: Camera3D
var look := Vector3(1.0, 0.2, 0.0)
var cover: Node3D
var left_block: Node3D
var clasp: Node3D
var flips: Array = []
var cross_parts: Array = []
var page_text: Array = []          # the writing on the open pages, shown once they lie still
var cover_labels: Array = []
var _page_y := PAGE_Y + PAGE_T + 0.008
var _page_x := 1.045
var beam: MeshInstance3D
var glow: OmniLight3D
var prompt: Label
var status: Label
var white: ColorRect
var pieces: Dictionary = {}
var started := false
var choosing := false          # the language screen is up
var finished := false
var _t := 0.0
var _snd := {}
var _fade_tw: Tween

func _ready() -> void:
	_environment()
	_table()
	_book()
	var before := get_child_count()
	_cross()
	for n: Node in get_children().slice(before):          # the cross waits until the leaves lie still
		cross_parts.append(n)
		(n as Node3D).visible = false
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
	if not Lang.asked():          # the very first start: which language?
		choosing = true
		var screen: CanvasLayer = LanguageScreen.new()
		screen.connect("chosen", func() -> void: get_tree().reload_current_scene())
		add_child(screen)

func _process(delta: float) -> void:
	_t += delta
	_fit_camera()
	if not started:       # idle: the closed book breathes under the lamp
		cam.position.y = 3.7 + sin(_t * 0.6) * 0.05
		cam.position.x = 1.0 + sin(_t * 0.25) * 0.25
		prompt.modulate.a = 0.45 + 0.4 * (0.5 + 0.5 * sin(_t * 2.2))
	cam.look_at(look)

func _unhandled_input(event: InputEvent) -> void:
	var pressed: bool = (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed)
	if not pressed or finished or choosing:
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
	env.glow_hdr_threshold = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var spot := SpotLight3D.new()
	spot.position = Vector3(2.6, 6.5, 3.8)
	spot.light_color = Color(1.0, 0.86, 0.62)
	spot.light_energy = 3.0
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
	var leather := _mat(Color(0.30, 0.08, 0.06), 0.5)
	var dark := _mat(Color(0.19, 0.045, 0.035), 0.6)
	var gold := _mat(GOLD, 0.35, 0.9, 0.5)
	var paper := _mat(CREAM, 0.9)
	_box(self, Vector3(2.06, 0.06, 2.86), Vector3(1.01, 0.03, 0.0), leather)               # back cover
	_pages(self, 1.0, paper, gold)
	var spine := MeshInstance3D.new()          # a rounded spine with raised gilt bands
	var round_spine := CylinderMesh.new()
	round_spine.top_radius = 0.16
	round_spine.bottom_radius = 0.16
	round_spine.height = 2.86
	spine.mesh = round_spine
	spine.material_override = leather
	spine.rotation.x = PI * 0.5
	spine.position = Vector3(0.0, 0.05, 0.0)
	spine.scale = Vector3(1.0, 1.0, 0.45)
	add_child(spine)
	for z: float in [-1.1, -0.55, 0.55, 1.1]:
		_box(self, Vector3(0.36, 0.03, 0.05), Vector3(0.0, 0.115, z), gold)
	_box(self, Vector3(0.05, 0.006, 2.95), Vector3(0.015, _page_y - 0.008, 0.08), _mat(Color(0.62, 0.05, 0.07), 0.7))          # ribbon marker
	left_block = Node3D.new()
	left_block.visible = false
	add_child(left_block)
	_pages(left_block, -1.0, paper, gold)

	# the front cover hinges on the spine: it lies on the pages when shut and beside the back cover when open
	cover = Node3D.new()
	cover.position = Vector3(0, 0.17, 0)
	add_child(cover)
	_box(cover, Vector3(2.06, 0.06, 2.86), Vector3(1.01, 0.14, 0.0), leather)
	_box(cover, Vector3(1.94, 0.005, 2.74), Vector3(1.0, 0.108, 0.0), _mat(CREAM.darkened(0.2), 0.9))          # the endpaper inside
	var top := 0.173
	for inset: float in [0.0, 0.09]:          # a double gilt frame
		for t: float in [-1.0, 1.0]:
			_box(cover, Vector3(1.8 - inset * 2.0, 0.006, 0.024), Vector3(1.01, top, t * (1.3 - inset)), gold)
			_box(cover, Vector3(0.024, 0.006, 2.6 - inset * 2.0), Vector3(1.01 + t * (0.9 - inset), top, 0.0), gold)
	for cx: float in [-1.0, 1.0]:          # brass corners
		for cz: float in [-1.0, 1.0]:
			_box(cover, Vector3(0.2, 0.02, 0.2), Vector3(1.01 + cx * 0.93, top, cz * 1.33), dark)
			_box(cover, Vector3(0.09, 0.035, 0.09), Vector3(1.01 + cx * 0.97, top, cz * 1.37), gold)
	_box(cover, Vector3(0.07, 0.01, 0.52), Vector3(1.01, top, -0.78), gold)          # the cross above the title
	_box(cover, Vector3(0.3, 0.01, 0.07), Vector3(1.01, top, -0.88), gold)
	_box(cover, Vector3(1.2, 0.006, 0.014), Vector3(1.01, top, 0.17), gold)
	cover_labels.append(_write(cover, "THE BIBLE GAME", Vector3(1.01, top + 0.01, -0.1), 1.45, 0.3, GOLD))
	cover_labels.append(_write(cover, "Old and New\nTestaments", Vector3(1.01, top + 0.01, 0.56), 1.2, 0.5, GOLD.darkened(0.12)))
	clasp = Node3D.new()          # a strap over the fore edge, which lifts before the cover does
	clasp.position = Vector3(1.86, 0.35, 0.0)
	add_child(clasp)
	_box(clasp, Vector3(0.24, 0.03, 0.3), Vector3(0.12, 0.0, 0.0), dark)
	_box(clasp, Vector3(0.035, 0.3, 0.3), Vector3(0.24, -0.15, 0.0), dark)
	_box(clasp, Vector3(0.09, 0.04, 0.2), Vector3(0.05, 0.012, 0.0), gold)

	# the verse on the left page, each part sized to stay inside the margins
	page_text.append(_write(self, "THE GOSPEL OF JOHN", Vector3(-_page_x, _page_y, -1.0), 1.15, 0.16, Color(0.45, 0.14, 0.08)))
	page_text.append(_write(self, "In the beginning\nwas the Word,\nand the Word\nwas with God,\nand the Word\nwas God.", Vector3(-_page_x, _page_y, 0.02), 1.32, 1.6, INK))
	page_text.append(_write(self, "John 1:1", Vector3(-_page_x, _page_y, 1.06), 0.55, 0.16, Color(0.45, 0.14, 0.08)))
	for z: float in [-0.84, 0.9]:
		page_text.append(_write(self, "———  ◆  ———", Vector3(-_page_x, _page_y, z), 0.8, 0.1, GOLD.darkened(0.35)))
	for label: Label3D in page_text:
		label.modulate.a = 0.0
		label.visible = false
	# leaves that riffle across when the book opens; each one bends as it turns
	for i in 9:
		var leaf := MeshInstance3D.new()
		var lm := _mat(CREAM.lightened(0.04 * (i % 3)), 0.9)
		lm.cull_mode = BaseMaterial3D.CULL_DISABLED
		leaf.material_override = lm
		leaf.visible = false
		add_child(leaf)
		flips.append(leaf)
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

## The top of a block of pages, `u` of the way from the gutter (0) to the outer edge (1): sunk at the gutter, flat where the
## writing goes, rounding off at the edge.
func _lift(u: float) -> float:
	return PAGE_T * smoothstep(0.0, 0.16, u) * (1.0 - 0.3 * smoothstep(0.93, 1.0, u))

## One block of pages, curved like a real open book. `side` is 1 for the right page and -1 for the left.
func _pages(parent: Node, side: float, paper: Material, gilt: Material) -> void:
	var half := PAGE_D * 0.5
	var steps := 24
	var top := SurfaceTool.new()
	var edge := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	edge.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in steps:
		var u0 := float(i) / steps
		var u1 := float(i + 1) / steps
		var a := Vector3(side * u0 * PAGE_W, PAGE_Y + _lift(u0), -half)
		var b := Vector3(side * u1 * PAGE_W, PAGE_Y + _lift(u1), -half)
		var c := Vector3(b.x, b.y, half)
		var d := Vector3(a.x, a.y, half)
		_quad(top, a, b, c, d, Vector3.UP)
		for z: float in [-half, half]:          # head and foot of the block
			_quad(edge, Vector3(a.x, PAGE_Y, z), Vector3(b.x, PAGE_Y, z), Vector3(b.x, b.y, z), Vector3(a.x, a.y, z), Vector3(0, 0, signf(z)))
	var x := side * PAGE_W
	var y := PAGE_Y + _lift(1.0)
	_quad(edge, Vector3(x, PAGE_Y, -half), Vector3(x, PAGE_Y, half), Vector3(x, y, half), Vector3(x, y, -half), Vector3(side, 0, 0))
	for part: Array in [[top, paper], [edge, gilt if side == 0.0 else _mat(Color(0.72, 0.55, 0.24), 0.45, 0.6)]]:
		var st: SurfaceTool = part[0]
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var m: StandardMaterial3D = (part[1] as StandardMaterial3D).duplicate()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.material_override = m
		parent.add_child(mi)

## Two triangles wound so that their normal is `facing`.
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, facing: Vector3) -> void:
	var order: Array = [a, b, c, a, c, d]
	if (c - a).cross(b - a).dot(facing) < 0.0:          # Godot's front faces run clockwise
		order = [a, c, b, a, d, c]
	for p: Vector3 in order:
		st.add_vertex(p)

## Lettering laid flat, as large as will fit inside `wide` by `deep`.
func _write(parent: Node, text: String, pos: Vector3, wide: float, deep: float, col: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 96
	l.outline_size = 0
	l.modulate = col
	l.line_spacing = 6.0
	var font: Font = ThemeDB.fallback_font
	var px := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1.0, 96)
	var lines := text.count("\n")
	l.pixel_size = minf(wide / maxf(px.x, 1.0), deep / maxf(px.y + lines * 6.0, 1.0))
	l.rotation_degrees = Vector3(-90, 0, 0)
	l.position = pos
	parent.add_child(l)
	return l

## Bend leaf `leaf` for a turn `t` from 0 (flat on the right) to 1 (flat on the left): the outer edge trails behind the hinge.
func _turn(t: float, leaf: MeshInstance3D, lay: float) -> void:
	var half := PAGE_D * 0.5 - 0.02
	var steps := 16
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat := Vector2.ZERO          # where the strip has got to, before the gutter's curve is added
	var prev := Vector3(0.0, PAGE_Y + 0.006 + lay, 0.0)
	for i in steps:
		var u := float(i + 1) / steps
		var angle := clampf(PI * t - sin(PI * t) * 1.1 * u, 0.0, PI)
		flat += Vector2(cos(angle), sin(angle)) * (PAGE_W / steps)
		var next := Vector3(flat.x, PAGE_Y + 0.006 + lay + flat.y + _lift(u), 0.0)
		_quad(st, prev + Vector3(0, 0, -half), next + Vector3(0, 0, -half), next + Vector3(0, 0, half), prev + Vector3(0, 0, half), Vector3.UP)
		prev = next
	st.generate_normals()
	leaf.mesh = st.commit()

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
	cl.add_child(prompt)
	_bottom(prompt, 60.0)
	status = Label.new()
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_constant_override("outline_size", 8)
	status.add_theme_color_override("font_outline_color", Color(0.12, 0.06, 0.03))
	status.modulate.a = 0.0
	cl.add_child(status)
	_bottom(status, 56.0)
	white = ColorRect.new()
	white.set_anchors_preset(Control.PRESET_FULL_RECT)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(white)

## A line of text across the bottom of the screen, whatever its size or shape.
func _bottom(l: Label, up: float) -> void:
	l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_left = 0.0
	l.offset_right = 0.0
	l.offset_top = -up
	l.offset_bottom = -up + 32.0

## Keeps the whole book in view: on a window squarer than 16:9 the width is held, so nothing slides off the sides.
func _fit_camera() -> void:
	var size := get_viewport().get_visible_rect().size
	var narrow := size.x / size.y < 16.0 / 9.0 - 0.01
	cam.keep_aspect = Camera3D.KEEP_WIDTH if narrow else Camera3D.KEEP_HEIGHT
	cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(23.0)) * 16.0 / 9.0)) if narrow else 46.0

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
	# the clasp lifts while the camera drifts across to meet the open book
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "position", Vector3(0.0, 4.0, 3.1), 3.2)
	tw.tween_property(self, "look", Vector3(0.0, 0.15, 0.12), 3.2)
	create_tween().tween_property(clasp, "rotation:z", 2.1, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(glow, "light_energy", 1.4, 1.2)
	if not await _wait(0.7):
		return
	clasp.visible = false
	var ct := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ct.tween_method(_set_cover, 0.0, PI, 2.1)
	if not await _wait(1.7):
		return
	# the leaves riffle over, one after another
	for i in flips.size():
		var leaf: MeshInstance3D = flips[i]
		var ft := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		ft.tween_callback(leaf.show)
		ft.tween_method(_turn.bind(leaf, i * 0.0006), 0.0, 1.0, 0.85)
		ft.tween_callback(leaf.hide)
		_sound("rustle", -13.0)
		if not await _wait(0.14):
			return
	if not await _wait(0.9):
		return
	create_tween().tween_property(glow, "light_energy", 0.6, 1.0)
	for part: Node3D in cross_parts:
		part.visible = true
	for label: Label3D in page_text:          # the words appear, line group by line group
		label.visible = true
		create_tween().tween_property(label, "modulate:a", 1.0, 0.9)
	_sound("chime", -12.0)
	if not await _wait(3.6):
		return
	# the light rises and the cross fills with gold
	for label: Label3D in page_text:          # the camera moves in: the verse bows out before it reaches the edge
		create_tween().tween_property(label, "modulate:a", 0.0, 0.8)
	beam.visible = true
	var bt := create_tween().set_parallel(true)
	bt.tween_property(beam.material_override, "albedo_color:a", 0.14, 2.2)
	bt.tween_property(glow, "light_energy", 0.7, 2.2)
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
	# the left-hand pages build up under the cover as it comes down
	left_block.visible = a > 1.9
	left_block.scale.y = clampf((a - 1.9) / (PI - 1.9), 0.05, 1.0)
	left_block.position.y = PAGE_Y * (1.0 - left_block.scale.y)
	for n: Node3D in cover_labels:
		n.visible = a < 1.5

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
