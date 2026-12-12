extends RefCounted
## Life and helpers for the rivers, lakes and seas cut into the terrain (data/waters.json): fish below, birds above, and where the banks are.
## A sea has many fish and wheeling gulls (doves and eagles here); a river has a few fish and a bird or two; a stream is shallow and has none.

const Terrain := preload("res://scripts/terrain.gd")
const Fauna := preload("res://scripts/fauna.gd")

## Points over deep water (more than a metre under the surface), sampled on a grid.
static func deep_points(step := 9.0) -> Array:
	var out: Array = []
	var half := Terrain.SIZE * 0.48
	var x := -half
	while x <= half:
		var z := -half
		while z <= half:
			if Terrain.height(x, z) < Terrain.WATER_LEVEL - 1.2:
				out.append(Vector3(x, 0, z))
			z += step
		x += step
	return out

static func populate(ch) -> void:
	if Terrain.features.is_empty():
		return
	var kinds := {}
	for f in Terrain.features:
		kinds[String(f["kind"])] = true
	var deep := deep_points()
	if deep.is_empty():
		return
	var sea: bool = kinds.has("sea")
	var count := clampi(deep.size() / 5, 8, 70 if sea else 28)
	ch.lake.max_r = 480.0
	ch.lake.add_life(deep, count, 1.8 if sea else 1.0, hash(ch.theme_id) + 7)
	var birds := 9 if sea else (4 if (kinds.has("river") or kinds.has("lake")) else 0)
	for i in birds:
		var sp := "dove" if i % 3 != 2 else "eagle"
		var a: Node3D = Fauna.create(sp)
		var p: Vector3 = deep[(i * 37) % deep.size()]
		a.position = Vector3(p.x, 0, p.z)
		ch.fauna_root.add_child(a)
		a.home = a.position
		a.radius = 60.0 if sea else 30.0
		a.discovered = true

## The closest point on a river/stream path to `from`, with the direction of the river there and its normal (pointing east/south side).
static func nearest_on_path(pts: Array, from: Vector3) -> Dictionary:
	var best := 1e9
	var res := {"pt": Vector3.ZERO, "dir": Vector3(0, 0, 1), "normal": Vector3(1, 0, 0)}
	for i in range(pts.size() - 1):
		var a := Vector3(pts[i][0], 0, pts[i][1])
		var b := Vector3(pts[i + 1][0], 0, pts[i + 1][1])
		var ab := b - a
		var t := clampf((from - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var p := a + ab * t
		var d := from.distance_to(p)
		if d < best:
			best = d
			var dir := ab.normalized()
			res = {"pt": p, "dir": dir, "normal": Vector3(-dir.z, 0, dir.x)}
	return res

## Walk from `from` along `dir` until the ground is properly dry (a little above the waterline); returns that point on the ground.
static func dry_from(from: Vector3, dir: Vector3, min_dist := 0.0) -> Vector3:
	var d := min_dist
	while d < 80.0:
		var p := from + dir * d
		if Terrain.height(p.x, p.z) > Terrain.WATER_LEVEL + 0.9:
			return Vector3(p.x, Terrain.height(p.x, p.z), p.z)
		d += 0.75
	return from + dir * 80.0

static func feature(kind: String) -> Dictionary:
	for f in Terrain.features:
		if String(f["kind"]) == kind:
			return f
	return {}
