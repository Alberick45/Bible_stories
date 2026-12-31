extends RefCounted
## The garden of Eden and the gardens of heaven: groves of blossom and fruit trees with flowering bushes and drifts of
## flowers beneath them. Each grove is one node that draws each colour once (a MultiMesh), so hundreds of blooms stay cheap.

const Terrain := preload("res://scripts/terrain.gd")

const BLOSSOM: Array[String] = ["ffc4dc", "fff4f8", "d9b8ff", "ffd9a0"]
const LEAVES: Array[String] = ["3f9a3a", "59b544", "7acb52", "2f8540"]
const FRUIT: Array[String] = ["e0312a", "ffb020", "8a3ac0", "ffe14a"]
const PETALS: Array[String] = ["ffffff", "ff8fc0", "ffd23c", "b48cff", "ff6a5a", "7ac4ff"]

static var _paint: StandardMaterial3D
static var _ball: SphereMesh
static var _bud: SphereMesh
static var _trunk: CylinderMesh

## One material for everything: each instance carries its own colour.
static func _mat() -> StandardMaterial3D:
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.vertex_color_use_as_albedo = true
		_paint.vertex_color_is_srgb = true
		_paint.roughness = 0.75
		_paint.emission_enabled = true          # a soft lift, so blossom stays bright in its own shade
		_paint.emission = Color(1, 1, 1)
		_paint.emission_energy_multiplier = 0.03
	return _paint

static func _meshes() -> void:
	if _ball != null:
		return
	_ball = SphereMesh.new()
	_ball.radius = 1.0
	_ball.height = 2.0
	_ball.radial_segments = 12
	_ball.rings = 6
	_bud = SphereMesh.new()
	_bud.radius = 1.0
	_bud.height = 2.0
	_bud.radial_segments = 6
	_bud.rings = 3
	_trunk = CylinderMesh.new()
	_trunk.top_radius = 0.55
	_trunk.bottom_radius = 1.0
	_trunk.height = 1.0
	_trunk.radial_segments = 8
	_trunk.rings = 1

## `parts` gathers, for each shape, the placements and their colours.
static func _put(parts: Dictionary, shape: String, hex: String, at: Vector3, size: Vector3) -> void:
	if not parts.has(shape):
		parts[shape] = [[] as Array[Transform3D], PackedColorArray()]
	(parts[shape][0] as Array[Transform3D]).append(Transform3D(Basis().scaled(size), at))
	var colours: PackedColorArray = parts[shape][1]
	colours.append(Color(hex))
	parts[shape][1] = colours

static func _emit(grove: Node3D, parts: Dictionary) -> void:
	for shape: String in parts:
		var list: Array[Transform3D] = parts[shape][0]
		var colours: PackedColorArray = parts[shape][1]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _ball if shape == "ball" else (_bud if shape == "bud" else _trunk)
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
			mm.set_instance_color(i, colours[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _mat()
		if shape == "bud":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grove.add_child(mi)

## `kind`: 0 blossom tree, 1 fruit tree, 2 tree of life (bright, with jewel-like shining fruit).
static func _tree(grove: Node3D, parts: Dictionary, at: Vector3, kind: int, size: float, rng: RandomNumberGenerator) -> void:
	var bark := "b8894a" if kind == 2 else "6b4a30"
	_put(parts, "trunk", bark, at + Vector3(0, 1.4, 0) * size, Vector3(0.3, 2.8, 0.3) * size)
	var crown: String = BLOSSOM[rng.randi() % BLOSSOM.size()] if kind == 0 else LEAVES[rng.randi() % LEAVES.size()]
	_put(parts, "ball", crown, at + Vector3(0, 3.9, 0) * size, Vector3(1.5, 1.2, 1.5) * size)
	for k in 6:
		var a := TAU * k / 6.0 + rng.randf()
		_put(parts, "ball", crown, at + Vector3(cos(a) * 1.35, rng.randf_range(2.9, 3.7), sin(a) * 1.35) * size, Vector3(1.0, 0.8, 1.0) * size)
	var dot: String = PETALS[rng.randi() % PETALS.size()] if kind == 0 else FRUIT[rng.randi() % FRUIT.size()]
	for k in 18:
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 0.8), rng.randf_range(-1, 1)).normalized()
		var on := Vector3(0, 3.4, 0) + dir * Vector3(2.35, 1.5, 2.35)
		_put(parts, "bud", dot, at + on * size, Vector3.ONE * (0.11 if kind == 0 else 0.16) * size)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.3 * size
	shape.height = 2.8 * size
	cs.shape = shape
	body.position = at + Vector3(0, 1.4, 0) * size
	body.add_child(cs)
	grove.add_child(body)

## A round flowering bush.
static func _bush(parts: Dictionary, at: Vector3, rng: RandomNumberGenerator) -> void:
	var r := rng.randf_range(0.45, 0.8)
	_put(parts, "ball", LEAVES[rng.randi() % LEAVES.size()], at + Vector3(0, r * 0.55, 0), Vector3(r, r * 0.75, r))
	var bloom: String = PETALS[rng.randi() % PETALS.size()]
	for k in 9:
		var a := rng.randf() * TAU
		var up := rng.randf_range(0.2, 1.0)
		var side := sqrt(1.0 - up * up) * r
		_put(parts, "bud", bloom, at + Vector3(cos(a) * side, r * 0.55 + up * r * 0.72, sin(a) * side), Vector3.ONE * 0.09)

## A drift of small flowers of one or two colours, following the ground.
static func _drift(parts: Dictionary, grove_at: Vector3, centre: Vector3, count: int, rng: RandomNumberGenerator) -> void:
	var first := rng.randi() % PETALS.size()
	for k in count:
		var off := Vector3(rng.randf_range(-3.2, 3.2), 0, rng.randf_range(-3.2, 3.2))
		var at := centre + off
		at.y = Terrain.height(grove_at.x + at.x, grove_at.z + at.z) - grove_at.y
		var tall := rng.randf_range(0.18, 0.42)
		_put(parts, "trunk", "4a9a38", at + Vector3(0, tall * 0.5, 0), Vector3(0.025, tall, 0.025))
		_put(parts, "bud", PETALS[(first + (k % 5) / 4) % PETALS.size()], at + Vector3(0, tall + 0.05, 0), Vector3(0.11, 0.07, 0.11))

static func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, Terrain.height(x, z), z)

static func _fits(p: Vector3, wet: bool) -> bool:
	return (not wet or p.y > Terrain.WATER_LEVEL + 0.7) and Terrain.normal_at(p.x, p.z).y >= 0.85 and not Terrain.in_pit(p.x, p.z)

## One grove: a few trees, bushes about their feet and flowers between. `kinds` are the sorts of tree it may hold.
static func _grove(root: Node3D, at: Vector3, kinds: Array[int], rng: RandomNumberGenerator, wet: bool) -> void:
	var grove := Node3D.new()
	grove.position = at
	root.add_child(grove)
	var parts := {}
	var kind: int = kinds[rng.randi() % kinds.size()]
	var trees := rng.randi_range(2, 3)
	for i in trees:
		var a := TAU * i / trees + rng.randf()
		var p := _ground(at.x + cos(a) * 3.0, at.z + sin(a) * 3.0)
		if _fits(p, wet):
			_tree(grove, parts, p - at, kind, rng.randf_range(0.85, 1.35), rng)
	for i in 4:
		var a := rng.randf() * TAU
		var r := rng.randf_range(1.0, 5.0)
		var p := _ground(at.x + cos(a) * r, at.z + sin(a) * r)
		if _fits(p, wet):
			_bush(parts, p - at, rng)
	_drift(parts, at, Vector3.ZERO, 34, rng)
	_emit(grove, parts)

## Eden: "every tree that is pleasant to the sight, and good for food" (Genesis 2:9). Added among the chapter's trees, so
## the story of creation can make them grow with the rest.
static func eden(root: Node3D, seed_i: int) -> void:
	_meshes()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var placed: Array[Vector3] = []
	var tries := 0
	while placed.size() < 34 and tries < 400:
		tries += 1
		var a := rng.randf() * TAU
		var r := rng.randf_range(13.0, 75.0)
		var p := _ground(cos(a) * r, sin(a) * r)
		if not _fits(p, true) or placed.any(func(q: Vector3) -> bool: return Vector2(p.x - q.x, p.z - q.z).length() < 11.0):
			continue
		placed.append(p)
		_grove(root, p, [0, 0, 1], rng, true)
	# flowers right where the story begins
	var near := Node3D.new()
	root.add_child(near)
	var parts := {}
	for i in 14:
		var a := TAU * i / 14.0
		var p := _ground(cos(a) * (7.0 + (i % 3) * 2.0), sin(a) * (7.0 + (i % 3) * 2.0))
		if _fits(p, true):
			_bush(parts, p, rng) if i % 2 == 0 else _drift(parts, Vector3.ZERO, p, 20, rng)
	_emit(near, parts)

## Heaven: trees of life and gardens all over the land, standing back from everything in `keep` (each [from, to, width]).
static func heaven(holder: Node3D, keep: Array, seed_i: int) -> void:
	_meshes()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var root := Node3D.new()
	holder.add_child(root)
	var placed: Array[Vector3] = []
	var tries := 0
	while placed.size() < 46 and tries < 900:
		tries += 1
		var x := rng.randf_range(-75.0, 75.0)
		var z := rng.randf_range(-90.0, 55.0)
		var p := _ground(x, z)
		var here := Vector2(x, z)
		var blocked := keep.any(func(k: Array) -> bool: return Geometry2D.get_closest_point_to_segment(here, k[0], k[1]).distance_to(here) < float(k[2]) + 5.0)
		if blocked or placed.any(func(q: Vector3) -> bool: return Vector2(x - q.x, z - q.z).length() < 11.0):
			continue
		placed.append(p)
		_grove(root, p, [2, 2, 0, 1], rng, false)
	_meadows(root, keep, rng)

## Open ground between the groves: drifts of flowers and low bushes, one node for each quarter of the land.
static func _meadows(root: Node3D, keep: Array, rng: RandomNumberGenerator) -> void:
	for quarter: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var meadow := Node3D.new()
		root.add_child(meadow)
		var parts := {}
		for i in 55:
			var here := Vector2(quarter.x * rng.randf_range(2.0, 68.0), -15.0 + quarter.y * rng.randf_range(0.0, 68.0))
			if keep.any(func(k: Array) -> bool: return Geometry2D.get_closest_point_to_segment(here, k[0], k[1]).distance_to(here) < float(k[2])):
				continue
			var at := _ground(here.x, here.y)
			if i % 6 == 0:
				_bush(parts, at, rng)
			else:
				_drift(parts, Vector3.ZERO, at, 18, rng)
		_emit(meadow, parts)
