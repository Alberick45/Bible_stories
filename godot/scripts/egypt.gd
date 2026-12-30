extends RefCounted
## Egypt, built from primitives for the Joseph chapters (Genesis 39-50): pyramids, a pillared palace with a throne, a prison yard,
## mud-brick houses, granaries, a vine, a golden cup. Everything is static; callers decide where it goes (see Props.flat).

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

const SAND := Color("d8c49a")
const STONE := Color("cbb88e")
const MUD := Color("b99768")
const GOLD := Color("e0b43a")
const BLUE := Color("2f6fa8")
const RED := Color("a8402e")

const Walls := preload("res://scripts/walls.gd")
const Bake := preload("res://scripts/bake.gd")

static func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, Terrain.height(p.x, p.z), p.z)

static func _root(parent: Node3D, pos: Vector3, rot_y: float = 0.0) -> Node3D:
	var n := Node3D.new()
	n.position = _ground(pos)
	n.rotation.y = rot_y
	parent.add_child(n)
	return n

static func _cyl(parent: Node3D, top: float, bottom: float, h: float, pos: Vector3, col: Color, sides: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top
	cm.bottom_radius = bottom
	cm.height = h
	cm.radial_segments = sides
	mi.mesh = cm
	mi.position = pos
	mi.material_override = Props.mat(col, 0.9)
	parent.add_child(mi)
	return mi

## A true four-sided pyramid whose base is `size` metres across.
static func pyramid(parent: Node3D, pos: Vector3, size: float, col: Color = STONE) -> Node3D:
	var n := _root(parent, pos, PI * 0.25)
	var h: float = size * 0.62
	_cyl(n, 0.0, size * 0.7071, h, Vector3(0, h * 0.5 - 0.5, 0), col, 4)
	return n

static func obelisk(parent: Node3D, pos: Vector3, h: float = 9.0) -> Node3D:
	var n := _root(parent, pos)
	Props.box(n, Vector3(1.6, 0.6, 1.6), Vector3(0, 0.3, 0), STONE.darkened(0.1))
	_cyl(n, 0.35, 0.65, h, Vector3(0, h * 0.5 + 0.6, 0), SAND.darkened(0.05), 4)
	_cyl(n, 0.0, 0.35, 0.9, Vector3(0, h + 1.05, 0), GOLD, 4)
	Props.solid(n, Vector3(1.4, h, 1.4), Vector3(0, h * 0.5, 0))
	return n

static func mudhouse(parent: Node3D, pos: Vector3, rot_y: float, seed_i: int) -> Node3D:
	var n := _root(parent, pos, rot_y)
	var w: float = 4.4 + (seed_i % 3) * 0.7
	var d: float = 4.0 + (seed_i % 2) * 0.9
	var h: float = 3.0 + (seed_i % 3) * 0.3
	Props.box(n, Vector3(w, h, d), Vector3(0, h * 0.5 - 0.3, 0), MUD.lightened(0.05 * (seed_i % 3)))
	Props.box(n, Vector3(w + 0.3, 0.25, d + 0.3), Vector3(0, h - 0.2, 0), MUD.darkened(0.12))    # flat parapet
	Props.box(n, Vector3(1.0, 2.0, 0.12), Vector3(0, 0.7, d * 0.5 + 0.02), Color("3a2616"))
	Props.box(n, Vector3(0.6, 0.5, 0.1), Vector3(w * 0.3, 1.9, d * 0.5 + 0.02), Color("2a1a0c"))
	if seed_i % 2 == 0:
		Props.box(n, Vector3(1.6, 0.9, 1.4), Vector3(-w * 0.25, h + 0.3, 0), MUD.darkened(0.05))   # a room on the roof
	Props.solid(n, Vector3(w, h, d), Vector3(0, h * 0.5 - 0.3, 0))
	return n

## A beehive granary of baked mud, with a hatch near the top.
static func granary(parent: Node3D, pos: Vector3, size: float = 1.0) -> Node3D:
	var n := _root(parent, pos)
	_cyl(n, 1.2 * size, 2.4 * size, 3.4 * size, Vector3(0, 1.5 * size, 0), MUD.lightened(0.08), 14)
	_cyl(n, 0.0, 1.35 * size, 1.5 * size, Vector3(0, 4.0 * size, 0), MUD.darkened(0.04), 14)
	Props.box(n, Vector3(0.6 * size, 0.6 * size, 0.2), Vector3(0, 3.5 * size, 1.3 * size), Color("3a2616"))
	Props.solid(n, Vector3(4.2 * size, 4.0 * size, 4.2 * size), Vector3(0, 1.7 * size, 0))
	return n

static func grain_heap(parent: Node3D, pos: Vector3, size: float = 1.0) -> Node3D:
	var n := _root(parent, pos)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.9 * size
	sm.height = 1.1 * size
	mi.mesh = sm
	mi.position.y = 0.2
	mi.material_override = Props.mat(Color("d4ae48"), 0.9)
	n.add_child(mi)
	return n

## The pillared hall of Pharaoh. Returns {"throne": Vector3 (where Pharaoh sits), "door": Vector3 (the entrance, outside), "hall": Vector3 (floor in front of the throne)}.
## The hall opens towards +z (local) once rotated by `face`.
static func palace(parent: Node3D, pos: Vector3, face: float = 0.0) -> Dictionary:
	var n := _root(parent, pos, face)
	Props.box(n, Vector3(26.0, 1.2, 20.0), Vector3(0, -0.55, 0), STONE)                    # floor, flush with the ground so people can stand on the terrain height
	Props.box(n, Vector3(24.0, 7.0, 1.0), Vector3(0, 4.0, -9.0), SAND)                     # back wall
	Props.box(n, Vector3(24.0, 0.9, 1.1), Vector3(0, 6.5, -9.0), BLUE)                     # painted frieze
	Props.box(n, Vector3(24.0, 0.35, 1.1), Vector3(0, 5.7, -9.0), RED)
	for s in [-1, 1]:
		Props.box(n, Vector3(1.0, 7.0, 18.0), Vector3(12.0 * s, 4.0, 0.0), SAND)           # side walls
	Props.box(n, Vector3(26.0, 0.8, 20.0), Vector3(0, 8.2, 0), STONE.darkened(0.08))       # roof slab
	for i in 5:
		for s in [-1, 1]:
			var cx: float = -8.0 + i * 4.0
			var cz: float = 8.5 if s == 1 else -4.0
			_cyl(n, 0.55, 0.65, 7.2, Vector3(cx, 4.2, cz), SAND.lightened(0.08), 10)
			Props.box(n, Vector3(1.5, 0.4, 1.5), Vector3(cx, 7.8, cz), STONE)               # capital
			Props.box(n, Vector3(1.3, 0.3, 1.3), Vector3(cx, 0.25, cz), STONE)              # base
			Props.solid(n, Vector3(1.2, 7.0, 1.2), Vector3(cx, 4.2, cz))
	Props.box(n, Vector3(5.0, 0.12, 4.0), Vector3(0, 0.1, -6.5), BLUE.darkened(0.1))      # dais
	Props.box(n, Vector3(2.4, 3.4, 0.4), Vector3(0, 1.8, -8.2), GOLD)                      # throne back
	for s in [-1, 1]:
		Props.box(n, Vector3(0.3, 2.2, 0.5), Vector3(1.3 * s, 1.1, -8.0), GOLD.darkened(0.15))
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.78, 0.45)
		lamp.light_energy = 1.4
		lamp.omni_range = 11.0
		lamp.position = Vector3(6.5 * s, 3.0, -6.0)
		n.add_child(lamp)
		Props.box(n, Vector3(0.7, 1.4, 0.7), Vector3(6.5 * s, 1.6, -6.0), GOLD.darkened(0.2))
	# the outer courtyard wall: battlements, corner towers, and a wide gate before the door
	var court := Node3D.new()
	n.add_child(court)
	var stone := Color("c3a873")
	for x in [-18.0, 18.0]:
		for i in 11:
			var z := -14.0 + i * 3.4
			Walls.block(court, Vector3(1.2, 6.0, 3.5), Vector3(x, 1.8, z), 0.0, stone)
			Walls.block(court, Vector3(1.3, 0.7, 1.4), Vector3(x, 5.1, z), 0.0, stone, false)
	for i in 11:
		var x := -17.0 + i * 3.4
		Walls.block(court, Vector3(3.5, 6.0, 1.2), Vector3(x, 1.8, -15.5), 0.0, stone)
		if absf(x) > 5.0:
			Walls.block(court, Vector3(3.5, 6.0, 1.2), Vector3(x, 1.8, 21.0), 0.0, stone)
			Walls.block(court, Vector3(1.4, 0.7, 1.3), Vector3(x, 5.1, 21.0), 0.0, stone, false)
	for x in [-18.0, -6.0, 6.0, 18.0]:
		Walls.block(court, Vector3(3.0, 9.0, 3.0), Vector3(x, 3.0, 21.0), 0.0, stone.darkened(0.06))
	Walls.block(court, Vector3(10.0, 1.2, 1.6), Vector3(0, 6.6, 21.0), 0.0, stone.darkened(0.12), false)
	Bake.merge(court, 280.0)
	Props.solid(n, Vector3(26.0, 1.2, 20.0), Vector3(0, -0.55, 0))
	Props.solid(n, Vector3(24.0, 7.0, 1.0), Vector3(0, 4.0, -9.0))
	for s in [-1, 1]:
		Props.solid(n, Vector3(1.0, 7.0, 18.0), Vector3(12.0 * s, 4.0, 0.0))
	return {"throne": n.to_global(Vector3(0, 0.1, -6.5)), "door": n.to_global(Vector3(0, 0, 14.0)), "hall": n.to_global(Vector3(0, 0.1, 1.0)), "root": n}

## A walled prison yard with a gate and four cells. Returns {"gate": Vector3, "yard": Vector3, "cells": Array[Vector3]}.
static func prison(parent: Node3D, pos: Vector3, face: float = 0.0) -> Dictionary:
	var n := _root(parent, pos, face)
	var wall := STONE.darkened(0.2)
	Props.box(n, Vector3(16.0, 4.0, 1.0), Vector3(0, 1.7, -6.0), wall)
	Props.box(n, Vector3(1.0, 4.0, 12.0), Vector3(-8.0, 1.7, 0), wall)
	Props.box(n, Vector3(1.0, 4.0, 12.0), Vector3(8.0, 1.7, 0), wall)
	Props.box(n, Vector3(6.0, 4.0, 1.0), Vector3(-5.0, 1.7, 6.0), wall)
	Props.box(n, Vector3(6.0, 4.0, 1.0), Vector3(5.0, 1.7, 6.0), wall)
	Props.box(n, Vector3(4.0, 1.0, 1.0), Vector3(0, 3.2, 6.0), wall)                         # lintel over the gate
	Props.solid(n, Vector3(16.0, 4.0, 1.0), Vector3(0, 1.7, -6.0))
	Props.solid(n, Vector3(1.0, 4.0, 12.0), Vector3(-8.0, 1.7, 0))
	Props.solid(n, Vector3(1.0, 4.0, 12.0), Vector3(8.0, 1.7, 0))
	Props.solid(n, Vector3(6.0, 4.0, 1.0), Vector3(-5.0, 1.7, 6.0))
	Props.solid(n, Vector3(6.0, 4.0, 1.0), Vector3(5.0, 1.7, 6.0))
	var cells: Array = []
	for i in 4:
		var cx: float = -5.4 + i * 3.6
		Props.box(n, Vector3(3.0, 2.6, 2.4), Vector3(cx, 0.9, -4.6), wall.lightened(0.1))
		Props.box(n, Vector3(1.0, 1.7, 0.12), Vector3(cx, 0.6, -3.38), Color("2a2118"))       # the cell door
		for b in 4:
			Props.box(n, Vector3(0.06, 0.9, 0.06), Vector3(cx - 0.3 + b * 0.2, 1.7, -3.38), Color("3a352e"))
		Props.solid(n, Vector3(3.0, 2.6, 2.4), Vector3(cx, 0.9, -4.6))
		cells.append(n.to_global(Vector3(cx, 0, -2.4)))
	return {"gate": n.to_global(Vector3(0, 0, 8.0)), "yard": n.to_global(Vector3(0, 0, 1.0)), "cells": cells, "root": n}

## A trellised vine hung with grapes (the butler's dream). Returns the node.
static func vine(parent: Node3D, pos: Vector3, face: float = 0.0) -> Node3D:
	var n := _root(parent, pos, face)
	for s in [-1, 0, 1]:
		_cyl(n, 0.12, 0.16, 3.0, Vector3(1.6 * s, 1.5, 0), Color("5a3f28"), 6)
		for k in 5:
			var leaf := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.5
			sm.height = 0.5
			leaf.mesh = sm
			leaf.position = Vector3(1.6 * s + sin(k * 2.3) * 0.5, 1.6 + k * 0.35, cos(k * 1.7) * 0.4)
			leaf.material_override = Props.mat(Color("3f7a2c"), 0.9)
			n.add_child(leaf)
	Props.box(n, Vector3(4.4, 0.12, 0.12), Vector3(0, 3.0, 0), Color("5a3f28"))
	return n

static func grapes(parent: Node3D, pos: Vector3) -> Node3D:
	var n := _root(parent, pos)
	for k in 9:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.12
		sm.height = 0.24
		mi.mesh = sm
		mi.position = Vector3(sin(k * 2.1) * 0.15, 0.2 - (k / 3) * 0.17, cos(k * 2.1) * 0.15)
		mi.material_override = Props.mat(Color("5a2a7a"), 0.5, 0.2)
		n.add_child(mi)
	return n

## The silver cup of Joseph.
static func cup(parent: Node3D, pos: Vector3, silver: bool = true) -> Node3D:
	var n := _root(parent, pos)
	var col := Color("d8dde6") if silver else GOLD
	_cyl(n, 0.22, 0.12, 0.3, Vector3(0, 0.3, 0), col, 14)
	_cyl(n, 0.05, 0.05, 0.15, Vector3(0, 0.1, 0), col, 8)
	_cyl(n, 0.16, 0.16, 0.04, Vector3(0, 0.02, 0), col, 14)
	for mi in n.get_children():
		(mi as MeshInstance3D).material_override = Props.mat(col, 0.25, 0.25)
	return n

## Houses, palms and a little street: a town of Egypt. Returns the houses.
static func town(parent: Node3D, c: Vector3, seed_i: int, count: int = 8, radius: float = 22.0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var out: Array = []
	for i in count:
		var a: float = i * TAU / count + rng.randf_range(-0.2, 0.2)
		var r: float = radius * rng.randf_range(0.6, 1.0)
		var p: Vector3 = c + Vector3(cos(a) * r, 0, sin(a) * r)
		if Terrain.height(p.x, p.z) < Terrain.WATER_LEVEL + 1.2:
			continue
		out.append(mudhouse(parent, p, -a + PI * 0.5 + PI, i))
	return out

## A whole Egyptian setting in one call: pyramids on the horizon, a ring of mud-brick houses and the governor's palace.
## Returns {"palace": the palace dictionary (throne / door / hall), "centre": Vector3, "gate": Vector3 (on the road outside the town), "houses": Array}.
static func city(parent: Node3D, taken: Array, cx: float, cz: float, seed_i: int) -> Dictionary:
	var c: Vector3 = Props.flat(taken, cx, cz, 50.0, 46.0)
	var pal: Dictionary = palace(parent, c, 0.0)
	var houses: Array = town(parent, c, seed_i, 10, 34.0)
	obelisk(parent, c + Vector3(-9.0, 0, 22.0), 10.0)
	obelisk(parent, c + Vector3(9.0, 0, 22.0), 10.0)
	if seed_i >= 0:
		pyramid(parent, Vector3(-175.0, 0, -190.0), 120.0)
		pyramid(parent, Vector3(-95.0, 0, -205.0), 70.0)
	return {"palace": pal, "centre": c, "gate": _ground(c + Vector3(0, 0, 46.0)), "houses": houses}

## A grain sack: a fat burlap body with a tied neck, so it reads as a sack and not a box. `size` 1.0 is about 0.8 m tall.
static func sack(parent: Node3D, pos: Vector3, size: float = 1.0, col: Color = Color("b79b62")) -> Node3D:
	var n: Node3D = _root(parent, pos)
	var body := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36 * size
	sm.height = 0.62 * size
	body.mesh = sm
	body.position.y = 0.3 * size
	body.scale = Vector3(1.0, 1.0, 0.8)
	body.material_override = Props.mat(col, 1.0)
	n.add_child(body)
	var neck := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14 * size
	cm.bottom_radius = 0.09 * size
	cm.height = 0.22 * size
	neck.mesh = cm
	neck.position.y = 0.66 * size
	neck.material_override = Props.mat(col.darkened(0.12), 1.0)
	n.add_child(neck)
	var tie := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.07 * size
	tm.outer_radius = 0.1 * size
	tie.mesh = tm
	tie.position.y = 0.6 * size
	tie.material_override = Props.mat(Color("5a3f22"), 1.0)
	n.add_child(tie)
	return n

## Food on the ground or a table: bread, fruit, a roast leg and corn. Uses the real food models and falls back to coloured blocks.
static func food(parent: Node3D, pos: Vector3, scale_f: float = 1.0) -> Node3D:
	var n: Node3D = _root(parent, pos)
	var items: Array = [["Bread", Vector3(-0.35, 0, 0), 0.22, Color("c98f4a")], ["Apple", Vector3(0.05, 0, 0.18), 0.12, Color("b53a2a")],
		["ChickenLeg", Vector3(0.38, 0, -0.05), 0.2, Color("b8742e")], ["Corn_Harvested", Vector3(-0.05, 0, -0.3), 0.2, Color("e0c050")]]
	for it in items:
		var ip: Vector3 = it[1] * scale_f
		var m: Node3D = null
		if Models.has(String(it[0])):
			m = Models.spawn(n, String(it[0]), ip, float(it[2]) * scale_f, 0.0)
		if m == null:
			Props.box(n, Vector3.ONE * float(it[2]) * scale_f, ip + Vector3(0, float(it[2]) * 0.5 * scale_f, 0), it[3])
	return n
