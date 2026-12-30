extends RefCounted
## A populated earth: villages scattered across the map (houses round a fire, haystacks, a few people), so the world fills up as
## the generations multiply. Used by Noah (before the flood), Babel, Abram, Moriah and Bethel.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const City := preload("res://scripts/city.gd")
const Walls := preload("res://scripts/walls.gd")
const Bake := preload("res://scripts/bake.gd")
const Roads := preload("res://scripts/roads.gd")
const Npc := preload("res://scripts/npc.gd")
const Multitude := preload("res://scripts/multitude.gd")

const FOLK := ["abel", "builder", "isaac", "eve", "cain", "nimrod", "eve"]

## Scatter `count` villages over dry, flat ground, at least `gap` metres from each other and from every point in `avoid`.
## Returns map pins [{pos, col, kind, label}].
static func villages(ch, count: int, seed_i: int, avoid: Array, names: Array, people_in := 3, avoid_r := 60.0, gap := 62.0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var taken: Array = []
	var out: Array = []
	var tries := 0
	while out.size() < count and tries < count * 40:
		tries += 1
		var cx := rng.randf_range(-225.0, 225.0)
		var cz := rng.randf_range(-225.0, 225.0)
		var bad := false
		for s in avoid:
			if Vector2(cx - s.x, cz - s.z).length() < avoid_r:
				bad = true
				break
		if bad:
			continue
		for s in taken:
			if Vector2(cx - s.x, cz - s.z).length() < gap:
				bad = true
				break
		if bad:
			continue
		var h: float = Terrain.height(cx, cz)
		if h < Terrain.WATER_LEVEL + 1.6:
			continue
		for o in [Vector2(11, 0), Vector2(-11, 0), Vector2(0, 11), Vector2(0, -11)]:
			var h2: float = Terrain.height(cx + o.x, cz + o.y)
			if absf(h2 - h) > 1.3 or h2 < Terrain.WATER_LEVEL + 1.0:
				bad = true
				break
		if bad:
			continue
		var site := Vector3(cx, h, cz)
		taken.append(site)
		var idx := out.size()
		village(ch, site, rng, idx, idx < people_in)
		var wall := Node3D.new()
		wall.position = Vector3(site.x, 0, site.z)
		ch.add_child(wall)          # a town wall with a gate on every side, one facing the middle of the land
		Walls.ring(wall, Vector3.ZERO, 22.5, 2.8, Color("b7a077"), 4, true, [], atan2(-site.z, -site.x))
		var inward := Vector3(-site.x, 0, -site.z).normalized()          # a road from the gate toward the middle of the land
		Roads.lay(ch, site + inward * 23.0, Vector3.ZERO, 3.2, avoid + [site], 31 + idx)
		out.append({"pos": site, "col": Color("c9985a"), "kind": "place", "label": names[idx % names.size()]})
	return out

## One village: houses facing a central fire, a well or two haystacks, and (optionally) a few villagers going about their day.
static func village(ch, site: Vector3, rng: RandomNumberGenerator, idx: int, with_people: bool) -> void:
	var n := 8 + rng.randi() % 5
	var streets := Node3D.new()          # all the houses together, so they can be drawn as one
	ch.add_child(streets)
	for k in n:
		var a := k * TAU / n + rng.randf_range(-0.2, 0.2)
		var r := (rng.randf_range(8.0, 11.0) if k % 2 == 0 else rng.randf_range(15.0, 19.0))      # an inner and an outer ring of houses
		var p := site + Vector3(cos(a) * r, 0, sin(a) * r)
		if Terrain.height(p.x, p.z) < Terrain.WATER_LEVEL + 0.9:
			continue
		City.house(streets, p, atan2(-cos(a), -sin(a)), idx * 7 + k)
	Bake.merge(streets, 190.0)
	Props.fire(ch, Vector3(site.x, Terrain.height(site.x, site.z), site.z), 0.9, 1.7)
	for k in 2:
		var hp := site + Vector3(rng.randf_range(-4, 4), 0, rng.randf_range(-4, 4)) + Vector3(5.0, 0, 5.0)
		var hay := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 1.2
		cm.height = 2.0
		cm.radial_segments = 8
		hay.mesh = cm
		hay.position = Vector3(hp.x, Terrain.height(hp.x, hp.z) + 1.0, hp.z)
		hay.material_override = Props.mat(Color("c9a64a"), 1.0)
		ch.add_child(hay)
	# the villagers: every village is lived in, not only the first few
	Multitude.spawn(ch, site, 9 + rng.randi() % 8, 15.0, 3.0, 900 + idx)
	if with_people:
		for k in 2:
			var pp := site + Vector3(rng.randf_range(-5, 5), 0, rng.randf_range(-5, 5))
			pp.y = Terrain.height(pp.x, pp.z)
			var npc: Node3D = Npc.spawn(ch, "res://assets/characters/%s.fbx" % FOLK[(idx * 2 + k) % FOLK.size()], pp)
			wander(npc, site)

static func wander(n: Node3D, home: Vector3) -> void:
	n.set_meta("home", home)
	n.arrived.connect(_wander_next.bind(n))
	_wander_next(n)

static func _wander_next(n: Node3D) -> void:
	if not is_instance_valid(n):
		return
	var home: Vector3 = n.get_meta("home")
	var p := home + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
	p.y = Terrain.height(p.x, p.z)
	n.walk_to(p, randf_range(1.0, 1.6))
