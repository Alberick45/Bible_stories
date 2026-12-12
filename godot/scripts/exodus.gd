extends RefCounted
## Props shared by the Exodus chapters: the burning bush, pillars of cloud and fire, water on sloping ground, the plagues, the tablets, the calf and the tabernacle.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")

const WATER_SHADER := preload("res://shaders/water.gdshader")

static func water_material(shallow: Color, deep: Color, alpha := 0.8) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = WATER_SHADER
	m.set_shader_parameter("shallow", shallow)
	m.set_shader_parameter("deep", deep)
	m.set_shader_parameter("alpha", alpha)
	return m

## A ribbon of running water that follows a path along the ground (a stream in a dry wadi). Returns the mesh node; fade it in with `reveal`.
static func stream(parent: Node3D, pts: Array, width: float) -> MeshInstance3D:
	var path: Array = []
	for i in range(pts.size() - 1):
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var n := maxi(int(a.distance_to(b) / 2.5), 1)
		for k in n:
			path.append(a.lerp(b, float(k) / n))
	path.append(Vector2(pts[pts.size() - 1][0], pts[pts.size() - 1][1]))
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in path.size():
		var p: Vector2 = path[i]
		var prev: Vector2 = path[maxi(i - 1, 0)]
		var nxt: Vector2 = path[mini(i + 1, path.size() - 1)]
		var tan := (nxt - prev).normalized()
		var nrm := Vector2(-tan.y, tan.x) * width * 0.5 * (1.0 - 0.35 * float(i) / path.size())     # narrows away from the spring
		var y := Terrain.height(p.x, p.y) + 0.3
		verts.append(Vector3(p.x + nrm.x, y, p.y + nrm.y))
		verts.append(Vector3(p.x - nrm.x, y, p.y - nrm.y))
		uvs.append(Vector2(0, float(i)))
		uvs.append(Vector2(1, float(i)))
		if i > 0:
			var k := i * 2
			idx.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var mat := water_material(Color("5fb0d8"), Color("2f7fb0"), 0.0)
	mi.material_override = mat
	parent.add_child(mi)
	mi.create_tween().tween_method(func(v: float) -> void: mat.set_shader_parameter("alpha", v), 0.0, 0.85, 3.0)
	return mi

static func _g(p: Vector3) -> Vector3:
	return Vector3(p.x, Terrain.height(p.x, p.z), p.z)

static func _emit(parent: Node3D, pos: Vector3, col: Color, strength: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	mi.mesh = sm
	mi.position = pos
	mi.material_override = Props.mat(col, 0.5, strength)
	parent.add_child(mi)
	return mi

## A flat sheet of water over sloping ground: a grid of slabs, each lifted to the highest ground under it, so nothing is buried.
static func water(parent: Node3D, c: Vector3, w: float, l: float, col: Color, alpha := 0.88, cell := 6.0) -> Node3D:
	var grp := Node3D.new()
	parent.add_child(grp)
	var nx := int(ceil(w / cell))
	var nz := int(ceil(l / cell))
	for i in nx:
		for j in nz:
			var x := c.x - w * 0.5 + (i + 0.5) * w / nx
			var z := c.z - l * 0.5 + (j + 0.5) * l / nz
			var top := -100.0
			var low := 100.0
			for dx in [-0.5, 0.0, 0.5]:
				for dz in [-0.5, 0.0, 0.5]:
					var hh := Terrain.height(x + dx * cell, z + dz * cell)
					top = maxf(top, hh)
					low = minf(low, hh)
			var depth := top - low + 0.4      # a block of water reaching down to the lowest ground under it
			var s := Props.box(grp, Vector3(w / nx + 0.05, depth, l / nz + 0.05), Vector3(x, top + 0.1 - depth * 0.5, z), col)
			s.material_override = Props.mat(col, 0.15, 0.0, alpha)
	return grp

static func bush(parent: Node3D, pos: Vector3) -> Node3D:
	var b := Node3D.new()
	b.position = _g(pos)
	parent.add_child(b)
	for i in 7:
		var a := i * 0.9
		var l := _emit(b, Vector3(cos(a) * 0.5, 0.6 + (i % 3) * 0.25, sin(a) * 0.5), Color("5a6a2a"), 0.0)
		l.scale = Vector3(0.7, 0.8, 0.7)
	Props.fire(b, Vector3(0, 0.5, 0), 1.7, 3.5)       # the flame that does not consume
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.7, 0.35)
	li.light_energy = 3.0
	li.omni_range = 18.0
	li.position.y = 1.8
	b.add_child(li)
	return b

## A tall pillar: grey cloud by day, glowing fire by night.
static func pillar(parent: Node3D, pos: Vector3, fiery: bool) -> Node3D:
	var p := Node3D.new()
	p.position = _g(pos)
	parent.add_child(p)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 3.2
	cm.bottom_radius = 1.6
	cm.height = 26.0
	cm.radial_segments = 14
	mi.mesh = cm
	mi.position.y = 13.0
	if fiery:
		mi.material_override = Props.mat(Color(1.0, 0.55, 0.15), 0.5, 2.5, 0.75)
		var li := OmniLight3D.new()
		li.light_color = Color(1.0, 0.6, 0.25)
		li.light_energy = 5.0
		li.omni_range = 40.0
		li.position.y = 8.0
		p.add_child(li)
	else:
		mi.material_override = Props.mat(Color("d8dce4"), 1.0, 0.15, 0.85)
	p.add_child(mi)
	return p

static func snake(parent: Node3D, pos: Vector3) -> Node3D:
	var s := Node3D.new()
	s.position = pos
	parent.add_child(s)
	for i in 9:
		var seg := _emit(s, Vector3(i * 0.22 - 0.9, 0.1, sin(i * 0.9) * 0.18), Color("4a5a2a"), 0.0)
		seg.scale = Vector3(0.38, 0.22, 0.28) * (1.0 - i * 0.05)
	return s

## Two tables of stone, set side by side.
static func tablets(parent: Node3D, pos: Vector3, glow := 0.6) -> Node3D:
	var t := Node3D.new()
	t.position = pos
	parent.add_child(t)
	for i in 2:
		var m := Props.box(t, Vector3(0.55, 0.85, 0.12), Vector3(-0.32 + i * 0.64, 0.6, 0), Color("c9c4b4"))
		m.material_override = Props.mat(Color("c9c4b4"), 0.7, glow)
		Props.box(t, Vector3(0.45, 0.06, 0.14), Vector3(-0.32 + i * 0.64, 0.93, 0), Color("8a847a"))
	return t

static func calf(parent: Node3D, pos: Vector3) -> Node3D:
	var c := Node3D.new()
	c.position = _g(pos)
	parent.add_child(c)
	var gold := Color("e0b43a")
	Props.box(c, Vector3(3.0, 0.8, 2.2), Vector3(0, 0.4, 0), Color("8d877a"))
	var body := _emit(c, Vector3(0, 1.7, 0), gold, 0.5)
	body.scale = Vector3(1.9, 1.1, 1.0)
	var head := _emit(c, Vector3(1.1, 2.0, 0), gold, 0.5)
	head.scale = Vector3(0.7, 0.65, 0.65)
	Props.box(c, Vector3(0.12, 0.45, 0.12), Vector3(1.2, 2.55, 0.28), gold)
	Props.box(c, Vector3(0.12, 0.45, 0.12), Vector3(1.2, 2.55, -0.28), gold)
	for dx in [-0.6, 0.6]:
		for dz in [-0.3, 0.3]:
			Props.box(c, Vector3(0.22, 0.9, 0.22), Vector3(dx, 1.0, dz), gold)
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.8, 0.4)
	li.light_energy = 1.5
	li.omni_range = 12.0
	li.position.y = 3.0
	c.add_child(li)
	return c

## Blood on the lintel and doorposts.
static func blood(parent: Node3D, door: Vector3, rot_y: float) -> void:
	var n := Node3D.new()
	n.position = door
	n.rotation.y = rot_y
	parent.add_child(n)
	var red := Color("8a0f0f")
	Props.box(n, Vector3(1.3, 0.14, 0.1), Vector3(0, 2.3, 0), red)
	Props.box(n, Vector3(0.12, 1.9, 0.1), Vector3(-0.62, 1.2, 0), red)
	Props.box(n, Vector3(0.12, 1.9, 0.1), Vector3(0.62, 1.2, 0), red)

## Falling hail or a drifting swarm of locusts over `pos` for `secs` seconds.
static func plague_fall(parent: Node3D, pos: Vector3, locusts: bool, secs: float) -> void:
	var p := CPUParticles3D.new()
	p.position = pos + Vector3(0, 14.0 if not locusts else 5.0, 0)
	p.amount = 260 if not locusts else 420
	p.lifetime = 2.2 if not locusts else 4.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(22.0, 0.5, 22.0) if not locusts else Vector3(26.0, 3.0, 26.0)
	var m := SphereMesh.new()
	m.radius = 0.12 if not locusts else 0.07
	m.height = m.radius * 2.0
	m.radial_segments = 6
	m.rings = 3
	p.mesh = m
	p.material_override = Props.mat(Color("e8f0f8") if not locusts else Color("6a5a2a"), 0.6, 0.2)
	p.gravity = Vector3(0, -22.0, 0) if not locusts else Vector3(0.5, -0.3, 0)
	if locusts:
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 6.0
		p.spread = 180.0
	parent.add_child(p)
	p.create_tween().tween_callback(p.queue_free).set_delay(secs)

## Water bursting from a rock: a thick arc of spray, foam where it lands, and a stream running away from the rock.
static func gush(parent: Node3D, pos: Vector3, dir: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	var d := dir.normalized()
	var jet := CPUParticles3D.new()
	jet.amount = 520
	jet.lifetime = 1.3
	jet.direction = d + Vector3(0, 0.55, 0)
	jet.spread = 9.0
	jet.initial_velocity_min = 6.0
	jet.initial_velocity_max = 8.5
	jet.gravity = Vector3(0, -11.0, 0)
	var dm := SphereMesh.new()
	dm.radius = 0.06
	dm.height = 0.12
	dm.radial_segments = 6
	dm.rings = 3
	jet.mesh = dm
	jet.material_override = Props.mat(Color(0.35, 0.62, 0.95), 0.05, 0.45, 0.78)
	jet.scale_amount_min = 0.6
	jet.scale_amount_max = 1.5
	root.add_child(jet)
	var foam := CPUParticles3D.new()
	foam.position = d * 5.2 + Vector3(0, -1.2, 0)
	foam.amount = 90
	foam.lifetime = 0.9
	foam.direction = Vector3(0, 1, 0)
	foam.spread = 40.0
	foam.initial_velocity_min = 1.0
	foam.initial_velocity_max = 2.4
	foam.gravity = Vector3(0, -5.0, 0)
	var fm := SphereMesh.new()
	fm.radius = 0.06
	fm.height = 0.12
	fm.radial_segments = 5
	fm.rings = 2
	foam.mesh = fm
	foam.material_override = Props.mat(Color(0.7, 0.85, 1.0), 0.3, 0.5, 0.6)
	root.add_child(foam)
	var li := OmniLight3D.new()
	li.light_color = Color(0.6, 0.8, 1.0)
	li.light_energy = 1.2
	li.omni_range = 10.0
	li.position = d * 3.0 + Vector3(0, 1.0, 0)
	root.add_child(li)
	return root

static func fence(parent: Node3D, c: Vector3, w: float, d: float, col: Color = Color("e9e2d0")) -> Node3D:
	var f := Node3D.new()
	f.position = _g(c)
	parent.add_child(f)
	var gap := 3.0
	Props.box(f, Vector3((w - gap) * 0.5, 2.4, 0.15), Vector3(-(w + gap) * 0.25, 1.2, d * 0.5), col)
	Props.box(f, Vector3((w - gap) * 0.5, 2.4, 0.15), Vector3((w + gap) * 0.25, 1.2, d * 0.5), col)
	Props.box(f, Vector3(w, 2.4, 0.15), Vector3(0, 1.2, -d * 0.5), col)
	Props.box(f, Vector3(0.15, 2.4, d), Vector3(-w * 0.5, 1.2, 0), col)
	Props.box(f, Vector3(0.15, 2.4, d), Vector3(w * 0.5, 1.2, 0), col)
	return f

static func ark(parent: Node3D, pos: Vector3) -> Node3D:
	var a := Node3D.new()
	a.position = pos
	parent.add_child(a)
	var gold := Color("e0b43a")
	var body := Props.box(a, Vector3(1.4, 0.8, 0.85), Vector3(0, 0.6, 0), gold)
	body.material_override = Props.mat(gold, 0.35, 0.3)
	Props.box(a, Vector3(1.5, 0.1, 0.95), Vector3(0, 1.05, 0), gold.lightened(0.15))
	for s in [-0.4, 0.4]:
		Props.box(a, Vector3(0.22, 0.5, 0.35), Vector3(s, 1.35, 0), gold)
	return a

static func table(parent: Node3D, pos: Vector3) -> Node3D:
	var t := Node3D.new()
	t.position = pos
	parent.add_child(t)
	var gold := Color("d9aa3a")
	Props.box(t, Vector3(1.8, 0.12, 0.9), Vector3(0, 0.9, 0), gold)
	for dx in [-0.8, 0.8]:
		for dz in [-0.35, 0.35]:
			Props.box(t, Vector3(0.1, 0.85, 0.1), Vector3(dx, 0.45, dz), Color("7a5a2a"))
	for i in 6:
		Props.box(t, Vector3(0.28, 0.12, 0.22), Vector3(-0.6 + (i % 3) * 0.6, 1.02 + (i / 3) * 0.12, 0), Color("d9b27a"))
	return t

static func lampstand(parent: Node3D, pos: Vector3) -> Node3D:
	var l := Node3D.new()
	l.position = pos
	parent.add_child(l)
	var gold := Color("e0b43a")
	Props.box(l, Vector3(0.7, 0.15, 0.7), Vector3(0, 0.08, 0), gold)
	Props.box(l, Vector3(0.12, 2.0, 0.12), Vector3(0, 1.1, 0), gold)
	Props.box(l, Vector3(2.0, 0.1, 0.1), Vector3(0, 1.8, 0), gold)
	for i in 7:
		var x := (i - 3) * 0.33
		Props.fire(l, Vector3(x, 1.9, 0), 0.25, 0.4)
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.8, 0.45)
	li.light_energy = 1.6
	li.omni_range = 10.0
	li.position.y = 2.3
	l.add_child(li)
	return l

static func altar(parent: Node3D, pos: Vector3) -> Node3D:
	var a := Node3D.new()
	a.position = pos
	parent.add_child(a)
	Props.box(a, Vector3(1.8, 1.2, 1.8), Vector3(0, 0.6, 0), Color("a8793a"))
	for cx in [-0.9, 0.9]:
		for cz in [-0.9, 0.9]:
			Props.box(a, Vector3(0.2, 0.3, 0.2), Vector3(cx, 1.3, cz), Color("d9aa3a"))
	Props.fire(a, Vector3(0, 1.2, 0), 1.0, 2.0)
	return a
