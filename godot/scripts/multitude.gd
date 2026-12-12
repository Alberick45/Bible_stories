extends Node3D
## A great crowd in one draw call (hundreds of figures, as the Bible says: the builders of Babel, the people of Sodom, the hosts of Israel).
## The real, animated people stand near the player; the multitude fills the distance behind them. It can walk, as a body, to a place (go_to).

const Terrain := preload("res://scripts/terrain.gd")
const SHADER := preload("res://shaders/crowd.gdshader")

const PALETTE := [Color("c9b891"), Color("b8a070"), Color("8a6a4a"), Color("d8cdb0"), Color("a65a3a"), Color("6f7a92"), Color("7a8a5a"), Color("c9a24a"), Color("e0d6bc"), Color("5a6a8a")]

static var _mesh: ArrayMesh

var centre := Vector3.ZERO
var count := 0
var fixed_y := NAN                # set to walk on a raised road instead of the ground
var _offs := PackedVector2Array()
var _yaw := PackedFloat32Array()
var _size := PackedFloat32Array()
var _mm: MultiMesh
var _goal := Vector3.ZERO
var _speed := 0.0
var _moving := false
var _frame := 0

## Make a crowd of `n` figures scattered over a disc of `radius` around `c` (with a clear hole in the middle if `hole` > 0).
static func spawn(parent: Node3D, c: Vector3, n: int, radius: float, hole := 0.0, seed_val := 1, palette: Array = PALETTE) -> Node3D:
	var m: Node3D = (load("res://scripts/multitude.gd") as GDScript).new()
	parent.add_child(m)
	m.call("setup", c, n, radius, hole, seed_val, palette)
	return m

static func _build_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var robe := CylinderMesh.new()
	robe.top_radius = 0.15
	robe.bottom_radius = 0.21
	robe.height = 1.15
	robe.radial_segments = 7
	robe.rings = 1
	var head := SphereMesh.new()
	head.radius = 0.11
	head.height = 0.23
	head.radial_segments = 6
	head.rings = 3
	var arm := CylinderMesh.new()
	arm.top_radius = 0.045
	arm.bottom_radius = 0.04
	arm.height = 0.62
	arm.radial_segments = 5
	arm.rings = 1
	var parts := [[robe, Vector3(0, 0.58, 0), 0.0], [head, Vector3(0, 1.3, 0), 1.0], [arm, Vector3(-0.2, 0.85, 0), 0.0], [arm, Vector3(0.2, 0.85, 0), 0.0]]
	for p in parts:
		var arr: Array = (p[0] as Mesh).get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var base := verts.size()
		for i in v.size():
			verts.append(v[i] + (p[1] as Vector3))
			norms.append(nr[i])
			cols.append(Color(0, 0, 0, p[2]))
		for i in ix:
			idx.append(i + base)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	_mesh = ArrayMesh.new()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return _mesh

func setup(c: Vector3, n: int, radius: float, hole: float, seed_val: int, palette: Array) -> void:
	centre = c
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = _build_mesh()
	var tries := 0
	while _offs.size() < n and tries < n * 8:
		tries += 1
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * radius
		if r < hole:
			continue
		var o := Vector2(cos(a) * r, sin(a) * r)
		var h := Terrain.height(c.x + o.x, c.z + o.y)
		if h < Terrain.WATER_LEVEL + 0.6:
			continue
		_offs.append(o)
		_yaw.append(rng.randf() * TAU)
		_size.append(rng.randf_range(1.2, 1.4) if rng.randf() > 0.15 else rng.randf_range(0.75, 0.95))     # a few children
	count = _offs.size()
	_mm.instance_count = count
	for i in count:
		var col: Color = palette[rng.randi() % palette.size()]
		_mm.set_instance_custom_data(i, Color(col.r, col.g, col.b, rng.randf()))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = ShaderMaterial.new()
	(mi.material_override as ShaderMaterial).shader = SHADER
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 40.0
	add_child(mi)
	_update()
	set_process(false)

func _y_at(x: float, z: float) -> float:
	return fixed_y if not is_nan(fixed_y) else Terrain.height(x, z)

func _update() -> void:
	for i in count:
		var p := Vector3(centre.x + _offs[i].x, 0, centre.z + _offs[i].y)
		p.y = _y_at(p.x, p.z)
		_mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _yaw[i]).scaled(Vector3.ONE * _size[i]), p))

## Walk the whole crowd, as one body, to `p` at `speed` metres a second.
func go_to(p: Vector3, speed := 1.6) -> void:
	_goal = p
	_speed = speed
	_moving = true
	for i in count:
		_yaw[i] = atan2(p.x - centre.x, p.z - centre.z)
	set_process(true)

func _process(delta: float) -> void:
	if not _moving:
		return
	var to := _goal - centre
	to.y = 0
	if to.length() < 0.5:
		_moving = false
		set_process(false)
		return
	centre += to.normalized() * minf(_speed * delta, to.length())
	_frame += 1
	if _frame % 2 == 0:
		_update()
