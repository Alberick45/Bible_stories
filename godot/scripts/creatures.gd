extends RefCounted
## Smooth, procedurally built animals for the ones we have no model of: the camel, the hare and the birds.
## A body is "lofted": a skin stretched over a row of oval cross-sections, with a little unevenness of colour like fur.
## Every animal faces +Z. Legs and wings are pivots handed to animal.gd, which swings them.

static func _skin(rough := 0.92) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rough
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

## Extra cross-sections along a curve through the given ones, so that necks and humps bend instead of kinking.
static func _smoothed(rings: Array, steps: int) -> Array:
	var out: Array = []
	for i in rings.size() - 1:
		var a: Array = rings[maxi(i - 1, 0)]
		var b: Array = rings[i]
		var c: Array = rings[i + 1]
		var d: Array = rings[mini(i + 2, rings.size() - 1)]
		for k in steps:
			var t := float(k) / steps
			var pos: Vector3 = (b[0] as Vector3).cubic_interpolate(c[0], a[0], d[0], t)
			var w := maxf(cubic_interpolate(float(b[1]), float(c[1]), float(a[1]), float(d[1]), t), 0.002)
			var h := maxf(cubic_interpolate(float(b[2]), float(c[2]), float(a[2]), float(d[2]), t), 0.002)
			out.append([pos, w, h, (b[3] as Color).lerp(c[3], t)])
	out.append(rings[rings.size() - 1])
	return out

## rings: [[centre, half_width, half_height, colour], ...] from one end to the other.
static func loft(parent: Node3D, rings: Array, sides := 14, speckle := 0.07) -> MeshInstance3D:
	rings = _smoothed(rings, 3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise := FastNoiseLite.new()
	noise.frequency = 9.0
	var grid: Array = []
	for i in rings.size():
		var here: Vector3 = rings[i][0]
		var before: Vector3 = rings[maxi(i - 1, 0)][0]
		var after: Vector3 = rings[mini(i + 1, rings.size() - 1)][0]
		var along := (after - before).normalized()
		var side := Vector3.RIGHT - along * along.x          # the same way round all along, so a rising neck never twists
		if side.length() < 0.3:          # a wing, running sideways
			side = Vector3.BACK - along * along.z
		side = side.normalized()
		var up := along.cross(side).normalized()
		var row: Array = []
		for k in sides:
			var a := TAU * k / sides
			var at: Vector3 = here + side * cos(a) * float(rings[i][1]) + up * sin(a) * float(rings[i][2])
			var col: Color = rings[i][3]
			var shade := 1.0 + noise.get_noise_3dv(at * 3.0) * speckle * 2.0 - (0.14 if sin(a) < -0.4 else 0.0)
			row.append([at, Color(col.r * shade, col.g * shade, col.b * shade)])
		grid.append(row)
	for i in grid.size() - 1:
		for k in sides:
			var quad := [grid[i][k], grid[i + 1][k], grid[i + 1][(k + 1) % sides], grid[i][k], grid[i + 1][(k + 1) % sides], grid[i][(k + 1) % sides]]
			for v: Array in quad:
				st.set_color(v[1])
				st.set_smooth_group(0)
				st.add_vertex(v[0])
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _skin()
	parent.add_child(mi)
	return mi

static func _ball(parent: Node3D, at: Vector3, r: Vector3, col: Color, rough := 0.9) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.scale = r
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	mi.material_override = m
	parent.add_child(mi)
	return mi

## A jointed leg hanging from a pivot: thigh, knee, shin and a padded foot.
static func _long_leg(r: Node3D, at: Vector3, front: bool, col: Color) -> void:
	var pivot := Node3D.new()
	pivot.position = at
	r.add_child(pivot)
	var high := at.y
	var bend := 0.07 if front else -0.16
	loft(pivot, [[Vector3(0, 0.22, 0), 0.1, 0.17, col], [Vector3(0, -high * 0.2, bend * 0.4), 0.11, 0.14, col], [Vector3(0, -high * 0.46, bend), 0.07, 0.075, col],
		[Vector3(0, -high * 0.52, bend * 1.05), 0.092, 0.095, col.darkened(0.18)], [Vector3(0, -high * 0.6, bend * 0.8), 0.052, 0.058, col],
		[Vector3(0, -high * 0.9, 0.0), 0.046, 0.05, col], [Vector3(0, -high + 0.1, 0.02), 0.06, 0.065, col.darkened(0.2)], [Vector3(0, -high + 0.02, 0.05), 0.11, 0.13, col.darkened(0.42)],
		[Vector3(0, -high + 0.005, 0.06), 0.02, 0.02, col.darkened(0.42)]], 10)
	r.get("legs").append(pivot)

## The one-humped camel of Bible lands, with a woven saddle cloth.
static func camel(r: Node3D) -> void:
	var tan := Color("c99d62")
	var pale := Color("dcb87e")
	var dark := Color("8f6a3c")
	# body and hump
	loft(r, [[Vector3(0, 1.66, -1.02), 0.02, 0.02, tan], [Vector3(0, 1.68, -0.94), 0.24, 0.27, tan], [Vector3(0, 1.66, -0.66), 0.39, 0.45, tan],
		[Vector3(0, 1.6, -0.28), 0.41, 0.46, tan], [Vector3(0, 1.56, 0.14), 0.4, 0.47, tan], [Vector3(0, 1.6, 0.52), 0.37, 0.5, tan],
		[Vector3(0, 1.62, 0.82), 0.27, 0.4, pale], [Vector3(0, 1.62, 0.98), 0.03, 0.05, pale]], 18)
	loft(r, [[Vector3(0, 1.9, -0.68), 0.14, 0.1, tan], [Vector3(0, 2.1, -0.38), 0.3, 0.26, tan], [Vector3(0, 2.34, -0.1), 0.2, 0.2, dark],
		[Vector3(0, 2.44, -0.04), 0.03, 0.03, dark]], 16, 0.12)
	# neck: down from the chest and up again in a long curve
	loft(r, [[Vector3(0, 1.62, 0.7), 0.23, 0.33, pale], [Vector3(0, 1.45, 1.08), 0.17, 0.22, tan], [Vector3(0, 1.55, 1.4), 0.13, 0.17, tan],
		[Vector3(0, 1.9, 1.6), 0.115, 0.14, tan], [Vector3(0, 2.3, 1.68), 0.11, 0.13, tan], [Vector3(0, 2.52, 1.72), 0.12, 0.14, tan]], 14)
	loft(r, [[Vector3(0, 2.52, 1.58), 0.03, 0.03, tan], [Vector3(0, 2.57, 1.66), 0.14, 0.15, tan], [Vector3(0, 2.56, 1.86), 0.145, 0.145, tan],
		[Vector3(0, 2.49, 2.04), 0.1, 0.11, pale], [Vector3(0, 2.43, 2.19), 0.095, 0.095, pale], [Vector3(0, 2.4, 2.27), 0.05, 0.055, dark], [Vector3(0, 2.4, 2.3), 0.01, 0.01, dark]], 14)
	for s: float in [-1.0, 1.0]:
		_ball(r, Vector3(0.12 * s, 2.73, 1.7), Vector3(0.035, 0.09, 0.05), tan).rotation.z = -0.4 * s
		_ball(r, Vector3(0.125 * s, 2.61, 1.93), Vector3(0.032, 0.035, 0.045), Color("1a100a"), 0.2)
		_ball(r, Vector3(0.12 * s, 2.655, 1.92), Vector3(0.05, 0.022, 0.07), dark)          # heavy lids with long lashes
		_ball(r, Vector3(0.05 * s, 2.42, 2.29), Vector3(0.022, 0.016, 0.012), Color("241610"))
	_ball(r, Vector3(0, 2.34, 2.17), Vector3(0.07, 0.035, 0.1), dark)          # the drooping lower lip
	for z: float in [-0.68, 0.56]:
		for s: float in [-1.0, 1.0]:
			_long_leg(r, Vector3(0.24 * s, 1.42, z), z > 0.0, tan)
	loft(r, [[Vector3(0, 1.82, -0.98), 0.055, 0.055, tan], [Vector3(0, 1.45, -1.14), 0.035, 0.035, tan], [Vector3(0, 1.08, -1.14), 0.028, 0.028, tan],
		[Vector3(0, 0.95, -1.13), 0.07, 0.07, dark], [Vector3(0, 0.78, -1.11), 0.008, 0.008, dark]], 8, 0.15)
	# the saddle cloth: red with gold and blue bands, and tassels
	for band: Array in [[-0.5, "8e2b25"], [-0.34, "e0b23c"], [-0.2, "8e2b25"], [-0.04, "2f4f86"], [0.12, "8e2b25"], [0.28, "e0b23c"], [0.4, "8e2b25"]]:
		var z: float = band[0]
		var col := Color(band[1])
		loft(r, [[Vector3(0, 1.6, z - 0.075), 0.432, 0.49, col], [Vector3(0, 1.6, z + 0.075), 0.432, 0.49, col]], 18, 0.04)
		for s: float in [-1.0, 1.0]:
			_ball(r, Vector3(0.43 * s, 1.34, z), Vector3(0.025, 0.07, 0.025), Color("e0b23c"))
	r.set("speed", 1.4)
	r.set("radius", 16.0)

static func hare(r: Node3D) -> void:
	var fur := Color("a78d6c")
	var pale := Color("e8dccb")
	loft(r, [[Vector3(0, 0.25, -0.27), 0.02, 0.02, fur], [Vector3(0, 0.28, -0.2), 0.14, 0.15, fur], [Vector3(0, 0.28, -0.04), 0.16, 0.17, fur],
		[Vector3(0, 0.29, 0.14), 0.12, 0.13, fur], [Vector3(0, 0.36, 0.22), 0.08, 0.09, fur]], 14, 0.16)
	loft(r, [[Vector3(0, 0.4, 0.17), 0.03, 0.03, fur], [Vector3(0, 0.45, 0.25), 0.1, 0.1, fur], [Vector3(0, 0.43, 0.36), 0.07, 0.07, fur], [Vector3(0, 0.41, 0.43), 0.015, 0.015, pale]], 12, 0.12)
	for s: float in [-1.0, 1.0]:
		loft(r, [[Vector3(0.05 * s, 0.52, 0.24), 0.028, 0.018, fur], [Vector3(0.075 * s, 0.66, 0.2), 0.045, 0.016, fur], [Vector3(0.09 * s, 0.8, 0.17), 0.006, 0.006, Color("3a2a1c")]], 8)
		_ball(r, Vector3(0.082 * s, 0.47, 0.32), Vector3(0.018, 0.022, 0.022), Color("140c08"), 0.2)
		for z: float in [-0.13, 0.13]:
			var pivot := Node3D.new()
			pivot.position = Vector3(0.1 * s, 0.2, z)
			r.add_child(pivot)
			loft(pivot, [[Vector3(0, 0.03, 0), 0.055 if z < 0.0 else 0.035, 0.08, fur], [Vector3(0, -0.13, -0.02), 0.028, 0.03, fur],
				[Vector3(0, -0.19, 0.06), 0.032, 0.02, pale], [Vector3(0, -0.195, 0.1), 0.005, 0.005, pale]], 8)
			r.get("legs").append(pivot)
	_ball(r, Vector3(0, 0.34, -0.27), Vector3(0.06, 0.065, 0.055), Color("f6f2ea"))
	_ball(r, Vector3(0, 0.425, 0.435), Vector3(0.016, 0.012, 0.01), Color("5a2e28"))
	r.set("speed", 2.6)
	r.set("radius", 9.0)

## One wing: rows of overlapping feathers, longest and darkest at the tip.
static func _wing(pivot: Node3D, s: float, col: Color, tip: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var feathers := 11
	for i in feathers:
		var t := float(i) / (feathers - 1)
		var root_at := Vector3(s * (0.02 + t * 0.42), 0.012 * sin(t * PI) - i * 0.0006, 0.09 - t * t * 0.1)
		var long := 0.2 + t * 0.17
		var lean := s * t * t * 0.3
		var end := root_at + Vector3(lean, -0.01, -long)
		var w := 0.038
		var colour := col.lerp(tip, maxf(t - 0.45, 0.0) * 1.8)
		var quad: Array = [root_at + Vector3(-w * s, 0, 0), root_at + Vector3(w * s, 0, 0.02), end + Vector3(w * 0.4 * s, 0, 0.03), end]
		for k: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(colour if k < 2 else colour.darkened(0.12))
			st.set_normal(Vector3.UP)
			st.add_vertex(quad[k])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _skin(0.75)
	pivot.add_child(mi)
	loft(pivot, [[Vector3(s * 0.0, 0.01, 0.06), 0.035, 0.022, col], [Vector3(s * 0.22, 0.022, 0.09), 0.05, 0.018, col], [Vector3(s * 0.46, 0.0, -0.02), 0.008, 0.005, tip]], 8)

static func bird(r: Node3D, body: Color, wing: Color, size: float, flap: float) -> void:
	var h := Node3D.new()
	h.scale = Vector3.ONE * size
	r.add_child(h)
	var chest := body.lightened(0.08)
	loft(h, [[Vector3(0, 0.0, -0.2), 0.025, 0.012, body], [Vector3(0, 0.0, -0.11), 0.075, 0.065, body], [Vector3(0, 0.0, 0.03), 0.1, 0.095, chest],
		[Vector3(0, 0.025, 0.14), 0.072, 0.075, chest], [Vector3(0, 0.07, 0.2), 0.048, 0.05, body], [Vector3(0, 0.095, 0.25), 0.062, 0.06, body],
		[Vector3(0, 0.092, 0.305), 0.03, 0.03, body], [Vector3(0, 0.088, 0.315), 0.01, 0.01, body]], 14, 0.05)
	var eagle := size > 2.0
	var beak := Color("e2a330") if eagle or body.r > 0.8 else Color("2a2a30")
	loft(h, [[Vector3(0, 0.092, 0.3), 0.022, 0.02, beak], [Vector3(0, 0.084, 0.345), 0.012, 0.012, beak], [Vector3(0, 0.062 if eagle else 0.08, 0.375), 0.002, 0.002, beak]], 8)
	if eagle:          # a golden head
		_ball(h, Vector3(0, 0.102, 0.245), Vector3(0.066, 0.062, 0.07), Color("b98a44"))
	for s: float in [-1.0, 1.0]:
		_ball(h, Vector3(0.048 * s, 0.11, 0.268), Vector3(0.012, 0.012, 0.012), Color("100a08"), 0.15)
		var pivot := Node3D.new()
		pivot.position = Vector3(0.06 * s, 0.045, 0.02)
		h.add_child(pivot)
		_wing(pivot, s, wing, wing.darkened(0.35 if body.r < 0.8 else 0.08))
		r.get("wings").append(pivot)
	var fan := SurfaceTool.new()
	fan.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a := -0.5 + i * 0.2
		for v: Vector3 in [Vector3(0, 0.005, -0.15), Vector3(sin(a + 0.1) * 0.19, -0.004 * i, -0.15 - cos(a + 0.1) * 0.2), Vector3(sin(a - 0.1) * 0.19, -0.004 * i, -0.15 - cos(a - 0.1) * 0.2)]:
			fan.set_color(body.darkened(0.1 if i % 2 == 0 else 0.2) if body.r < 0.8 else body.darkened(0.04 * (i % 2)))
			fan.set_normal(Vector3.UP)
			fan.add_vertex(v)
	var tail := MeshInstance3D.new()
	tail.mesh = fan.commit()
	tail.material_override = _skin(0.75)
	h.add_child(tail)
	r.set("is_bird", true)
	r.set("radius", 22.0)
	r.set("flap", flap)
