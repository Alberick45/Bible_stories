extends RefCounted
## Trodden dirt roads between places, each lined with a few trees, with the grass cleared off them.

const Terrain := preload("res://scripts/terrain.gd")
const Trees := preload("res://scripts/trees.gd")
const Scenery := preload("res://scripts/scenery.gd")
const Bake := preload("res://scripts/bake.gd")

static var segments: Array = []          # [Vector2 from, Vector2 to, half width] laid in the current chapter

static func _ok(p: Vector3) -> bool:
	return Terrain.height(p.x, p.z) > Terrain.WATER_LEVEL + 0.5 and not Terrain.in_pit(p.x, p.z)

## A road from `from` to `to` (world positions). `keep_clear` = places no roadside tree may crowd.
static func lay(parent: Node3D, from: Vector3, to: Vector3, width := 3.2, keep_clear: Array = [], seed_i := 1) -> void:
	var run := Vector3(to.x - from.x, 0, to.z - from.z)
	var length := run.length()
	if length < 8.0:
		return
	var along := run / length
	var side := Vector3(-along.z, 0, along.x)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var steps := int(length / 2.0) + 1
	var last: Array = []
	var any := false
	for i in steps + 1:
		var d := length * i / steps
		var mid := from + along * d + side * sin(d * 0.09) * 1.6          # a gentle wander
		if not _ok(mid):
			last = []
			continue
		var edge: Array = []
		for s: float in [-0.5, 0.0, 0.5]:
			var p := mid + side * s * (width + rng.randf_range(-0.35, 0.35))
			p.y = Terrain.height(p.x, p.z) + 0.09
			edge.append(p)
		if not last.is_empty():
			any = true
			for k in 2:
				for v: Vector3 in [last[k], edge[k], last[k + 1], last[k + 1], edge[k], edge[k + 1]]:
					st.set_normal(Vector3.UP)
					st.set_uv(Vector2(v.x, v.z) * 0.12)
					st.add_vertex(v)
		last = edge
	if not any:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("9a805a")
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	Scenery.detail(mat)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	segments.append([Vector2(from.x, from.z), Vector2(to.x, to.z), width * 0.5 + 1.8])
	_avenue(parent, from, along, side, length, width, keep_clear, rng)

static func _avenue(parent: Node3D, from: Vector3, along: Vector3, side: Vector3, length: float, width: float, keep_clear: Array, rng: RandomNumberGenerator) -> void:
	var holder := Node3D.new()
	parent.add_child(holder)
	var d := 9.0
	var left := 1.0
	while d < length - 9.0:
		var p := from + along * d + side * left * (width * 0.5 + 3.4)
		d += rng.randf_range(12.0, 18.0)
		left = -left
		if not _ok(p) or keep_clear.any(func(at: Vector3) -> bool: return Vector2(p.x - at.x, p.z - at.z).length() < 16.0):
			continue
		var species: String = ["olive", "cypress", "palm", "olive"][rng.randi() % 4]
		var tree := Trees.make(species, rng.randf_range(0.8, 1.15), rng)
		holder.add_child(tree)
		tree.global_position = Vector3(p.x, Terrain.height(p.x, p.z), p.z)
	for tree in holder.get_children():
		Bake.merge(tree as Node3D, 200.0)

## Is this spot on a road?
static func covers(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for s: Array in segments:
		if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < float(s[2]):
			return true
	return false

## Take the grass and flowers off the roads (sinks the blades standing on them out of sight).
static func clear_grass(layers: Array) -> void:
	if segments.is_empty():
		return
	for layer: MultiMeshInstance3D in layers:
		if layer == null:
			continue
		var mm := layer.multimesh
		for i in mm.instance_count:
			var t := mm.get_instance_transform(i)
			if covers(t.origin.x, t.origin.z):
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), t.origin + Vector3(0, -5, 0)))
