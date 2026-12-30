extends RefCounted
## The city of Enoch at Nod: a plaza with a well, streets lined with mud-brick houses, market stalls, a feasting table, fire pits,
## stone towers and lanterns. build() returns the pieces in the order they should rise from the ground.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Walls := preload("res://scripts/walls.gd")
const Bake := preload("res://scripts/bake.gd")

static func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, Terrain.height(p.x, p.z), p.z)

static func _piece(parent: Node3D, pos: Vector3, rot_y := 0.0) -> Node3D:
	var n := Node3D.new()
	var base := parent.global_position          # `pos` is local to the parent: measure the ground where it really stands
	n.position = Vector3(pos.x, Terrain.height(base.x + pos.x, base.z + pos.z) - base.y, pos.z)
	n.rotation.y = rot_y
	parent.add_child(n)
	return n

static func _disc(parent: Node3D, r: float, h: float, y: float, col: Color) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 24
	m.mesh = c
	m.position.y = y
	m.material_override = Props.mat(col, 1.0)
	parent.add_child(m)

const TALL := 1.5          # storeys stretched so that a grown person stands well under the eaves

## Stands a house on the highest ground it covers, on a stone footing that reaches the lowest, so it never sinks into a slope.
static func _seat(h: Node3D, half: float) -> void:
	var at := h.global_position
	var high := -1e9
	var low := 1e9
	for dx: float in [-half, 0.0, half]:
		for dz: float in [-half, 0.0, half]:
			var y := Terrain.height(at.x + dx, at.z + dz)
			high = maxf(high, y)
			low = minf(low, y)
	h.global_position.y = high
	if high - low > 0.15:
		var deep := high - low + 0.6
		Walls.block(h, Vector3(half * 2.0, deep, half * 2.0), Vector3(0, -deep * 0.5 + 0.05, 0), 0.0, Color("8d7d62"))

## A house assembled from Kenney Fantasy Town wall and roof pieces. Door and windows face +z like the box house. Returns false if the
## models are missing.
static func _house_models(h: Node3D, seed_i: int) -> bool:
	if not (Models.has("wall") and Models.has("wall-door") and Models.has("wall-window-small") and Models.has("roof-gable")):
		return false
	var cell := 2.2
	var nx := 3 if seed_i % 3 == 0 else 2
	var nz := 2
	var w := nx * cell
	var d := nz * cell
	for i in nx:                                       # front (door + windows) and back
		var x := -w * 0.5 + cell * (i + 0.5)
		var front := "wall-door" if i == (seed_i % nx) else "wall-window-small"
		var f := Models.spawn(h, front, Vector3(x, 0.0, d * 0.5), 0.0, PI * 0.5, Models.house_fix)
		var b := Models.spawn(h, "wall", Vector3(x, 0.0, -d * 0.5), 0.0, PI * 0.5, Models.house_fix)
		for m in [f, b]:
			(m as Node3D).scale = Vector3(cell, cell * TALL, cell)
	for s in [-1.0, 1.0]:                              # the two sides
		for k in nz:
			var z := -d * 0.5 + cell * (k + 0.5)
			var nm := "wall-window-small" if k == 0 and seed_i % 2 == 0 else "wall"
			var sd := Models.spawn(h, nm, Vector3(s * w * 0.5, 0.0, z), 0.0, 0.0 if s > 0 else PI, Models.house_fix)
			sd.scale = Vector3(cell, cell * TALL, cell)
	var roof := Models.spawn(h, "roof-gable", Vector3(0, cell * 0.98 * TALL, 0), 0.0, PI * 0.5, Models.house_fix)
	roof.scale = Vector3((d + 1.0) / 1.1, 1.0 * 2.3, (w + 1.0) / 1.07)
	Props.solid(h, Vector3(w, 4.6, d), Vector3(0, 1.7, 0))
	return true

static func house(parent: Node3D, pos: Vector3, rot_y: float, seed_i: int) -> Node3D:
	var h := _piece(parent, pos, rot_y)
	_seat(h, 2.6 if seed_i % 3 != 0 else 3.3)
	if _house_models(h, seed_i):
		Bake.merge(h, 190.0)
		return h
	var walls := [Color("c8a878"), Color("b89868"), Color("d2b48a"), Color("a88a60")]
	var thatch := [Color("8a6a3a"), Color("9a7a44"), Color("7a5c32")]
	var w: float = 4.2 + (seed_i % 3) * 0.5
	var d: float = 4.0 + (seed_i % 2) * 0.8
	Props.box(h, Vector3(w, 4.2, d), Vector3(0, 1.9, 0), walls[seed_i % walls.size()])     # sunk a little into the slope
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(w + 0.9, 1.7, d + 0.9)
	roof.mesh = pm
	roof.position.y = 4.85
	roof.material_override = Props.mat(thatch[seed_i % thatch.size()], 1.0)
	h.add_child(roof)
	Props.box(h, Vector3(1.2, 2.6, 0.12), Vector3(0, 1.3, d * 0.5 + 0.02), Color("3a2616"))            # door (faces +z)
	for s in [-1, 1]:
		Props.box(h, Vector3(0.7, 0.6, 0.1), Vector3(s * w * 0.3, 2.7, d * 0.5 + 0.02), Color("2a1a0c"))
	if seed_i % 2 == 0:
		Props.box(h, Vector3(0.6, 1.4, 0.6), Vector3(w * 0.3, 5.5, -d * 0.2), Color("7f776a"))          # chimney
	Props.solid(h, Vector3(w, 4.2, d), Vector3(0, 1.9, 0))
	Bake.merge(h, 190.0)
	return h

static func tower(parent: Node3D, pos: Vector3, tall: float) -> Node3D:
	var t := _piece(parent, pos)
	var body := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 2.4
	cm.bottom_radius = 2.8
	cm.height = tall
	cm.radial_segments = 6
	body.mesh = cm
	body.position.y = tall * 0.5 - 0.3
	body.material_override = Props.mat(Color("6e6a62"), 0.95)
	t.add_child(body)
	var roof := MeshInstance3D.new()
	var rc := CylinderMesh.new()
	rc.top_radius = 0.0
	rc.bottom_radius = 3.2
	rc.height = 3.0
	rc.radial_segments = 6
	roof.mesh = rc
	roof.position.y = tall + 1.2
	roof.material_override = Props.mat(Color("a8844a"), 1.0)
	t.add_child(roof)
	Props.box(t, Vector3(0.7, 1.4, 0.12), Vector3(0, 1.2, 2.6), Color("2a1a0c"))
	Props.solid(t, Vector3(4.8, tall, 4.8), Vector3(0, tall * 0.5, 0))
	Bake.merge(t, 190.0)
	return t

static func stall(parent: Node3D, pos: Vector3, rot_y: float, awning: Color) -> Node3D:
	var s := _piece(parent, pos, rot_y)
	for x in [-1.6, 1.6]:
		for z in [-1.0, 1.0]:
			Props.box(s, Vector3(0.14, 2.4, 0.14), Vector3(x, 1.2, z), Color("5a3f26"))
	var cloth := Props.box(s, Vector3(3.8, 0.12, 2.8), Vector3(0, 2.5, 0), awning)
	cloth.rotation.x = deg_to_rad(-9)
	Props.box(s, Vector3(3.2, 0.9, 1.0), Vector3(0, 0.45, 0.4), Color("7a5a38"))                 # counter
	var goods := [Color("d63c28"), Color("e0a020"), Color("6b9a2a"), Color("8a2f6a"), Color("c85a1c")]
	for i in 9:                                                                                # heaps of fruit and pots
		var sm := SphereMesh.new()
		sm.radius = 0.17
		sm.height = 0.34
		sm.radial_segments = 8
		sm.rings = 4
		var m := MeshInstance3D.new()
		m.mesh = sm
		m.position = Vector3(-1.2 + i * 0.3, 1.05 + (i % 2) * 0.1, 0.4)
		m.material_override = Props.mat(goods[i % goods.size()], 0.5)
		s.add_child(m)
	Props.solid(s, Vector3(3.2, 1.0, 1.0), Vector3(0, 0.5, 0.4))
	Bake.merge(s, 190.0)
	return s

static func well(parent: Node3D, pos: Vector3) -> Node3D:
	var w := _piece(parent, pos)
	var ring := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.3
	cm.bottom_radius = 1.4
	cm.height = 1.0
	cm.radial_segments = 14
	ring.mesh = cm
	ring.position.y = 0.45
	ring.material_override = Props.mat(Color("8d877a"), 0.95)
	w.add_child(ring)
	_disc(w, 1.05, 0.05, 0.96, Color("1a3a5a"))
	for s in [-1, 1]:
		Props.box(w, Vector3(0.14, 2.6, 0.14), Vector3(1.2 * s, 1.5, 0), Color("5a3f26"))
	Props.box(w, Vector3(3.0, 0.14, 0.14), Vector3(0, 2.7, 0), Color("5a3f26"))
	Props.solid(w, Vector3(2.8, 1.0, 2.8), Vector3(0, 0.5, 0))
	Bake.merge(w, 190.0)
	return w

## A long feasting table with stools, food, and cups (the revelry before the fall).
static func feast(parent: Node3D, pos: Vector3, rot_y: float) -> Node3D:
	var f := _piece(parent, pos, rot_y)
	Props.box(f, Vector3(5.0, 0.12, 1.5), Vector3(0, 0.95, 0), Color("7a5a38"))
	for x in [-2.2, 2.2]:
		Props.box(f, Vector3(0.2, 0.95, 1.2), Vector3(x, 0.47, 0), Color("5a3f26"))
	for i in 5:
		for s in [-1, 1]:
			var st := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.28
			cm.bottom_radius = 0.28
			cm.height = 0.55
			cm.radial_segments = 8
			st.mesh = cm
			st.position = Vector3(-2.0 + i * 1.0, 0.27, s * 1.15)
			st.material_override = Props.mat(Color("6a4a2a"))
			f.add_child(st)
	var food := [Color("d63c28"), Color("e8c040"), Color("8a2f6a"), Color("6b9a2a"), Color("c85a1c")]
	for i in 12:
		var sm := SphereMesh.new()
		sm.radius = 0.15
		sm.height = 0.3
		sm.radial_segments = 8
		sm.rings = 4
		var m := MeshInstance3D.new()
		m.mesh = sm
		m.position = Vector3(-2.0 + i * 0.36, 1.12, (i % 3 - 1) * 0.35)
		m.material_override = Props.mat(food[i % food.size()], 0.5)
		f.add_child(m)
	Bake.merge(f, 190.0)
	return f

## Returns {"pieces": [Node3D...] in rising order, "houses": [Node3D...], "plaza": Vector3}.
static func build(parent: Node3D, c: Vector3, face: float, clear_pos := Vector3(1e6, 0, 1e6)) -> Dictionary:
	var root := Node3D.new()
	root.position = Vector3(c.x, 0, c.z)
	parent.add_child(root)
	var pieces: Array = []
	var houses: Array = []
	var base := Vector3(c.x, 0, c.z)
	# plaza and streets (the ground the town stands on)
	var plaza := _piece(parent, base)
	_disc(plaza, 9.5, 0.1, 0.05, Color("b09a6c"))
	pieces.append(plaza)
	var street_dirs: Array = []
	for k in 4:
		var a := face + k * PI * 0.5 + 0.4
		street_dirs.append(a)
		var st := _piece(parent, base + Vector3(cos(a), 0, sin(a)) * 24.0, -a + PI * 0.5)
		Props.box(st, Vector3(3.4, 0.08, 30.0), Vector3(0, 0.06, 0), Color("a58d5e"))
		pieces.append(st)
	pieces.append(well(parent, base))
	# houses line both sides of every street
	var n := 0
	for k in 4:
		var a: float = street_dirs[k]
		var dir := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-dir.z, 0, dir.x)
		for dist in [14.0, 21.0, 28.0]:
			for s in [-1, 1]:
				if (k + n) % 5 == 4:
					n += 1
					continue
				var p: Vector3 = base + dir * dist + side * (5.4 * s)
				if Terrain.height(p.x, p.z) < Terrain.WATER_LEVEL + 0.9 or Vector2(p.x - clear_pos.x, p.z - clear_pos.z).length() < 10.0:
					continue
				var hs := house(parent, p, atan2(-side.x * s, -side.z * s) + (0.1 if n % 2 == 0 else -0.1), n)
				pieces.append(hs)
				houses.append(hs)
				n += 1
	# stalls round the plaza
	var awn := [Color("b8402e"), Color("2e6ab8"), Color("d6a52a")]
	for i in 3:
		var a := face + 0.4 + PI * 0.25 + i * PI * 0.5 + (0.3 if i == 2 else 0.0)
		var p := base + Vector3(cos(a), 0, sin(a)) * 10.8
		if Vector2(p.x - clear_pos.x, p.z - clear_pos.z).length() < 8.0:
			continue
		pieces.append(stall(parent, p, -a + PI * 0.5, awn[i]))
	pieces.append(feast(parent, base + Vector3(cos(face + 0.4 + PI * 1.25), 0, sin(face + 0.4 + PI * 1.25)) * 6.0, face))
	# fire pits with cooking, and lanterns on posts
	for i in 2:
		var a2 := face + 1.2 + i * PI
		var fp := _piece(parent, base + Vector3(cos(a2), 0, sin(a2)) * 4.6)
		_disc(fp, 0.9, 0.18, 0.09, Color("57524a"))
		Props.fire(fp, Vector3(0, 0.1, 0), 0.9, 2.0)
		pieces.append(fp)
	for i in 3:
		var a3 := face + 0.9 + i * 2.1
		var lp := _piece(parent, base + Vector3(cos(a3), 0, sin(a3)) * 8.0)
		Props.box(lp, Vector3(0.12, 3.2, 0.12), Vector3(0, 1.6, 0), Color("4a3622"))
		var lamp := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		lamp.mesh = sm
		lamp.position.y = 3.3
		lamp.material_override = Props.mat(Color(1.0, 0.75, 0.35), 0.3, 4.0)
		lp.add_child(lamp)
		var l := OmniLight3D.new()
		l.position.y = 3.3
		l.light_color = Color(1.0, 0.75, 0.4)
		l.light_energy = 1.4
		l.omni_range = 9.0
		lp.add_child(l)
		pieces.append(lp)
	# the city wall, with a gate at the end of each street, rising last
	var wall := Node3D.new()
	wall.position = Vector3(base.x, 0, base.z)
	parent.add_child(wall)
	Walls.ring(wall, Vector3.ZERO, 35.0, 6.0, Color("a8946e"), 4, true, [[clear_pos, 8.0]], face + 0.4)
	Walls.ring(wall, Vector3.ZERO, 44.0, 3.8, Color("96825f"), 4, true, [[clear_pos, 8.0]], face + 0.4)          # the outer wall
	pieces.append(wall)
	root.queue_free()
	return {"pieces": pieces, "houses": houses, "plaza": base}
