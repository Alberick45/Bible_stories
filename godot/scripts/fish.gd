extends Node3D
## Lake life: fish that swim just under the surface and leap out of the water with a splash ring.

const Terrain := preload("res://scripts/terrain.gd")

var water: Node3D
var fishes: Array = []
var _spots: Array = []
var _rng := RandomNumberGenerator.new()
var _leap_timer := 1.5
var _t := 0.0
var max_r := 125.0            # how far from the spawn point fish may swim (seas and rivers are far out)

func setup(water_node: Node3D, count: int, seed_val: int) -> void:
	water = water_node
	_rng.seed = seed_val
	for i in 500:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(8.0, 110.0)
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if Terrain.height(p.x, p.z) < Terrain.WATER_LEVEL - 1.0:
			_spots.append(p)
	_spots.sort_custom(func(x, y): return x.length() < y.length())
	_spots = _spots.slice(0, 60)  # the lakes closest to the spawn point
	if _spots.is_empty():
		return
	var pal := [Color("b8c6d8"), Color("e0a050"), Color("8fb8a0"), Color("c8d0d8")]
	for i in count:
		var f := _make_fish(pal[i % pal.size()])
		add_child(f)
		var s: Vector3 = _spots[_rng.randi() % _spots.size()]
		f.position = Vector3(s.x, 0, s.z)
		fishes.append({"n": f, "heading": _rng.randf() * TAU, "speed": _rng.randf_range(0.8, 1.6), "leap": -1.0, "from": Vector3.ZERO, "to": Vector3.ZERO, "ph": _rng.randf() * TAU})

## More fish for a sea, river or stream cut into the terrain: `spots` are points over deep water; `size` scales the fish.
func add_life(spots: Array, count: int, size: float, seed_val: int) -> void:
	if spots.is_empty():
		return
	_rng.seed = seed_val
	var pal := [Color("b8c6d8"), Color("e0a050"), Color("8fb8a0"), Color("c8d0d8"), Color("6a8ab0")]
	for i in count:
		var f := _make_fish(pal[i % pal.size()])
		f.scale = Vector3.ONE * 2.2 * size * _rng.randf_range(0.8, 1.4)
		add_child(f)
		var s: Vector3 = spots[_rng.randi() % spots.size()]
		f.position = Vector3(s.x, 0, s.z)
		fishes.append({"n": f, "heading": _rng.randf() * TAU, "speed": _rng.randf_range(0.8, 1.8), "leap": -1.0, "from": Vector3.ZERO, "to": Vector3.ZERO, "ph": _rng.randf() * TAU})

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.5
	m.roughness = 0.3
	return m

func _make_fish(col: Color) -> Node3D:
	var f := Node3D.new()
	var body := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	sm.radial_segments = 12
	sm.rings = 6
	body.mesh = sm
	body.scale = Vector3(0.55, 0.8, 1.9)
	body.material_override = _mat(col)
	f.add_child(body)
	var back := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.02, 0.1, 0.18)
	back.mesh = bm
	back.position = Vector3(0, 0.15, -0.02)
	back.material_override = _mat(col.darkened(0.3))
	f.add_child(back)
	var tail := Node3D.new()
	tail.name = "Tail"
	tail.position = Vector3(0, 0, -0.3)
	var tm := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.02, 0.2, 0.14)
	tm.mesh = tb
	tm.position = Vector3(0, 0, -0.06)
	tm.material_override = _mat(col.darkened(0.15))
	tail.add_child(tm)
	f.add_child(tail)
	f.scale = Vector3.ONE * 2.2
	return f

func _process(delta: float) -> void:
	if not visible or fishes.is_empty():
		return
	_t += delta
	var surface: float = water.position.y
	_leap_timer -= delta
	if _leap_timer <= 0.0:
		_leap_timer = _rng.randf_range(0.8, 2.6)
		var f: Dictionary = fishes[_rng.randi() % fishes.size()]
		if f["leap"] < 0.0:
			f["leap"] = 0.0
			f["from"] = f["n"].position
			var dir := Vector3(sin(f["heading"]), 0, cos(f["heading"]))
			f["to"] = f["from"] + dir * 3.2
			_splash(Vector3(f["from"].x, surface, f["from"].z))
	for f in fishes:
		var n: Node3D = f["n"]
		var tail := n.get_node("Tail") as Node3D
		if f["leap"] >= 0.0:
			f["leap"] += delta / 1.15
			var s: float = f["leap"]
			if s >= 1.0:
				f["leap"] = -1.0
				_splash(Vector3(n.position.x, surface, n.position.z))
				n.rotation.x = 0.0
				continue
			var p: Vector3 = (f["from"] as Vector3).lerp(f["to"], s)
			p.y = surface + 1.5 * 4.0 * s * (1.0 - s) - 0.1
			n.position = p
			n.rotation = Vector3(lerp(-0.9, 0.9, s), f["heading"], 0)
			tail.rotation.y = sin(_t * 30.0) * 0.5
		else:
			var dir := Vector3(sin(f["heading"]), 0, cos(f["heading"]))
			var np: Vector3 = n.position + dir * f["speed"] * delta
			if Terrain.height(np.x, np.z) > Terrain.WATER_LEVEL - 0.6 or Vector2(np.x, np.z).length() > max_r:
				f["heading"] += PI * 0.8 + _rng.randf_range(-0.4, 0.4)
			else:
				n.position.x = np.x
				n.position.z = np.z
			n.position.y = surface + 0.02 + sin(_t * 1.3 + f["ph"]) * 0.03  # back breaks the surface so they can be seen
			n.rotation = Vector3(0, lerp_angle(n.rotation.y, f["heading"], clamp(delta * 3.0, 0.0, 1.0)), 0)
			tail.rotation.y = sin(_t * 9.0 + f["ph"]) * 0.45

func _splash(pos: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.14
	tm.outer_radius = 0.2
	tm.rings = 16
	tm.ring_segments = 6
	ring.mesh = tm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1, 1, 1, 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = m
	ring.scale = Vector3(1, 0.3, 1)
	add_child(ring)
	ring.global_position = pos + Vector3(0, 0.03, 0)
	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(7, 0.3, 7), 0.9)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, 0.9)
	tw.tween_callback(ring.queue_free)

