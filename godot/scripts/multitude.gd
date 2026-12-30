extends Node3D
## A great crowd in one draw call (hundreds of figures, as the Bible says: the builders of Babel, the people of Sodom, the hosts of Israel).
## The real, animated people stand near the player; the multitude fills the distance behind them. It can walk, as a body, to a place (go_to).

const Terrain := preload("res://scripts/terrain.gd")
const SHADER := preload("res://shaders/crowd.gdshader")
const Rig := preload("res://scripts/rig.gd")

## The animated people who also stand in the crowd (frozen in an idle or mid-stride pose, drawn many at a time).
const MODELS := ["cain", "kate", "nimrod", "isaac", "abel", "jody", "suzie", "eve"]
const POSES := [["idle", 0.0], ["walk", 0.35]]
const REAL_SHARE := 0.5
const ADULTS := ["kate", "cain", "jody", "nimrod", "suzie", "abel"]   # half of the real people are women
const REAL_RANGE := 120.0
const PALETTE := [Color("8c3b2a"), Color("2f4f7a"), Color("b07a2a"), Color("5e6b34"), Color("6b4a2e"), Color("3b5d63"), Color("a8552b"), Color("7a2f4a"), Color("c8b88a"), Color("8a8a80"), Color("9a6a3a"), Color("4a4a5e")]

static var _mesh: ArrayMesh
static var _baked: Array = []          # ArrayMesh per model and pose
static var _baked_model: Array = []    # which model each one is
static var _baking := false

var centre := Vector3.ZERO
var count := 0
var fixed_y := NAN                # set to walk on a raised road instead of the ground
var _bowed := 0.0                  # 0 upright, 1 on their faces
var _bow_want := 0.0
var _offs := PackedVector2Array()
var _yaw := PackedFloat32Array()
var _size := PackedFloat32Array()
var _mm: MultiMesh
var _cols := PackedColorArray()
var _cone_idx := PackedInt32Array()
var _real: Array = []                  # [MultiMesh, PackedInt32Array of figure indices]
var _seed := 1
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

static func _cyl(top: float, bottom: float, h: float, seg: int) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	return c

static func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

static func _ball(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 8
	m.rings = 5
	return m

static func _build_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	# An adult 1.75 m tall in the artist's canon: 7.5 heads, shoulders about two head-widths, elbows at the navel, wrists at the crotch line.
	# Part codes (vertex alpha): 0 tunic, 0.1 mantle and sash, 0.25 hair, 0.35 beard (men), 0.42 long hair (women), 0.5 eye white, 0.7 sandal leather, 0.85 eye, brow and mouth, 1 skin.
	var parts: Array = []
	parts.append([_cyl(0.19, 0.27, 1.2, 9), Transform3D(Basis.IDENTITY, Vector3(0, 0.78, 0)), 0.0])                  # tunic
	parts.append([_ball(0.2), Transform3D(Basis.from_scale(Vector3(1.2, 0.55, 0.72)), Vector3(0, 1.375, 0)), 0.1])    # mantle over the shoulders
	parts.append([_cyl(0.215, 0.225, 0.09, 9), Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 0)), 0.1])                  # sash
	parts.append([_cyl(0.05, 0.055, 0.13, 6), Transform3D(Basis.IDENTITY, Vector3(0, 1.5, 0)), 1.0])                    # neck
	parts.append([_ball(0.095), Transform3D(Basis.from_scale(Vector3(0.95, 1.25, 1.05)), Vector3(0, 1.62, 0.005)), 1.0])  # head
	parts.append([_ball(0.104), Transform3D(Basis.IDENTITY, Vector3(0, 1.655, -0.022)), 0.25])                         # hair or headcloth
	parts.append([_ball(0.06), Transform3D(Basis.from_scale(Vector3(0.95, 0.9, 0.8)), Vector3(0, 1.53, 0.035)), 0.35])  # beard (some figures only)
	parts.append([_ball(0.1), Transform3D(Basis.from_scale(Vector3(1.0, 1.55, 0.7)), Vector3(0, 1.52, -0.06)), 0.42])      # long hair (women only)
	parts.append([_ball(0.017), Transform3D(Basis.from_scale(Vector3(0.8, 1.5, 1.4)), Vector3(0, 1.607, 0.104)), 1.0])  # nose
	parts.append([_ball(0.011), Transform3D(Basis.from_scale(Vector3(1.0, 1.4, 1.0)), Vector3(0, 1.632, 0.098)), 1.0])  # nose bridge
	parts.append([_box(Vector3(0.042, 0.007, 0.012)), Transform3D(Basis.IDENTITY, Vector3(0, 1.568, 0.094)), 0.85])   # mouth
	parts.append([_box(Vector3(0.036, 0.006, 0.01)), Transform3D(Basis.IDENTITY, Vector3(0, 1.557, 0.09)), 1.0])       # lower lip / chin line
	for sd in [-1.0, 1.0]:
		parts.append([_ball(0.016), Transform3D(Basis.from_scale(Vector3(1.25, 0.75, 0.55)), Vector3(sd * 0.034, 1.637, 0.092)), 0.5])   # eye white
		parts.append([_ball(0.0105), Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.6)), Vector3(sd * 0.034, 1.637, 0.098)), 0.85])   # iris and pupil
		parts.append([_box(Vector3(0.036, 0.006, 0.01)), Transform3D(Basis(Vector3(0, 0, 1), sd * 0.12), Vector3(sd * 0.034, 1.664, 0.09)), 0.25])   # brow
		parts.append([_ball(0.02), Transform3D(Basis.from_scale(Vector3(0.4, 1.0, 0.7)), Vector3(sd * 0.093, 1.625, 0.0)), 1.0])   # ear
		parts.append([_cyl(0.05, 0.042, 0.29, 6), Transform3D(Basis(Vector3(0, 0, 1), -sd * 0.06), Vector3(sd * 0.245, 1.235, 0)), 0.0])   # sleeve (upper arm)
		parts.append([_cyl(0.036, 0.03, 0.24, 6), Transform3D(Basis(Vector3(0, 0, 1), -sd * 0.04), Vector3(sd * 0.262, 0.98, 0)), 1.0])   # forearm
		parts.append([_box(Vector3(0.05, 0.08, 0.02)), Transform3D(Basis.IDENTITY, Vector3(sd * 0.268, 0.815, 0)), 1.0])                    # palm
		parts.append([_box(Vector3(0.046, 0.075, 0.016)), Transform3D(Basis(Vector3(1, 0, 0), -0.25), Vector3(sd * 0.268, 0.745, 0.012)), 1.0])   # curled fingers
		parts.append([_ball(0.014), Transform3D(Basis.from_scale(Vector3(0.8, 2.0, 0.8)), Vector3(sd * 0.246, 0.8, 0.022)), 1.0])          # thumb
		parts.append([_cyl(0.055, 0.045, 0.2, 6), Transform3D(Basis.IDENTITY, Vector3(sd * 0.09, 0.1, 0)), 1.0])                          # shin
		parts.append([_ball(0.05), Transform3D(Basis.from_scale(Vector3(1.0, 0.5, 2.0)), Vector3(sd * 0.09, 0.03, 0.06)), 0.7])          # sandal
	for p in parts:
		var arr: Array = (p[0] as Mesh).get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var t: Transform3D = p[1]
		var base := verts.size()
		for i in v.size():
			verts.append(t * v[i])
			norms.append((t.basis * nr[i]).normalized())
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
	_seed = seed_val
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
		_size.append(rng.randf_range(0.92, 1.08) if rng.randf() > 0.15 else rng.randf_range(0.58, 0.74))     # a few children
	count = _offs.size()
	_mm.instance_count = count
	for i in count:
		var col: Color = palette[rng.randi() % palette.size()]
		_cols.append(Color(col.r, col.g, col.b, rng.randf()))
		_cone_idx.append(i)
		_mm.set_instance_custom_data(i, _cols[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = ShaderMaterial.new()
	(mi.material_override as ShaderMaterial).shader = SHADER
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 40.0
	add_child(mi)
	_update()
	set_process(false)
	_add_models()

func _y_at(x: float, z: float) -> float:
	return fixed_y if not is_nan(fixed_y) else Terrain.height(x, z)

func _xf(i: int, k: float) -> Transform3D:
	var p := Vector3(centre.x + _offs[i].x, 0, centre.z + _offs[i].y)
	p.y = _y_at(p.x, p.z)
	var lean := Basis(Vector3.RIGHT, _bowed * PI * 0.4)
	var low := 1.0 - _bowed * 0.3          # down on the knees
	return Transform3D((Basis(Vector3.UP, _yaw[i]) * lean).scaled(Vector3.ONE * _size[i] * k * low), p)

func _update() -> void:
	for j in _cone_idx.size():
		_mm.set_instance_transform(j, _xf(_cone_idx[j], 1.0))
	for g in _real:
		var mm: MultiMesh = g[0]
		var idx: PackedInt32Array = g[1]
		for j in idx.size():
			mm.set_instance_transform(j, _xf(idx[j], 1.0))

## Swap about half of the simple figures for the real characters, so the crowd is made of people of every look.
func _add_models() -> void:
	if count < 40 or DisplayServer.get_name() == "headless":
		return          # no renderer to skin meshes (the tests); the simple figures stand in
	if _baked.is_empty():
		if _baking:
			while _baking and is_inside_tree():
				await get_tree().process_frame
		else:
			_baking = true
			await _bake_all()
			_baking = false
	if _baked.is_empty() or not is_inside_tree():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed * 31 + 7
	var groups: Array = []
	for k in _baked.size():
		groups.append(PackedInt32Array())
	var cones := PackedInt32Array()
	for i in count:
		if rng.randf() < REAL_SHARE:
			var want: String = "isaac" if _size[i] < 1.0 else String(ADULTS[rng.randi() % ADULTS.size()])
			var opts: Array = []
			for k in _baked.size():
				if _baked_model[k] == want:
					opts.append(k)
			if opts.is_empty():
				cones.append(i)
			else:
				var gk: int = opts[rng.randi() % opts.size()]
				var cur: PackedInt32Array = groups[gk]
				cur.append(i)
				groups[gk] = cur
		else:
			cones.append(i)
	_cone_idx = cones
	_mm.instance_count = cones.size()
	for j in cones.size():
		_mm.set_instance_custom_data(j, _cols[cones[j]])
	for k in _baked.size():
		var idx: PackedInt32Array = groups[k]
		if idx.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _baked[k]
		mm.instance_count = idx.size()
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = REAL_RANGE
		mi.extra_cull_margin = 40.0
		add_child(mi)
		_real.append([mm, idx])
	_update()

## Pose each character once (standing, and mid-stride), bake the skinned mesh and keep it for every crowd to share.
func _bake_all() -> void:
	for nm in MODELS:
		var path: String = Rig.resolve("res://assets/characters/%s.fbx" % nm)
		if not ResourceLoader.exists(path):
			continue
		var packed: Variant = load(path)
		if packed == null or not is_inside_tree():
			continue
		var root := Node3D.new()
		add_child(root)
		root.position = Vector3(0, -400, 0)
		var model: Node3D = (packed as PackedScene).instantiate()
		root.add_child(model)
		Rig.fit(model, 1.72)
		var anim: AnimationPlayer = Rig.animator(model, ["idle", "walk"])
		for pose in POSES:
			if not is_inside_tree():
				break
			if anim.has_animation(pose[0]):
				anim.play(pose[0])
				anim.seek(pose[1], true)
			await get_tree().process_frame
			await get_tree().process_frame
			var merged: ArrayMesh = _merge(root)
			if merged != null and merged.get_surface_count() > 0:
				_baked.append(merged)
				_baked_model.append(nm)
		root.queue_free()

func _merge(root: Node3D) -> ArrayMesh:
	var out := ArrayMesh.new()
	var inv := root.global_transform.affine_inverse()
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var nm := String(mi.name).to_lower()
		if not mi.visible or nm.contains("cigar") or nm.contains("teeth") or nm.contains("eyelash"):
			continue
		var baked: ArrayMesh = mi.bake_mesh_from_current_skeleton_pose()
		if baked == null:
			continue
		var t: Transform3D = inv * mi.global_transform
		for sf in baked.get_surface_count():
			var arr: Array = baked.surface_get_arrays(sf)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			for i in v.size():
				v[i] = t * v[i]
			for i in nr.size():
				nr[i] = (t.basis * nr[i]).normalized()
			var clean: Array = []
			clean.resize(Mesh.ARRAY_MAX)
			clean[Mesh.ARRAY_VERTEX] = v
			clean[Mesh.ARRAY_NORMAL] = nr
			clean[Mesh.ARRAY_TEX_UV] = arr[Mesh.ARRAY_TEX_UV]
			clean[Mesh.ARRAY_INDEX] = arr[Mesh.ARRAY_INDEX]
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _thin(clean))
			out.surface_set_material(out.get_surface_count() - 1, mi.get_active_material(sf))
	return out

## Crowd figures are small on screen: keep about a quarter of a detailed surface's triangles.
static func _thin(arrays: Array) -> Array:
	var full: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	if full.size() < 900:
		return arrays
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays)
	im.generate_lods(60.0, 60.0, [])
	var out := arrays.duplicate()
	for l in im.get_surface_lod_count(0):
		var idx: PackedInt32Array = im.get_surface_lod_indices(0, l)
		out[Mesh.ARRAY_INDEX] = idx
		if idx.size() * 4 <= full.size():
			break
	return out

## The whole people fall down toward `toward` (or rise again).
func bow(toward: Vector3, down := true) -> void:
	_bow_want = 1.0 if down else 0.0
	if down:
		for i in count:
			_yaw[i] = atan2(toward.x - centre.x - _offs[i].x, toward.z - centre.z - _offs[i].y)
	set_process(true)

## Walk the whole crowd, as one body, to `p` at `speed` metres a second.
func go_to(p: Vector3, speed := 1.6) -> void:
	_goal = p
	_speed = speed
	_moving = true
	for i in count:
		_yaw[i] = atan2(p.x - centre.x, p.z - centre.z)
	set_process(true)

func _process(delta: float) -> void:
	if _bowed != _bow_want:
		_bowed = move_toward(_bowed, _bow_want, delta * 0.8)
		_update()
	if not _moving:
		if _bowed == _bow_want:
			set_process(false)
		return
	var to := _goal - centre
	to.y = 0
	if to.length() < 0.5:
		_moving = false
		return
	centre += to.normalized() * minf(_speed * delta, to.length())
	_frame += 1
	if _frame % 2 == 0:
		_update()
