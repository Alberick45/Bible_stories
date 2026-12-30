extends RefCounted
## City walls with gates and towers, and the stone lining of pits. All stone (shaders/masonry.gdshader) and solid to walk into.

const Terrain := preload("res://scripts/terrain.gd")
const Bake := preload("res://scripts/bake.gd")
const SHADER := preload("res://shaders/masonry.gdshader")

static var _mats := {}

static func mat(col: Color) -> ShaderMaterial:
	var key := col.to_html()
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter("stone", col)
		_mats[key] = m
	return _mats[key]

## A block of masonry at `pos` (local to `parent`), turned by `yaw`.
static func block(parent: Node3D, size: Vector3, pos: Vector3, yaw: float, col: Color, solid := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat(col)
	mi.position = pos
	mi.rotation.y = yaw
	parent.add_child(mi)
	if solid:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = size
		shape.shape = b
		body.add_child(shape)
		mi.add_child(body)
	return mi

static func _ground(origin: Vector3, local: Vector3) -> float:
	return Terrain.height(origin.x + local.x, origin.z + local.z) - origin.y

## Would a footing here stand in the water? Walls stop at the shore.
static func _wet(world: Vector3) -> bool:
	return Terrain.height(world.x, world.z) < Terrain.WATER_LEVEL + 0.8

static func _tower(parent: Node3D, origin: Vector3, at: Vector3, radius: float, high: float, col: Color) -> void:
	if _wet(origin + at):
		return
	var y := _ground(origin, at)
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius * 0.94
	c.bottom_radius = radius * 1.08
	c.height = high + 1.0
	c.radial_segments = 14
	mi.mesh = c
	mi.material_override = mat(col)
	mi.position = Vector3(at.x, y + high * 0.5 - 0.5, at.z)
	parent.add_child(mi)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = radius
	cy.height = high + 1.0
	shape.shape = cy
	body.add_child(shape)
	mi.add_child(body)
	for i in 8:
		var a := i * TAU / 8.0
		block(parent, Vector3(0.55, 0.65, 0.35), Vector3(at.x + cos(a) * radius * 0.85, y + high + 0.3, at.z + sin(a) * radius * 0.85), -a + PI * 0.5, col, false)

static func _blocked(world: Vector3, skip: Array) -> bool:
	for s: Array in skip:
		var p: Vector3 = s[0]
		if Vector2(world.x - p.x, world.z - p.z).length() < float(s[1]):
			return true
	return false

## A ring wall round `centre` (local to `parent`). `skip` = [[world position, radius]...]: the wall opens rather than run over them.
## Gates are wide openings with a tower each side and a stone lintel; `towers` adds more towers between the gates.
## A gateway: a stone lintel with battlements over it and two great timber doors, standing open so people pass through.
static func _gate(parent: Node3D, origin: Vector3, mid: Vector3, yaw: float, width: float, high: float, col: Color) -> void:
	var y := _ground(origin, mid)
	var along := Vector3(cos(yaw), 0, -sin(yaw))
	var inward := Vector3(sin(yaw), 0, cos(yaw))
	var clear := maxf(high - 0.6, 3.0)          # head room under the lintel
	block(parent, Vector3(width, 0.9, 1.3), Vector3(mid.x, y + clear + 0.45, mid.z), yaw, col.darkened(0.08), false)
	for k in 5:
		block(parent, Vector3(0.7, 0.55, 1.35), Vector3(mid.x, y + clear + 1.15, mid.z) + along * (k - 2) * 1.6, yaw, col, false)
	var wood := Color("6b4526")
	var iron := Color("3a3632")
	for side: float in [-1.0, 1.0]:
		var hinge := mid + along * side * (width * 0.5 - 0.7)
		var leaf := width * 0.5 - 0.9
		var turn := yaw + side * PI * 0.42          # swung back against the gate towers
		var reach := Vector3(cos(turn), 0, -sin(turn)) * -side
		var at := hinge + reach * leaf * 0.5 + Vector3(0, y + clear * 0.5, 0)
		_timber(parent, Vector3(leaf, clear, 0.22), at, turn, wood)
		for band: float in [-0.3, 0.3]:
			_timber(parent, Vector3(leaf + 0.05, 0.16, 0.28), at + Vector3(0, clear * band, 0), turn, iron)
	_timber(parent, Vector3(width, 0.12, 1.6), Vector3(mid.x, y + 0.02, mid.z) + inward * 0.0, yaw, Color("8d7d62"))          # threshold

static func _timber(parent: Node3D, size: Vector3, pos: Vector3, yaw: float, col: Color) -> void:
	var mi := block(parent, size, pos, yaw, col, false)
	var key := "wood" + col.to_html()
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.85
		_mats[key] = m
	mi.material_override = _mats[key]

static func ring(parent: Node3D, centre: Vector3, r: float, high: float, col: Color, gates := 4, towers := true, skip: Array = [], turn := PI * 0.5) -> void:
	var holder := Node3D.new()
	parent.add_child(holder)
	var origin := holder.global_position
	var gate_width := 8.0
	var half := gate_width * 0.5 / r
	var count := maxi(16, int(TAU * r / 3.0))
	var step := TAU / count
	for i in count:
		var a := i * step
		var in_gate := false
		for g in gates:
			if absf(angle_difference(a, turn + g * TAU / gates)) < half + step * 0.5:
				in_gate = true
		var at := centre + Vector3(cos(a) * r, 0, sin(a) * r)
		if in_gate or _blocked(origin + at, skip):
			continue
		var length := r * step + 0.25
		var yaw := -a - PI * 0.5
		var along := Vector3(-sin(a), 0, cos(a))
		var ends: Array[Vector3] = [at - along * length * 0.5, at, at + along * length * 0.5]
		var top := -1e9
		var low := 1e9
		var drowned := false
		for e: Vector3 in ends:
			drowned = drowned or _wet(origin + e)
			top = maxf(top, _ground(origin, e))
			low = minf(low, _ground(origin, e))
		if drowned:
			continue
		var y := top          # full height above the higher end, footings down past the lower one
		block(holder, Vector3(length, y + high - low + 0.8, 1.1), Vector3(at.x, (y + high + low - 0.8) * 0.5, at.z), yaw, col)
		for s: float in [-0.25, 0.25]:          # battlements
			block(holder, Vector3(length * 0.3, 0.55, 1.15), Vector3(at.x, y + high + 0.27, at.z) + along * length * s, yaw, col, false)
	for g in gates:
		var a := turn + g * TAU / gates
		var mid := centre + Vector3(cos(a) * r, 0, sin(a) * r)
		if _blocked(origin + mid, skip):
			continue
		for side: float in [-1.0, 1.0]:
			var b := a + side * (half + 1.3 / r)
			_tower(holder, origin, centre + Vector3(cos(b) * r, 0, sin(b) * r), 1.5, high + 1.6, col)
		if not _wet(origin + mid):
			_gate(holder, origin, mid, -a - PI * 0.5, gate_width, high, col)
		if towers and gates > 0:
			var c := a + PI / gates
			var at := centre + Vector3(cos(c) * r, 0, sin(c) * r)
			if not _blocked(origin + at, skip):
				_tower(holder, origin, at, 2.0, high + 2.0, col)
	Bake.merge(holder, 280.0)

## The inside of a pit dug by terrain.gd (`pit` = one entry of Terrain.pits): a sheer stone lining, a paved rim and old bones.
static func line_pit(parent: Node3D, pit: Dictionary, col := Color("8a7d66")) -> void:
	var holder := Node3D.new()
	parent.add_child(holder)
	var origin := holder.global_position
	var centre := Vector3(float(pit["x"]) - origin.x, 0, float(pit["z"]) - origin.z)
	var r := float(pit["r"])
	var floor_y := float(pit["floor"]) - origin.y
	var rim_y := float(pit["rim"]) - origin.y
	var count := maxi(16, int(TAU * r / 1.6))
	for i in count:
		var a := i * TAU / count
		var out := Vector3(cos(a), 0, sin(a))
		var yaw := -a - PI * 0.5
		var deep := rim_y - floor_y
		block(holder, Vector3(TAU * r / count + 0.25, deep + 0.6, 0.7), centre + out * (r + 0.3) + Vector3(0, floor_y + deep * 0.5 - 0.3, 0), yaw, col.darkened((i % 3) * 0.07))
		# the paved rim one walks and stands on, out to where the mound's flat top begins
		block(holder, Vector3(TAU * (r + 4.6) / count + 0.1, 0.4, 4.4), centre + out * (r + 2.3) + Vector3(0, rim_y - 0.19, 0), yaw, col.lightened(0.12))
		block(holder, Vector3(TAU * r / count * 0.8, 0.4, 0.55), centre + out * (r + 0.35) + Vector3(0, rim_y + 0.2, 0), yaw, col.lightened(0.2), false)
	var earth := MeshInstance3D.new()          # a bare floor of trodden earth and grit
	var disc := CylinderMesh.new()
	disc.top_radius = r + 0.1
	disc.bottom_radius = r + 0.1
	disc.height = 0.1
	disc.radial_segments = 32
	earth.mesh = disc
	earth.material_override = mat(Color("6e553a"))
	earth.position = centre + Vector3(0, floor_y - 0.01, 0)
	holder.add_child(earth)
	var bone := StandardMaterial3D.new()
	bone.albedo_color = Color("d9d2bd")
	bone.roughness = 0.8
	var rng := RandomNumberGenerator.new()
	rng.seed = int(r * 100.0)
	for i in 14:
		var m := MeshInstance3D.new()
		var c := CapsuleMesh.new()
		c.radius = 0.05
		c.height = rng.randf_range(0.35, 0.8)
		m.mesh = c
		m.material_override = bone
		var a := rng.randf() * TAU
		m.position = centre + Vector3(cos(a), 0, sin(a)) * rng.randf_range(r * 0.45, r * 0.9) + Vector3(0, floor_y + 0.08, 0)
		m.rotation = Vector3(PI * 0.5, rng.randf() * TAU, 0)
		holder.add_child(m)
	Bake.merge(holder, 200.0)
