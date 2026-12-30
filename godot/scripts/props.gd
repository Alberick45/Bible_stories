extends RefCounted
## Shared builders for the per-chapter set pieces: site finding, tents, altars, fires, angels, brick, bubbles.

const Terrain := preload("res://scripts/terrain.gd")
const Models := preload("res://scripts/models.gd")

static func mat(c: Color, rough := 0.95, glow := 0.0, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.roughness = rough
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	elif glow <= 0.0 and rough >= 0.85:
		preload("res://scripts/scenery.gd").detail(m)
	return m

static func box(parent: Node3D, size: Vector3, pos: Vector3, col: Color, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation.y = rot_y
	mi.material_override = mat(col)
	parent.add_child(mi)
	return mi

static func solid(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.position = pos
	body.add_child(cs)
	parent.add_child(body)

## Find a flat, dry spot near (cx, cz) that is at least `gap` metres from every point in `taken`; records the result in `taken`.
static func flat(taken: Array, cx: float, cz: float, reach := 30.0, gap := 22.0, need_dry := true) -> Vector3:
	# pass 0: flat ground near the wanted spot; pass 1: wider search, gentler slopes allowed (a lake may cover the wanted spot)
	for pass_i in 2:
		var max_r := reach if pass_i == 0 else reach * 3.5 + 40.0
		var slope := 0.8 if pass_i == 0 else 2.2
		var r := 0.0
		while r <= max_r:
			for k in 12:
				var a := k * TAU / 12.0
				var x := cx + cos(a) * r
				var z := cz + sin(a) * r
				if absf(x) > 225.0 or absf(z) > 225.0:
					continue
				var h: float = Terrain.height(x, z)
				if need_dry and h < Terrain.WATER_LEVEL + 1.4:
					continue
				var near := false
				for s in taken:
					if Vector2(x - s.x, z - s.z).length() < gap:
						near = true
						break
				if near:
					continue
				var ok := true
				for o in [Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6)]:
					var h2: float = Terrain.height(x + o.x, z + o.y)
					if absf(h2 - h) > slope or (need_dry and h2 < Terrain.WATER_LEVEL + 1.0):
						ok = false
						break
				if ok:
					var site := Vector3(x, h, z)
					taken.append(site)
					return site
			r += 4.0
	var fb := Vector3(cx, Terrain.height(cx, cz), cz)
	taken.append(fb)
	return fb
## The highest reasonably flat spot within `radius` (for a mountain-top altar).
static func summit(radius := 120.0) -> Vector3:
	if not Terrain.mountain.is_empty():
		return Terrain.peak()
	var best := Vector3(0, -1000, 0)
	var x := -radius
	while x <= radius:
		var z := -radius
		while z <= radius:
			var h: float = Terrain.height(x, z)
			if h > best.y and Terrain.normal_at(x, z).y > 0.93:
				best = Vector3(x, h, z)
			z += 4.0
		x += 4.0
	return best

static func stone_altar(parent: Node3D, pos: Vector3, scale := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.scale = Vector3.ONE * scale
	parent.add_child(root)
	for i in 3:
		box(root, Vector3(3.4 - i * 0.9, 0.5, 2.6 - i * 0.6), Vector3(0, 0.25 + i * 0.5, 0), Color("8d877a").darkened(i * 0.07), i * 0.22)
	for i in 10:
		var a := i * TAU / 10.0
		box(root, Vector3(0.7, 0.5 + (i % 3) * 0.2, 0.6), Vector3(cos(a) * 3.2, 0.3, sin(a) * 3.2), Color("7f796c").darkened((i % 4) * 0.05), a)
	solid(root, Vector3(3.2, 1.4, 2.4), Vector3(0, 0.7, 0))
	return root

## A small, flickering fire (cone + warm light).
static func fire(parent: Node3D, pos: Vector3, size := 1.0, energy := 2.5) -> Node3D:
	var f := Node3D.new()
	f.position = pos
	parent.add_child(f)
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.28 * size
	cm.height = 0.9 * size
	cone.mesh = cm
	cone.position.y = 0.45 * size
	cone.material_override = mat(Color(1.0, 0.55, 0.15), 0.5, 4.0)
	f.add_child(cone)
	var l := OmniLight3D.new()
	l.position.y = 1.0 * size
	l.light_color = Color(1.0, 0.65, 0.3)
	l.light_energy = energy
	l.omni_range = 11.0 * size
	f.add_child(l)
	var tw := f.create_tween().set_loops()
	tw.tween_property(l, "light_energy", energy * 0.75, 0.18)
	tw.tween_property(l, "light_energy", energy * 1.1, 0.23)
	var tw2 := f.create_tween().set_loops()
	tw2.tween_property(cone, "scale", Vector3(1.0, 1.25, 1.0), 0.3)
	tw2.tween_property(cone, "scale", Vector3(1.1, 0.9, 1.1), 0.25)
	# a ring of stones round the fire (model), else a few logs
	if Models.has("campfire_stones"):
		var ring := Models.spawn(f, "campfire_stones", Vector3.ZERO, 0.55 * size, 0.0, Models.stone_fix)
		if ring != null:
			ring.scale = Vector3.ONE * 1.6
			return f
	for i in 4:
		var a := i * TAU / 4.0
		var lg := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.07 * size
		lm.bottom_radius = 0.07 * size
		lm.height = 0.8 * size
		lg.mesh = lm
		lg.position = Vector3(cos(a) * 0.3 * size, 0.08, sin(a) * 0.3 * size)
		lg.rotation = Vector3(deg_to_rad(80), a, 0)
		lg.material_override = mat(Color("3a2616"))
		f.add_child(lg)
	return f

static func tent(parent: Node3D, pos: Vector3, rot_y: float, col: Color) -> Node3D:
	var t := Node3D.new()
	t.position = pos
	t.rotation.y = rot_y
	parent.add_child(t)
	solid(t, Vector3(3.6, 2.4, 4.6), Vector3(0, 1.2, 0))
	# a real tent model (Kenney Nature Kit); the old prism tent stays as the fallback
	var kind := "tent_detailedOpen" if int(absf(pos.x + pos.z)) % 2 == 0 else "tent_detailedClosed"
	if Models.has(kind):
		var canvas := func(c: Color) -> Color:      # the kit's pink canvas -> this tent's own cloth colour
			var base := Color.from_hsv(col.h, min(col.s * 1.5, 1.0), min(col.v * 1.5, 0.85))
			return (base.lightened(0.3) if c.s < 0.42 else base)
		var m := Models.spawn(t, kind, Vector3.ZERO, 3.4, PI, canvas)
		if m != null:
			m.scale = Vector3(1.25, 1.0, 1.25)
			return t
	var pm := PrismMesh.new()
	pm.size = Vector3(4.2, 2.8, 5.0)
	var cloth := MeshInstance3D.new()
	cloth.mesh = pm
	cloth.position.y = 1.4
	cloth.material_override = mat(col, 1.0)
	t.add_child(cloth)
	box(t, Vector3(1.1, 1.8, 0.1), Vector3(0, 0.9, 2.52), col.darkened(0.55))   # the dark doorway
	return t

## A friendly white angel: flowing robe, gentle face, golden hair, halo and feathered wings. Origin at the feet, facing +z.
static func angel(parent: Node3D, pos := Vector3.ZERO) -> Node3D:
	var a := Node3D.new()
	a.position = pos
	parent.add_child(a)
	var white := mat(Color("f7f5ef"), 0.8, 0.1)
	var shade := mat(Color("d3dcf2"), 0.8, 0.08)
	var gold := mat(Color(1.0, 0.82, 0.36), 0.35, 1.3)
	var skin := mat(Color("e8b996"), 0.7, 0.12)
	var hair := mat(Color("d9a441"), 0.6, 0.2)
	var dark := mat(Color("2b1d16"), 0.4, 0.0)
	var robe := MeshInstance3D.new()
	robe.mesh = _angel_robe()
	robe.material_override = white
	a.add_child(robe)
	_blob(a, Vector3(0, 1.62, 0), Vector3(0.24, 0.14, 0.18), white)          # shoulders
	var sash := TorusMesh.new()
	sash.inner_radius = 0.215
	sash.outer_radius = 0.265
	_part(a, sash, Vector3(0, 1.22, 0), gold)
	for s in [-1.0, 1.0]:          # sleeves reaching a little forward, with open hands
		var sleeve := CylinderMesh.new()
		sleeve.top_radius = 0.065
		sleeve.bottom_radius = 0.14
		sleeve.height = 0.62
		var arm := _part(a, sleeve, Vector3(0.32 * s, 1.38, 0.12), shade)
		arm.rotation = Vector3(deg_to_rad(-32), 0, deg_to_rad(24.0 * s))
		_blob(a, Vector3(0.45 * s, 1.1, 0.3), Vector3(0.055, 0.07, 0.045), skin)
	_blob(a, Vector3(0, 1.95, 0), Vector3(0.2, 0.22, 0.19), skin)          # head
	for s in [-1.0, 1.0]:
		_blob(a, Vector3(0.072 * s, 1.975, 0.173), Vector3(0.027, 0.034, 0.018), dark)          # eyes
		_blob(a, Vector3(0.063 * s, 1.99, 0.19), Vector3(0.008, 0.009, 0.006), white)
		_blob(a, Vector3(0.115 * s, 1.905, 0.15), Vector3(0.033, 0.022, 0.014), mat(Color("e58f86"), 0.8, 0.15))          # cheeks
		_blob(a, Vector3(0.17 * s, 1.86, -0.02), Vector3(0.085, 0.24, 0.11), hair)
	for k in 5:          # smile
		var x := (k - 2) * 0.022
		_blob(a, Vector3(x, 1.872 + x * x * 7.0, 0.183), Vector3(0.012, 0.008, 0.008), mat(Color("9a3f3a"), 0.6, 0.0))
	_blob(a, Vector3(0, 2.05, -0.04), Vector3(0.23, 0.18, 0.21), hair)
	_blob(a, Vector3(0, 1.85, -0.12), Vector3(0.2, 0.27, 0.12), hair)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.17
	ring.outer_radius = 0.215
	_part(a, ring, Vector3(0, 2.4, -0.02), gold).rotation.x = deg_to_rad(-10)
	for s in [-1.0, 1.0]:
		var w := Node3D.new()
		w.name = "WingL" if s < 0 else "WingR"
		w.position = Vector3(0.14 * s, 1.55, -0.2)
		a.add_child(w)
		# three rows of feathers hanging from a raised, curved wing arm: long ones behind, short ones in front
		for row in 3:
			var count: int = [11, 9, 8][row]
			for k in count:
				var t := float(k) / float(count - 1)
				var at := Vector3(s * (0.05 + 1.05 * t), 0.62 * sin(t * PI * 0.68), 0.035 * row)
				var length: float = [0.5 + 0.75 * t, 0.34 + 0.34 * t, 0.2 + 0.12 * t][row]
				var ang: float = s * (0.12 + t * t * 1.05)
				var dir := Vector3(sin(ang), -cos(ang), 0)
				var f := _blob(w, at + dir * length * 0.45, Vector3(0.085 - 0.012 * row, length * 0.5, 0.018), shade if (row == 0 and k % 2 == 1) else white)
				f.rotation.z = ang
		for k in 30:          # the smooth upper edge
			var t := k / 29.0
			_blob(w, Vector3(s * (0.05 + 1.05 * t), 0.62 * sin(t * PI * 0.68), 0.08), Vector3(0.095, 0.065, 0.05) * (1.0 - t * 0.5), white)
	var glitter := CPUParticles3D.new()
	var spark := SphereMesh.new()
	spark.radius = 0.016
	spark.height = 0.032
	spark.material = gold
	glitter.mesh = spark
	glitter.amount = 26
	glitter.lifetime = 2.2
	glitter.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	glitter.emission_sphere_radius = 1.1
	glitter.gravity = Vector3(0, 0.12, 0)
	glitter.position.y = 1.4
	a.add_child(glitter)
	var l := OmniLight3D.new()
	l.position = Vector3(0, 1.7, 0.7)
	l.light_color = Color(1.0, 0.95, 0.82)
	l.light_energy = 0.7
	l.omni_range = 7.0
	a.add_child(l)
	return a

static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi

## An ellipsoid with the given half sizes.
static func _blob(parent: Node3D, pos: Vector3, radii: Vector3, m: Material) -> MeshInstance3D:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 16
	ball.rings = 8
	var mi := _part(parent, ball, pos, m)
	mi.scale = radii
	return mi

## A long, softly pleated gown from the hem to the neck.
static func _angel_robe() -> ArrayMesh:
	var profile: Array[Vector2] = [Vector2(0.56, 0.08), Vector2(0.45, 0.35), Vector2(0.32, 0.75), Vector2(0.23, 1.22), Vector2(0.27, 1.5), Vector2(0.21, 1.66), Vector2(0.08, 1.76)]          # (radius, height)
	var segs := 48
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var point := func(r: int, s: int) -> Vector3:
		var ang := s * TAU / segs
		var pleat := 1.0 + sin(ang * 12.0) * 0.09 * clampf(1.0 - profile[r].y / 1.2, 0.0, 1.0)
		return Vector3(cos(ang) * profile[r].x * pleat, profile[r].y, sin(ang) * profile[r].x * pleat * 0.82)
	for r in profile.size() - 1:
		for s in segs:
			for v in [point.call(r, s), point.call(r, s + 1), point.call(r + 1, s), point.call(r, s + 1), point.call(r + 1, s + 1), point.call(r + 1, s)]:
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	return st.commit()

## Flap an angel's wings forever.
static func flap(a: Node3D) -> void:
	for n in ["WingL", "WingR"]:
		var w: Node3D = a.get_node(n)
		var sgn := -1.0 if n == "WingL" else 1.0
		var tw := a.create_tween().set_loops()
		tw.tween_property(w, "rotation:z", deg_to_rad(28) * sgn, 0.55).set_trans(Tween.TRANS_SINE)
		tw.tween_property(w, "rotation:z", deg_to_rad(-12) * sgn, 0.55).set_trans(Tween.TRANS_SINE)

## Move `node` smoothly through world-space points over `secs` (birds, angels). Returns the tween.
static func fly_path(node: Node3D, pts: Array, secs: float) -> Tween:
	var c := Curve3D.new()
	for i in pts.size():
		var tin := Vector3.ZERO
		var tout := Vector3.ZERO
		if i > 0 and i < pts.size() - 1:
			var d: Vector3 = ((pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)) * 0.25
			tin = -d
			tout = d
		c.add_point(pts[i], tin, tout)
	var length := c.get_baked_length()
	var tw := node.create_tween()
	tw.tween_method(func(t: float): node.global_position = c.sample_baked(t * length), 0.0, 1.0, secs)
	return tw

## A speech bubble that floats over a character for a few seconds.
static func bubble(parent: Node3D, text: String, secs := 4.0, height := 2.3) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 56
	l.pixel_size = 0.0045
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.modulate = Color(1.0, 0.97, 0.85)
	l.outline_modulate = Color(0.15, 0.1, 0.02)
	l.outline_size = 14
	l.position.y = height
	l.scale = Vector3.ZERO
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(secs)
	tw.tween_property(l, "scale", Vector3.ZERO, 0.3)
	tw.tween_callback(l.queue_free)
	return l
