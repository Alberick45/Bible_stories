extends RefCounted
## Royal and heavenly buildings: a king's palace that stands open toward the camera, and the holy city of Revelation 21-22
## with its street of gold, river of life and trees of life. Meshes that share a material are baked together.

const Props := preload("res://scripts/props.gd")
const Bake := preload("res://scripts/bake.gd")

const JEWELS: Array[String] = ["4a8a5a", "2f5fc0", "c9d6e8", "2fb07a", "c97a4a", "b83a4a", "e8d85a", "7ad0c8", "e8a83a", "8ac85a", "7a5ac8", "a860c0"]

static var _mats: Dictionary = {}

static func _m(hex: String, rough := 0.8, glow := 0.0, metal := 0.0) -> StandardMaterial3D:
	var key := "%s %.2f %.2f %.2f" % [hex, rough, glow, metal]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(hex)
		m.roughness = rough
		m.metallic = metal
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = Color(hex)
			m.emission_energy_multiplier = glow
		_mats[key] = m
	return _mats[key]

static func _gold() -> StandardMaterial3D:
	return _m("e2a92e", 0.25, 0.05, 0.75)

static func _box(n: Node3D, size: Vector3, at: Vector3, m: Material, turn := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := Props._part(n, mesh, at, m)
	mi.rotation.y = turn
	return mi

static func _round(n: Node3D, top: float, bottom: float, high: float, at: Vector3, m: Material, sides := 16) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = high
	mesh.radial_segments = sides
	mesh.rings = 1
	return Props._part(n, mesh, at, m)

static func _dome(n: Node3D, r: float, at: Vector3, m: Material) -> void:
	var half := SphereMesh.new()
	half.radius = r
	half.height = r
	half.is_hemisphere = true
	half.radial_segments = 18
	half.rings = 6
	Props._part(n, half, at, m)
	_round(n, 0.02, 0.1, r * 0.7, at + Vector3(0, r * 1.25, 0), m, 8)

static func _column(n: Node3D, at: Vector3, high: float, stone: Material) -> void:
	_box(n, Vector3(1.0, 0.3, 1.0), at + Vector3(0, 0.27, 0), _gold())
	_round(n, 0.3, 0.38, high, at + Vector3(0, 0.4 + high * 0.5, 0), stone, 14)
	_round(n, 0.5, 0.3, 0.45, at + Vector3(0, high + 0.6, 0), _gold(), 14)
	_box(n, Vector3(1.0, 0.2, 1.0), at + Vector3(0, high + 0.92, 0), _gold())

static func _lamp(n: Node3D, at: Vector3, light := true) -> void:
	_round(n, 0.07, 0.22, 1.7, at + Vector3(0, 0.95, 0), _gold(), 8)
	_round(n, 0.34, 0.14, 0.22, at + Vector3(0, 1.9, 0), _gold(), 10)
	Props._blob(n, at + Vector3(0, 2.18, 0), Vector3(0.14, 0.26, 0.14), _m("ffb852", 0.4, 2.6))
	if light:
		var flame := OmniLight3D.new()
		flame.light_color = Color(1.0, 0.76, 0.46)
		flame.light_energy = 1.3
		flame.omni_range = 8.0
		flame.position = at + Vector3(0, 2.5, 0)
		n.add_child(flame)

## A king's house: marble floor, red carpet, two rows of columns, a throne on steps under a canopy, an upper storey and
## golden domes. The front is left open so that everything inside can be seen.
static func palace(n: Node3D, size := 1.0) -> void:
	var p := Node3D.new()
	n.add_child(p)
	p.scale = Vector3(size, 1.0, size)
	var stone := _m("e8dcc0", 0.55)
	var wall := _m("d9c49a", 0.8)
	var trim := _m("8a2f2a", 0.7)
	var cedar := _m("6a4426", 0.75)
	var marble := _m("f2ede2", 0.2)
	var dark := _m("9a8a74", 0.25)
	var blue := _m("26507a", 0.5)
	for x in 12:          # a chequered marble floor
		for z in 12:
			_box(p, Vector3(1.34, 0.12, 1.34), Vector3(-7.37 + x * 1.34, 0.05, -7.37 + z * 1.34), marble if (x + z) % 2 == 0 else dark)
	_box(p, Vector3(2.6, 0.04, 13.0), Vector3(0, 0.13, 1.0), _m("8e1f2c", 0.95))
	for s: float in [-1.0, 1.0]:
		_box(p, Vector3(0.14, 0.05, 13.0), Vector3(1.37 * s, 0.135, 1.0), _gold())
	for i in 9:          # a paved way up to the door, edged with gold
		var z := 8.6 + i * 1.3
		_box(p, Vector3(3.6, 0.1, 1.26), Vector3(0, 0.09, z), marble if i % 2 == 0 else dark)
		for s: float in [-1.0, 1.0]:
			_box(p, Vector3(0.22, 0.16, 1.3), Vector3(1.95 * s, 0.11, z), _gold())
			if i % 3 == 2:
				_lamp(p, Vector3(2.5 * s, 0.05, z), false)
	# back wall with tall windows, a frieze and an upper storey
	_box(p, Vector3(16.4, 6.4, 0.7), Vector3(0, 3.2, -8.2), wall)
	_box(p, Vector3(16.8, 0.5, 1.0), Vector3(0, 6.5, -8.2), _gold())
	_box(p, Vector3(16.6, 0.35, 0.8), Vector3(0, 5.9, -8.15), trim)
	_box(p, Vector3(11.0, 2.8, 0.7), Vector3(0, 8.1, -8.2), stone)
	_box(p, Vector3(11.6, 0.4, 1.0), Vector3(0, 9.6, -8.2), _gold())
	for i in 9:
		_box(p, Vector3(0.6, 0.6, 0.8), Vector3(-5.2 + i * 1.3, 10.1, -8.2), stone)
	for x: float in [-6.0, -3.4, 3.4, 6.0]:
		_box(p, Vector3(1.3, 2.6, 0.12), Vector3(x, 3.2, -7.82), blue)
		_round(p, 0.65, 0.65, 0.12, Vector3(x, 4.5, -7.82), blue).rotation.x = PI * 0.5
		_box(p, Vector3(1.6, 0.16, 0.3), Vector3(x, 1.85, -7.75), _gold())
	for x: float in [-3.6, -1.2, 1.2, 3.6]:
		_box(p, Vector3(0.9, 1.5, 0.12), Vector3(x, 8.1, -7.82), blue)
	# side walls, panelled with cedar, and banners
	for s: float in [-1.0, 1.0]:
		_box(p, Vector3(0.7, 4.6, 9.0), Vector3(8.0 * s, 2.3, -3.7), wall)
		_box(p, Vector3(0.9, 0.4, 9.2), Vector3(8.0 * s, 4.75, -3.7), _gold())
		_box(p, Vector3(0.12, 2.2, 8.6), Vector3(7.62 * s, 1.2, -3.7), cedar)
		for z: float in [-6.0, -3.0, 0.0]:
			_box(p, Vector3(0.08, 2.4, 1.1), Vector3(7.54 * s, 3.1, z), _m("5a2a7a", 0.9) if z == -3.0 else trim)
			_box(p, Vector3(0.14, 0.14, 1.3), Vector3(7.5 * s, 4.35, z), _gold())
		# corner towers with golden domes
		_round(p, 1.15, 1.3, 9.4, Vector3(8.0 * s, 4.7, -8.2), stone)
		_round(p, 1.4, 1.2, 0.5, Vector3(8.0 * s, 9.55, -8.2), _gold())
		_dome(p, 1.25, Vector3(8.0 * s, 9.75, -8.2), _gold())
		# the colonnade
		for z: float in [-4.6, -1.2, 2.2, 5.6]:
			_column(p, Vector3(5.4 * s, 0, z), 4.6, stone)
			_box(p, Vector3(0.6, 0.45, 3.4), Vector3(5.4 * s, 5.85, z - 0.0), cedar)
		_lamp(p, Vector3(3.1 * s, 0.1, -5.0))
		_lamp(p, Vector3(2.4 * s, 0.1, 6.6), false)
		# palms in pots at the door
		_round(p, 0.55, 0.4, 0.8, Vector3(6.8 * s, 0.5, 7.0), trim)
		_round(p, 0.09, 0.14, 2.0, Vector3(6.8 * s, 1.8, 7.0), cedar, 7)
		for k in 7:
			var a := TAU * k / 7.0
			var leaf := _box(p, Vector3(1.5, 0.05, 0.32), Vector3(6.8 * s + cos(a) * 0.65, 2.75, 7.0 - sin(a) * 0.65), _m("3f7a35", 0.9), a)
			leaf.rotation.z = -0.35
	_box(p, Vector3(11.6, 0.5, 0.7), Vector3(0, 6.3, 5.6), _gold())          # the lintel over the entrance columns
	_dome(p, 2.2, Vector3(0, 9.8, -8.2), _gold())
	# the throne: three steps, a golden seat with a red cushion, a canopy, and a lion on each side
	for i in 3:
		_box(p, Vector3(5.4 - i * 1.0, 0.18, 3.0 - i * 0.55), Vector3(0, 0.2 + i * 0.18, -6.3), marble)
	_box(p, Vector3(1.3, 0.5, 1.0), Vector3(0, 0.95, -6.5), _gold())
	_box(p, Vector3(1.0, 0.14, 0.8), Vector3(0, 1.27, -6.45), _m("8e1f2c", 0.95))
	_box(p, Vector3(1.3, 2.2, 0.22), Vector3(0, 2.1, -7.0), _gold())
	_round(p, 0.65, 0.65, 0.22, Vector3(0, 3.2, -7.0), _gold()).rotation.x = PI * 0.5
	for s: float in [-1.0, 1.0]:
		_box(p, Vector3(0.2, 0.55, 1.0), Vector3(0.75 * s, 1.35, -6.5), _gold())
		Props._blob(p, Vector3(1.65 * s, 0.95, -5.9), Vector3(0.3, 0.34, 0.55), _gold())
		Props._blob(p, Vector3(1.65 * s, 1.36, -5.5), Vector3(0.32, 0.32, 0.3), _gold())
		_round(p, 0.07, 0.07, 3.6, Vector3(1.6 * s, 2.2, -7.1), _gold(), 8)
	_box(p, Vector3(3.8, 0.16, 1.8), Vector3(0, 4.1, -6.6), _m("5a2a7a", 0.9))
	_box(p, Vector3(3.9, 0.3, 0.08), Vector3(0, 3.95, -5.7), _gold())
	Bake.merge(p)
	Props.solid(n, Vector3(16.4, 6.0, 0.7) * Vector3(size, 1.0, 1.0), Vector3(0, 3.0, -8.2 * size))
	for s: float in [-1.0, 1.0]:
		Props.solid(n, Vector3(0.7, 4.0, 9.0 * size), Vector3(8.0 * s * size, 2.0, -3.7 * size))

## A tree of life: it bears its fruit every month, and its leaves shine.
static func life_tree(n: Node3D, at: Vector3, size := 1.0) -> void:
	_round(n, 0.14 * size, 0.28 * size, 2.4 * size, at + Vector3(0, 1.2 * size, 0), _m("a8743a", 0.6, 0.1), 9)
	var leaves := _m("3fa352", 0.6, 0.06)
	var light_leaves := _m("74c45a", 0.6, 0.08)
	for k in 6:
		var a := TAU * k / 6.0
		Props._blob(n, at + Vector3(cos(a) * 0.9, 2.7 + (k % 2) * 0.4, sin(a) * 0.9) * size, Vector3(0.85, 0.7, 0.85) * size, leaves if k % 2 == 0 else light_leaves)
	Props._blob(n, at + Vector3(0, 3.5, 0) * size, Vector3(1.0, 0.85, 1.0) * size, light_leaves)
	for k in 12:
		var a := TAU * k / 12.0
		Props._blob(n, at + Vector3(cos(a) * 1.6, 2.35 + (k % 3) * 0.45, sin(a) * 1.6) * size, Vector3.ONE * 0.15 * size, _m(JEWELS[k], 0.3, 0.7))

static func _flowers(n: Node3D, centre: Vector3, wide: float, deep: float, count: int, seed_i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var hues: Array[String] = ["ffffff", "ffd8ec", "ffe27a", "c9b0ff", "ff9aa8", "9ad8ff"]
	var stem := _m("66b85a", 0.9)
	for i in count:
		var at := centre + Vector3(rng.randf_range(-wide, wide) * 0.5, 0, rng.randf_range(-deep, deep) * 0.5)
		_box(n, Vector3(0.05, 0.3, 0.05), at + Vector3(0, 0.15, 0), stem)
		Props._blob(n, at + Vector3(0, 0.34, 0), Vector3(0.13, 0.08, 0.13), _m(hues[i % hues.size()], 0.5, 0.12))

## The street of the city, pure gold, with the river of life beside it, clear as crystal, and trees of life and gardens
## along both banks. It runs from the middle of `n` for `long` metres, half each way.
static func street(n: Node3D, long := 60.0, wide := 7.0) -> void:
	var p := Node3D.new()
	n.add_child(p)
	var tiles := int(long / 2.0)
	for i in tiles:
		var z := -long * 0.5 + i * 2.0 + 1.0
		for x in 4:
			var shade := "e8b93e" if (i + x) % 2 == 0 else "cf9c2c"
			_box(p, Vector3(wide / 4.0 - 0.05, 0.1, 1.95), Vector3(-wide * 0.5 + wide / 8.0 + x * wide / 4.0, 0.05, z), _m(shade, 0.16, 0.03, 0.7))
	for s: float in [-1.0, 1.0]:
		var edge := wide * 0.5
		_box(p, Vector3(0.5, 0.2, long), Vector3(s * (edge + 0.25), 0.1, 0), _m("e9e4d8", 0.2, 0.04))          # pearl kerb
		_box(p, Vector3(2.2, 0.06, long), Vector3(s * (edge + 1.6), 0.07, 0), _m("49c4ee", 0.03, 0.18, 0.35))          # the water of life
		_box(p, Vector3(0.4, 0.18, long), Vector3(s * (edge + 2.9), 0.09, 0), _m("e9e4d8", 0.2, 0.04))
		var trees := int(long / 9.0)
		for i in trees:
			var z := -long * 0.5 + 4.5 + i * 9.0
			life_tree(p, Vector3(s * (edge + 5.0), 0, z), 1.0)
			_flowers(p, Vector3(s * (edge + 5.0), 0, z + 4.5), 4.0, 4.0, 26, i * 7 + int(s) + 3)
			_lamp(p, Vector3(s * (edge - 0.3), 0.1, z + 4.5), false)
	Bake.merge(p)

## A many-storeyed mansion with a golden roof.
static func _mansion(n: Node3D, at: Vector3, seed_i: int) -> void:
	var white := _m("eee6d2", 0.35, 0.02)
	var tall := 3.0 + (seed_i % 3) * 1.3
	_box(n, Vector3(3.6, tall, 3.6), at + Vector3(0, tall * 0.5, 0), white)
	_box(n, Vector3(4.0, 0.3, 4.0), at + Vector3(0, tall + 0.15, 0), _gold())
	_box(n, Vector3(2.4, 1.6, 2.4), at + Vector3(0, tall + 1.1, 0), white)
	_dome(n, 1.4, at + Vector3(0, tall + 1.9, 0), _gold() if seed_i % 2 == 0 else _m(JEWELS[seed_i % JEWELS.size()], 0.15, 0.35, 0.5))
	for x: float in [-1.0, 0.0, 1.0]:
		_box(n, Vector3(0.5, 1.0, 0.1), at + Vector3(x, tall * 0.55, 1.84), _m("ffdf8a", 0.3, 1.2))

## The holy city, four square: twelve jewelled foundations, walls like jasper, three gates of pearl on every side, golden
## streets meeting in the middle under a great light, and mansions on every hand. No temple and no sun: God is its light.
static func city(n: Node3D, half := 17.0) -> void:
	var p := Node3D.new()
	n.add_child(p)
	var jasper := _m("e6cf86", 0.12, 0.08, 0.45)
	var pearl := _m("f4f0ea", 0.1, 0.14, 0.2)
	var gates: Array[float] = [-10.5, 0.0, 10.5]
	for side in 4:
		var turn := side * PI * 0.5
		var basis := Basis(Vector3.UP, turn)
		var x := -half + 0.7
		var piece := 0
		while x < half:
			var at_gate := false
			for g: float in gates:
				if absf(x - g) < 2.4:
					at_gate = true
			if not at_gate:
				_box(p, Vector3(1.42, 0.8, 1.5), basis * Vector3(x, 0.4, half), _m(JEWELS[(side * 3 + piece / 4) % 12], 0.12, 0.45, 0.4), turn)
				_box(p, Vector3(1.42, 4.2, 0.8), basis * Vector3(x, 2.9, half), jasper, turn)
				_box(p, Vector3(0.7, 0.6, 1.0), basis * Vector3(x, 5.3, half), _gold(), turn)
			x += 1.4
			piece += 1
		for g: float in gates:
			for s: float in [-1.0, 1.0]:
				_round(p, 0.6, 0.75, 6.0, basis * Vector3(g + s * 2.4, 3.0, half), pearl)
				_dome(p, 0.75, basis * Vector3(g + s * 2.4, 6.0, half), _gold())
			var arch := TorusMesh.new()
			arch.inner_radius = 1.85
			arch.outer_radius = 2.55
			arch.rings = 24
			var ring := Props._part(p, arch, basis * Vector3(g, 3.6, half), pearl)
			ring.basis = basis * Basis(Vector3.RIGHT, PI * 0.5)
	for x: float in [-13.0, -7.0, 7.0, 13.0]:
		for z: float in [-13.0, -7.0, 7.0, 13.0]:
			_mansion(p, Vector3(x, 0, z), absi(int(x * 3.0 + z)))
	# golden ways from the middle to the gates, and the place of light where they meet
	_box(p, Vector3(6.0, 0.1, half * 2.0 + 6.0), Vector3(0, 0.05, 0), _m("e8b93e", 0.16, 0.03, 0.7))
	_box(p, Vector3(half * 2.0 + 6.0, 0.09, 6.0), Vector3(0, 0.046, 0), _m("cf9c2c", 0.16, 0.03, 0.7))
	for i in 3:
		_round(p, 3.6 - i * 0.8, 3.9 - i * 0.8, 0.4, Vector3(0, 0.3 + i * 0.4, 0), _m("fdfaf4", 0.15, 0.2), 24)
	Props._blob(p, Vector3(0, 4.2, 0), Vector3(1.5, 2.2, 1.5), _m("fff6d8", 0.3, 3.2))
	Bake.merge(p)
	var glory := OmniLight3D.new()
	glory.light_color = Color(1.0, 0.94, 0.76)
	glory.light_energy = 1.8
	glory.omni_range = 44.0
	glory.position = Vector3(0, 9.0, 0)
	n.add_child(glory)

## A city gate: two square towers with battlements, a stone arch, great wooden doors standing open and a lamp each side.
static func gate(n: Node3D) -> void:
	var p := Node3D.new()
	n.add_child(p)
	var stone := _m("b8a074", 0.9)
	var light := _m("d2bd8e", 0.85)
	var dark := _m("8e7a56", 0.95)
	var wood := _m("5c3b1f", 0.8)
	var iron := _m("3a3430", 0.5, 0.0, 0.6)
	for s: float in [-1.0, 1.0]:
		var x := 3.3 * s
		_box(p, Vector3(3.6, 0.9, 3.4), Vector3(x, 0.4, 0), dark)
		_box(p, Vector3(3.3, 7.6, 3.1), Vector3(x, 4.4, 0), stone)
		for k in 6:          # courses of dressed stone
			_box(p, Vector3(3.36, 0.09, 3.16), Vector3(x, 1.6 + k * 1.15, 0), dark)
		_box(p, Vector3(3.7, 0.35, 3.5), Vector3(x, 8.35, 0), light)
		for k in 4:
			for z: float in [-1.6, 1.6]:
				_box(p, Vector3(0.55, 0.7, 0.35), Vector3(x - 1.45 + k * 0.97, 8.85, z), light)
		for z: float in [-0.5, 0.5]:
			for e: float in [-1.6, 1.6]:
				_box(p, Vector3(0.35, 0.7, 0.55), Vector3(x + e, 8.85, z), light)
		_box(p, Vector3(0.5, 1.1, 0.1), Vector3(x, 5.6, 1.57), iron)          # arrow slits
		var leaf := _box(p, Vector3(0.22, 4.3, 1.7), Vector3(1.62 * s, 2.15, 2.3), wood)
		for k in 3:
			_box(p, Vector3(0.26, 0.14, 1.72), leaf.position + Vector3(0, -1.5 + k * 1.5, 0), iron)
		_lamp(p, Vector3(2.4 * s, 0.0, 2.8), false)
	_box(p, Vector3(3.4, 1.6, 2.4), Vector3(0, 6.2, 0), stone)
	for k in 9:          # the arch stones
		var a := PI * k / 8.0
		var block := _box(p, Vector3(0.45, 0.6, 2.5), Vector3(-cos(a) * 1.75, 3.9 + sin(a) * 1.45, 0), light if k % 2 == 0 else dark)
		block.rotation.z = PI * 0.5 - a
	for k in 3:
		_box(p, Vector3(0.55, 0.6, 2.45), Vector3(-1.0 + k, 7.3, 0), light)
	Bake.merge(p)
	for s: float in [-1.0, 1.0]:
		Props.solid(n, Vector3(3.3, 6.0, 3.1), Vector3(3.3 * s, 3.0, 0))

## The house of the Lord in Solomon's days: dressed white stone trimmed with gold, the two bronze pillars Jachin and Boaz
## with their capitals, doors of gold, the great altar and the sea of bronze standing on its twelve oxen.
static func temple(n: Node3D) -> void:
	var p := Node3D.new()
	n.add_child(p)
	var stone := _m("eee6d0", 0.6)
	var course := _m("cfc4a8", 0.75)
	var cedar := _m("7a4e2c", 0.7)
	var bronze := _m("b5803a", 0.35, 0.05, 0.8)
	for i in 4:
		_box(p, Vector3(16.6 - i, 0.27, 19.0 - i), Vector3(0, 0.13 + i * 0.27, -2), stone if i % 2 == 0 else course)
	_box(p, Vector3(9.2, 8.0, 0.6), Vector3(0, 5.0, -8), stone)
	for x: float in [-4.5, 4.5]:
		_box(p, Vector3(0.6, 8.0, 9.0), Vector3(x, 5.0, -3.8), stone)
		_box(p, Vector3(3.0, 8.0, 0.6), Vector3(x * 0.68, 5.0, 0.6), stone)
		for k in 7:          # courses of hewn stone, and narrow windows
			_box(p, Vector3(0.64, 0.08, 9.04), Vector3(x, 1.9 + k * 1.05, -3.8), course)
			_box(p, Vector3(3.04, 0.08, 0.64), Vector3(x * 0.68, 1.9 + k * 1.05, 0.6), course)
		for z: float in [-6.0, -3.8, -1.6]:
			_box(p, Vector3(0.68, 1.4, 0.45), Vector3(x, 6.2, z), _m("3a2a1a", 0.9))
		# Jachin and Boaz
		var at := x * 0.55
		_round(p, 0.55, 0.62, 0.45, Vector3(at, 1.3, 2.4), _gold())
		_round(p, 0.38, 0.42, 6.0, Vector3(at, 4.5, 2.4), bronze, 18)
		Props._blob(p, Vector3(at, 7.75, 2.4), Vector3(0.72, 0.5, 0.72), bronze)
		_round(p, 0.75, 0.55, 0.35, Vector3(at, 8.3, 2.4), _gold())
		for k in 10:
			var a := TAU * k / 10.0
			Props._blob(p, Vector3(at + cos(a) * 0.68, 7.6, 2.4 + sin(a) * 0.68), Vector3.ONE * 0.09, _m("c8442e", 0.5))          # pomegranates
	_box(p, Vector3(3.3, 3.0, 0.6), Vector3(0, 7.5, 0.6), stone)          # the wall above the doors
	_box(p, Vector3(10.0, 0.55, 10.0), Vector3(0, 9.3, -3.8), cedar)
	_box(p, Vector3(10.4, 0.35, 10.4), Vector3(0, 9.75, -3.8), _gold())
	for k in 11:
		for z: float in [-8.9, 1.3]:
			_box(p, Vector3(0.45, 0.55, 0.3), Vector3(-4.95 + k * 0.99, 10.2, z), stone)
	_box(p, Vector3(3.2, 4.8, 0.15), Vector3(0, 3.45, 0.45), _gold())          # doors of gold, carved with palm trees
	_box(p, Vector3(0.07, 4.8, 0.2), Vector3(0, 3.45, 0.47), cedar)
	for x: float in [-0.8, 0.8]:
		_box(p, Vector3(0.1, 2.6, 0.2), Vector3(x, 2.9, 0.47), cedar)
		for k in 5:
			var leaf := _box(p, Vector3(0.8, 0.09, 0.2), Vector3(x + (k - 2) * 0.13, 4.3 + (0.2 if k == 2 else 0.08), 0.48), cedar)
			leaf.rotation.z = (2 - k) * 0.45
	_box(p, Vector3(4.0, 0.35, 0.5), Vector3(0, 6.1, 0.65), _gold())
	# the altar of burnt offering, with its horns and fire
	_box(p, Vector3(3.0, 0.5, 3.0), Vector3(-6.0, 0.25, 6.5), course)
	_box(p, Vector3(2.4, 1.2, 2.4), Vector3(-6.0, 1.1, 6.5), bronze)
	for x: float in [-1.15, 1.15]:
		for z: float in [-1.15, 1.15]:
			_box(p, Vector3(0.18, 0.45, 0.18), Vector3(-6.0 + x, 1.9, 6.5 + z), bronze)
	for k in 5:
		Props._blob(p, Vector3(-6.4 + k * 0.2, 1.95 + (k % 2) * 0.25, 6.3 + (k % 3) * 0.2), Vector3(0.24, 0.45, 0.24), _m("ff8c2a", 0.4, 2.4))
	# the molten sea on twelve oxen
	for k in 12:
		var a := TAU * k / 12.0
		var out := Vector3(cos(a), 0, sin(a))
		Props._blob(p, Vector3(6.0, 0.55, 6.5) + out * 1.25, Vector3(0.28, 0.34, 0.28), bronze)
		Props._blob(p, Vector3(6.0, 0.75, 6.5) + out * 1.6, Vector3(0.17, 0.18, 0.17), bronze)
	_round(p, 1.75, 1.2, 1.1, Vector3(6.0, 1.45, 6.5), bronze, 24)
	_round(p, 1.62, 1.62, 0.06, Vector3(6.0, 2.01, 6.5), _m("49a8d8", 0.05, 0.1, 0.3), 24)
	Bake.merge(p)

## A date palm.
static func palm(n: Node3D, at: Vector3, seed_i: int) -> void:
	var trunk := _m("8a6238", 0.95)
	var ring := _m("6e4c2a", 0.95)
	var lean := Vector3(sin(seed_i * 2.1) * 0.12, 0, cos(seed_i * 1.3) * 0.12)
	var top := at
	for i in 7:
		var here := at + lean * float(i * i) * 0.12 + Vector3(0, 0.3 + i * 0.6, 0)
		_round(n, 0.16 - i * 0.008, 0.2 - i * 0.008, 0.62, here, trunk, 8)
		_round(n, 0.2 - i * 0.008, 0.2 - i * 0.008, 0.08, here + Vector3(0, 0.3, 0), ring, 8)
		top = here + Vector3(0, 0.35, 0)
	for k in 9:
		var a := TAU * k / 9.0 + seed_i
		var out := Vector3(cos(a), 0, -sin(a))
		var inner := _box(n, Vector3(1.2, 0.05, 0.42), top + out * 0.55 + Vector3(0, 0.22, 0), _m("4a8a34", 0.9), a)
		inner.rotation.z = 0.3
		var outer := _box(n, Vector3(1.1, 0.04, 0.26), top + out * 1.55 + Vector3(0, 0.05, 0), _m("5c9a3c", 0.9), a)
		outer.rotation.z = -0.5
	for k in 3:
		Props._blob(n, top + Vector3(cos(k * 2.1) * 0.22, -0.18, sin(k * 2.1) * 0.22), Vector3(0.14, 0.2, 0.14), _m("a8601e", 0.6))
