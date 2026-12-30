extends RefCounted
## Shared terrain: same rolling-hills formula as the web version, flattened near the spawn point.

const SIZE := 520.0
const CELLS := 200
const WATER_LEVEL := -2.6

static var relief := 1.0
static var mountain := {}          # a climbable mountain for the current chapter (data/mountains.json): {x, z, r, h}
static var pits: Array = []          # deep pits dug for the chapter (data/pits.json): {x, z, r, depth, raise, floor, rim}
static var platforms: Array = []     # solid ground raised on purpose (the dry path through the Red Sea): {x0, z0, x1, z1, y}
static var features: Array = []      # rivers, lakes and seas cut into the ground for the current chapter (data/waters.json)

## Load the water features of a chapter (call before building the terrain). Each feature is a Dictionary:
##  river / stream: {kind, pts [[x,z]...], width, bank, bed}     a channel along a path, bed = ground level in the middle (absolute)
##  wadi:           {kind, pts, width, depth}                      a dry channel cut `depth` below the ground (water can be added later)
##  lake:           {kind, c [x,z], r, bank, bed, shelf}           a round basin
##  sea:            {kind, rect [cx,cz,hx,hz], bank, bed, shelf}   a big basin with a gentle shelf then deep water
static func load_waters(id: String) -> void:
	features = []
	platforms = []
	var m: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/mountains.json"))
	mountain = (m as Dictionary).get(id, {}) if m is Dictionary else {}
	pits = []
	load("res://scripts/roads.gd").segments = []
	var holes: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/pits.json"))
	var dug: Array = (holes as Dictionary).get(id, []) if holes is Dictionary else []
	var f := FileAccess.open("res://data/waters.json", FileAccess.READ)
	if f == null:
		return
	var v: Variant = JSON.parse_string(f.get_as_text())
	if v is Dictionary:
		var d: Dictionary = v
		features = d.get(id, [])
	for hole: Dictionary in dug:          # measured from the ground as it was before digging
		var level := height(float(hole["x"]), float(hole["z"]))
		hole["floor"] = maxf(level - float(hole["depth"]), WATER_LEVEL + 0.5)
		hole["rim"] = level + float(hole["raise"])
		pits.append(hole)

static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)

static func path_dist(pts: Array, x: float, z: float) -> float:
	var best := 1e9
	var p := Vector2(x, z)
	for i in range(pts.size() - 1):
		var a: Array = pts[i]
		var b: Array = pts[i + 1]
		best = minf(best, _seg_dist(p, Vector2(a[0], a[1]), Vector2(b[0], b[1])))
	return best

static func _carve(h: float, x: float, z: float) -> float:
	var shore := WATER_LEVEL - 0.35
	for f in features:
		var kind: String = f["kind"]
		if kind == "river" or kind == "stream":
			var half: float = float(f["width"]) * 0.5
			var d := path_dist(f["pts"], x, z)
			var w := 1.0 - smoothstep(half, half + float(f["bank"]), d)
			if w > 0.0:
				var q := clampf(d / half, 0.0, 1.0)
				h = lerpf(h, lerpf(float(f["bed"]), shore, q * q), w)
		elif kind == "wadi":
			var half: float = float(f["width"]) * 0.5
			var d := path_dist(f["pts"], x, z)
			h -= float(f["depth"]) * (1.0 - smoothstep(half * 0.4, half * 1.6, d))
		else:
			var s := 0.0
			if kind == "lake":
				var c: Array = f["c"]
				s = Vector2(x, z).distance_to(Vector2(c[0], c[1])) - float(f["r"])
			else:
				var r: Array = f["rect"]
				var q := Vector2(absf(x - float(r[0])) - float(r[2]), absf(z - float(r[1])) - float(r[3]))
				s = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0)
			var w := 1.0 - smoothstep(0.0, float(f["bank"]), s)
			if w > 0.0:
				var target := shore if s > 0.0 else lerpf(shore, float(f["bed"]), smoothstep(0.0, float(f.get("shelf", 20.0)), -s))
				h = lerpf(h, target, w)
	return h

## Is this spot in (or on the rim of) a dug pit? Nothing grows there.
static func in_pit(x: float, z: float) -> bool:
	for hole: Dictionary in pits:
		if Vector2(x - float(hole["x"]), z - float(hole["z"])).length() < float(hole["r"]) + 4.8:
			return true
	return false

## The flat top of the chapter's mountain (the middle of it).
static func peak() -> Vector3:
	return Vector3(float(mountain["x"]), height(float(mountain["x"]), float(mountain["z"])), float(mountain["z"]))

## Raise the ground into the mountain: a flat top (so altars and people stand level) and slopes a player can walk up.
static func _raise(h: float, x: float, z: float) -> float:
	var r := float(mountain["r"])
	var d := Vector2(x - float(mountain["x"]), z - float(mountain["z"])).length()
	if d >= r:
		return h
	var top := r * 0.22
	var s := 1.0 - smoothstep(top, r, d)
	# gullies and ridges running down from the top, plus broken ground; both fade out at the foot and on the summit
	var a := atan2(z - float(mountain["z"]), x - float(mountain["x"]))
	var rough := (absf(sin(a * 5.0 + sin(d * 0.11) * 1.3)) * 3.2 - 1.8 + sin(x * 0.31) * cos(z * 0.27) * 0.9) * s * (1.0 - s) * 2.0
	return lerpf(h, float(mountain["h"]), s) + rough

static func height(x: float, z: float) -> float:
	var h := sin(x * 0.015) * cos(z * 0.015) * 6.5 \
		+ sin(x * 0.05 + z * 0.03) * 1.8 \
		+ cos(x * 0.1) * sin(z * 0.08) * 0.5
	var flat := smoothstep(6.0, 34.0, Vector2(x, z).length())
	h = h * relief * flat
	if not mountain.is_empty():
		h = _raise(h, x, z)
	if not features.is_empty():
		h = _carve(h, x, z)
	for hole: Dictionary in pits:          # a flat-floored pit inside a low mound: a walkable slope up, a sheer drop in
		var d := Vector2(x - float(hole["x"]), z - float(hole["z"])).length()
		var r := float(hole["r"])
		if d < r + 1.3:
			h = float(hole["floor"])
		elif d < r + 3.9:
			h = lerpf(float(hole["floor"]), float(hole["rim"]), (d - r - 1.3) / 2.6)
		elif d < r + 16.0:
			h = lerpf(float(hole["rim"]), h, smoothstep(r + 6.0, r + 16.0, d))
	for pl in platforms:
		if x >= float(pl["x0"]) and x <= float(pl["x1"]) and z >= float(pl["z0"]) and z <= float(pl["z1"]):
			h = maxf(h, float(pl["y"]))
	return h

static func normal_at(x: float, z: float) -> Vector3:
	var e := 0.8
	return Vector3(height(x - e, z) - height(x + e, z), 2.0 * e, height(x, z - e) - height(x, z + e)).normalized()

## Returns {mesh, shape, cell} for the ground.
static func build() -> Dictionary:
	var n := CELLS + 1
	var cell := SIZE / CELLS
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var heights := PackedFloat32Array()
	verts.resize(n * n)
	norms.resize(n * n)
	uvs.resize(n * n)
	heights.resize(n * n)
	for j in n:
		for i in n:
			var x := (i - CELLS / 2.0) * cell
			var z := (j - CELLS / 2.0) * cell
			var h := height(x, z)
			var idx := j * n + i
			verts[idx] = Vector3(x, h, z)
			norms[idx] = normal_at(x, z)
			uvs[idx] = Vector2(float(i) / CELLS, float(j) / CELLS)
			heights[idx] = h
	var indices := PackedInt32Array()
	for j in CELLS:
		for i in CELLS:
			var a := j * n + i
			var b := a + 1
			var c := a + n
			var d := c + 1
			indices.append_array([a, b, c, b, d, c])  # clockwise seen from above (Godot front face)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var shape := HeightMapShape3D.new()
	shape.map_width = n
	shape.map_depth = n
	shape.map_data = heights
	return {"mesh": mesh, "shape": shape, "cell": cell}
