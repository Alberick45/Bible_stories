extends RefCounted
## Ten distinct tree species built from primitives, each much bigger than the old generic tree.
## Fruit-bearing: apple (red), fig (purple), pomegranate (red-orange), olive (black/green), date palm (golden dates).
## Others: oak, cedar, cypress, acacia, weeping willow.

const SPECIES := ["oak", "apple", "fig", "pomegranate", "olive", "palm", "cedar", "cypress", "acacia", "willow"]
const FRUITING := ["apple", "fig", "pomegranate", "olive", "palm"]

const Models := preload("res://scripts/models.gd")

## species -> [model names to choose from, height in metres, trunk collision radius]
const MODEL_TREES := {
	"oak": [["tree_oak", "tree_detailed", "tree_default"], 7.5, 0.6],
	"cedar": [["tree_pineTallA", "tree_pineTallB", "tree_pineTallC", "tree_pineTallD"], 14.0, 0.7],
	"cypress": [["tree_pineSmallA", "tree_pineSmallB", "tree_thin"], 10.0, 0.35],
	"acacia": [["tree_plateau", "tree_plateau"], 6.5, 0.45],
	"willow": [["tree_fat", "tree_oak"], 7.0, 0.5],
	"palm": [["tree_palmTall", "tree_palmDetailedTall", "tree_palmBend"], 9.5, 0.4],
}

static var _fruit_mesh: SphereMesh

static func _mat(c: Color, rough := 0.9, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	elif rough >= 0.85:
		preload("res://scripts/scenery.gd").detail(m)
	return m

static func _limb(parent: Node3D, a: Vector3, b: Vector3, r0: float, r1: float, mat: Material) -> void:
	var d := b - a
	var len := d.length()
	if len < 0.01:
		return
	var cyl := CylinderMesh.new()
	cyl.top_radius = r1
	cyl.bottom_radius = r0
	cyl.height = len
	cyl.radial_segments = 8
	var mi := MeshInstance3D.new()
	mi.mesh = cyl
	mi.material_override = mat
	var up := d.normalized()
	var axis := Vector3.UP.cross(up)
	var basis := Basis()
	if axis.length() > 0.0001:
		basis = Basis(axis.normalized(), Vector3.UP.angle_to(up))
	mi.transform = Transform3D(basis, (a + b) * 0.5)
	parent.add_child(mi)

static func _blob(parent: Node3D, pos: Vector3, r: float, squash: Vector3, mat: Material) -> void:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.position = pos
	mi.scale = squash
	mi.material_override = mat
	parent.add_child(mi)

## Scatter small spheres over the surface of the given blobs ([pos, radius, squash]).
static func _fruit(parent: Node3D, blobs: Array, count: int, col: Color, r: float, rng: RandomNumberGenerator, glow := 0.0) -> void:
	if _fruit_mesh == null:
		_fruit_mesh = SphereMesh.new()
		_fruit_mesh.radial_segments = 8
		_fruit_mesh.rings = 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	sm.material = _mat(col, 0.35, glow)
	mm.mesh = sm
	mm.instance_count = count
	for i in count:
		var b: Array = blobs[rng.randi() % blobs.size()]
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.9, 0.5), rng.randf_range(-1, 1)).normalized()
		var sq: Vector3 = b[2]
		mm.set_instance_transform(i, Transform3D(Basis(), (b[0] as Vector3) + dir * (b[1] as float) * sq * 0.97))
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)

static func _greens(list: Array, dark: bool) -> Array:
	var out: Array = []
	for h in list:
		var c := Color(h)
		out.append(_mat(c.darkened(0.55) if dark else c))
	return out

## Returns a StaticBody3D (trunk collision) whose child `holder` is scaled by `s`. `glow` makes the fruit emissive.
static func make(species: String, s: float, rng: RandomNumberGenerator, dark := false, glow := 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	var holder := Node3D.new()
	holder.name = "Holder"
	holder.scale = Vector3.ONE * s
	body.add_child(holder)
	# real models (Kenney Nature Kit) for the species that do not carry gatherable fruit
	if MODEL_TREES.has(species):
		var e: Array = MODEL_TREES[species]
		var names: Array = e[0]
		var nm: String = names[rng.randi() % names.size()]
		if Models.has(nm):
			var fix := Models.dark_leaf_fix if dark else Models.leaf_fix
			var mdl := Models.spawn(holder, nm, Vector3.ZERO, float(e[1]) * rng.randf_range(0.9, 1.12), rng.randf() * TAU, fix)
			if mdl != null:
				if species == "palm":
					var date_pts: Array = []
					for c in 3:
						date_pts.append([Vector3(cos(c * 2.1) * 0.5, float(e[1]) - 0.9, sin(c * 2.1) * 0.5), 0.5, Vector3(1, 1.4, 1)])
					_fruit(holder, date_pts, 36, Color("c47a1a"), 0.09, rng, glow)
				var mcol := CollisionShape3D.new()
				var mcs := CylinderShape3D.new()
				mcs.radius = max(0.3, float(e[2]) * s * 0.9)
				mcs.height = 4.0 * s
				mcol.shape = mcs
				mcol.position.y = mcs.height * 0.5
				body.add_child(mcol)
				return body
	var bark_col := Color("5a4330")
	var trunk_h := 4.0
	var trunk_r := 0.4
	match species:
		"oak":
			trunk_h = 5.0; trunk_r = 0.6
			var bark := _mat(Color("4c3a2a") if not dark else Color("20180f"))
			var g := _greens(["2c5f26", "3a7230", "47803a", "336a2c"], dark)
			_limb(holder, Vector3.ZERO, Vector3(0.1, 5.0, 0), 0.6, 0.38, bark)
			var blobs: Array = [[Vector3(0, 6.8, 0), 3.2, Vector3(1.25, 0.9, 1.25)]]
			for i in 3:
				var a := i * TAU / 3.0 + rng.randf() * 0.6
				_limb(holder, Vector3(0, 3.4, 0), Vector3(cos(a) * 2.4, 5.6, sin(a) * 2.4), 0.26, 0.12, bark)
			for i in 7:
				var a := i * TAU / 7.0 + rng.randf() * 0.5
				blobs.append([Vector3(cos(a) * 3.1, rng.randf_range(5.4, 7.2), sin(a) * 3.1), rng.randf_range(2.1, 2.7), Vector3(1.1, 0.85, 1.1)])
			for b in blobs:
				_blob(holder, b[0], b[1], b[2], g[rng.randi() % g.size()])
		"apple":
			trunk_h = 3.4; trunk_r = 0.34
			var bark := _mat(Color("5a4634") if not dark else Color("241a12"))
			var g := _greens(["4c8c36", "5e9f40", "6fae4a"], dark)
			_limb(holder, Vector3.ZERO, Vector3(0, 3.3, 0), 0.34, 0.22, bark)
			_limb(holder, Vector3(0, 2.2, 0), Vector3(1.3, 3.8, 0.4), 0.16, 0.1, bark)
			_limb(holder, Vector3(0, 2.4, 0), Vector3(-1.2, 3.9, -0.5), 0.16, 0.1, bark)
			var blobs: Array = [[Vector3(0, 4.7, 0), 2.4, Vector3(1.15, 0.95, 1.15)]]
			for i in 5:
				var a := i * TAU / 5.0
				blobs.append([Vector3(cos(a) * 1.9, 4.2 + rng.randf() * 0.8, sin(a) * 1.9), 1.6, Vector3.ONE])
			for b in blobs:
				_blob(holder, b[0], b[1], b[2], g[rng.randi() % g.size()])
			_fruit(holder, blobs, 40, Color("d1241b"), 0.16, rng, glow)
		"fig":
			trunk_h = 2.6; trunk_r = 0.5
			var bark := _mat(Color("6b5f52") if not dark else Color("26211c"))
			var g := _greens(["2f6a2a", "3b7a2e", "2a5c27"], dark)
			for sgn in [[0.9, 0.5], [-0.9, 0.4], [0.1, -1.0]]:
				_limb(holder, Vector3.ZERO, Vector3(sgn[0], 2.8, sgn[1]), 0.34, 0.2, bark)
			var blobs: Array = []
			for i in 8:
				var a := i * TAU / 8.0 + rng.randf() * 0.4
				blobs.append([Vector3(cos(a) * 2.9, rng.randf_range(3.3, 4.4), sin(a) * 2.9), rng.randf_range(1.9, 2.4), Vector3(1.3, 0.7, 1.3)])
			blobs.append([Vector3(0, 4.3, 0), 2.6, Vector3(1.4, 0.75, 1.4)])
			for b in blobs:
				_blob(holder, b[0], b[1], b[2], g[rng.randi() % g.size()])
			_fruit(holder, blobs, 24, Color("5a2a52"), 0.14, rng, glow)
			_fruit(holder, blobs, 8, Color("8aa03c"), 0.12, rng, glow)
		"pomegranate":
			trunk_h = 2.2; trunk_r = 0.3
			var bark := _mat(Color("6a5240") if not dark else Color("241a14"))
			var g := _greens(["4e8f38", "5f9f40", "3f7e30"], dark)
			for sgn in [[0.5, 0.2], [-0.5, 0.3], [0.0, -0.6]]:
				_limb(holder, Vector3.ZERO, Vector3(sgn[0], 2.4, sgn[1]), 0.18, 0.1, bark)
			var blobs: Array = [[Vector3(0, 3.1, 0), 1.5, Vector3(1.1, 1.0, 1.1)]]
			for i in 5:
				var a := i * TAU / 5.0
				blobs.append([Vector3(cos(a) * 1.1, 2.7 + rng.randf() * 0.7, sin(a) * 1.1), 1.0, Vector3.ONE])
			for b in blobs:
				_blob(holder, b[0], b[1], b[2], g[rng.randi() % g.size()])
			_fruit(holder, blobs, 16, Color("d5421f"), 0.21, rng, glow)
		"olive":
			trunk_h = 3.4; trunk_r = 0.5
			var bark := _mat(Color("6e6558") if not dark else Color("26221c"))
			var g := _greens(["80977a", "8fa688", "73896e"], dark)
			_limb(holder, Vector3.ZERO, Vector3(0.6, 1.7, 0.2), 0.5, 0.38, bark)
			_limb(holder, Vector3(0.6, 1.7, 0.2), Vector3(-0.2, 3.2, 0.1), 0.38, 0.24, bark)
			_limb(holder, Vector3(0.1, 2.4, 0), Vector3(1.6, 3.7, 0.6), 0.16, 0.1, bark)
			var blobs: Array = []
			for i in 6:
				var a := i * TAU / 6.0 + rng.randf() * 0.5
				blobs.append([Vector3(cos(a) * 2.0 - 0.1, rng.randf_range(3.4, 4.4), sin(a) * 2.0), rng.randf_range(1.5, 2.0), Vector3(1.4, 0.58, 1.4)])
			blobs.append([Vector3(0, 4.2, 0), 2.2, Vector3(1.4, 0.6, 1.4)])
			for b in blobs:
				_blob(holder, b[0], b[1], b[2], g[rng.randi() % g.size()])
			_fruit(holder, blobs, 36, Color("2b2a1f"), 0.07, rng, glow)
			_fruit(holder, blobs, 14, Color("7a8a3a"), 0.07, rng, glow)
		"palm":
			trunk_h = 9.0; trunk_r = 0.3
			var bark := _mat(Color("8a6e4a") if not dark else Color("2a2014"))
			var ring := _mat(Color("6a5238") if not dark else Color("1c150d"))
			var lean := rng.randf_range(-0.7, 0.7)
			var prev := Vector3.ZERO
			for i in 4:
				var t := float(i + 1) / 4.0
				var p := Vector3(lean * t * t, 9.0 * t, 0.0)
				_limb(holder, prev, p, 0.32 - i * 0.03, 0.3 - i * 0.03, bark)
				prev = p
			for i in 12:
				var t := float(i) / 12.0
				_blob(holder, Vector3(lean * t * t, 0.4 + 8.4 * t, 0), 0.34 - t * 0.07, Vector3(1, 0.16, 1), ring)
			var top := Vector3(lean, 9.0, 0)
			var g := _greens(["3d7a2a", "4d8f35", "56993a"], dark)
			for i in 12:
				var a := i * TAU / 12.0 + rng.randf() * 0.2
				var frond := Node3D.new()
				frond.position = top
				frond.rotation = Vector3(deg_to_rad(-rng.randf_range(20.0, 65.0)), a, 0)
				var fm := BoxMesh.new()
				fm.size = Vector3(0.7, 0.05, 3.6)
				var fi := MeshInstance3D.new()
				fi.mesh = fm
				fi.position = Vector3(0, 0, 1.8)
				fi.material_override = g[i % g.size()]
				frond.add_child(fi)
				holder.add_child(frond)
			var date_pts: Array = []
			for c in 3:
				date_pts.append([top + Vector3(cos(c * 2.1) * 0.5, -0.7, sin(c * 2.1) * 0.5), 0.5, Vector3(1, 1.4, 1)])
			_fruit(holder, date_pts, 36, Color("c47a1a"), 0.09, rng, glow)
		"cedar":
			trunk_h = 14.0; trunk_r = 0.7
			var bark := _mat(Color("5b4636") if not dark else Color("241a12"))
			var g := _greens(["2d4f3a", "36604a", "2a4a38"], dark)
			_limb(holder, Vector3.ZERO, Vector3(0, 13.0, 0), 0.7, 0.14, bark)
			for i in 8:
				var cone := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.0
				cm.bottom_radius = 4.6 - i * 0.52
				cm.height = 3.0
				cm.radial_segments = 10
				cone.mesh = cm
				cone.position.y = 2.6 + i * 1.5
				cone.rotation.y = rng.randf() * TAU
				cone.material_override = g[i % g.size()]
				holder.add_child(cone)
		"cypress":
			trunk_h = 12.0; trunk_r = 0.35
			var g := _greens(["1f4a2c", "28573a", "1a3f28"], dark)
			_limb(holder, Vector3.ZERO, Vector3(0, 2.0, 0), 0.3, 0.2, _mat(Color("4a3a2c")))
			_blob(holder, Vector3(0, 7.2, 0), 1.5, Vector3(1.0, 4.3, 1.0), g[0])
			_blob(holder, Vector3(0.3, 5.4, 0.2), 1.2, Vector3(1.0, 3.0, 1.0), g[1])
		"acacia":
			trunk_h = 5.4; trunk_r = 0.32
			var bark := _mat(Color("6a5440") if not dark else Color("241b13"))
			var g := _greens(["6b8a3a", "7a9a44", "62823a"], dark)
			_limb(holder, Vector3.ZERO, Vector3(0.7, 2.8, 0), 0.34, 0.24, bark)
			_limb(holder, Vector3(0.7, 2.8, 0), Vector3(-0.3, 5.4, 0.2), 0.24, 0.14, bark)
			_limb(holder, Vector3(0.2, 3.6, 0), Vector3(2.4, 5.0, 0.8), 0.14, 0.09, bark)
			_blob(holder, Vector3(0, 5.9, 0.1), 4.8, Vector3(1.3, 0.2, 1.3), g[0])
			_blob(holder, Vector3(1.8, 5.5, 0.8), 3.2, Vector3(1.3, 0.2, 1.3), g[1])
			_blob(holder, Vector3(-1.5, 6.2, -0.6), 3.0, Vector3(1.3, 0.2, 1.3), g[2])
		"willow":
			trunk_h = 4.0; trunk_r = 0.5
			var bark := _mat(Color("5a4a3a") if not dark else Color("221a12"))
			var g := _greens(["6f9a48", "79a450"], dark)
			var strand := _mat(Color("86ad5a").darkened(0.55) if dark else Color("86ad5a"))
			_limb(holder, Vector3.ZERO, Vector3(0, 3.8, 0), 0.5, 0.36, bark)
			_limb(holder, Vector3(0, 3.2, 0), Vector3(1.8, 5.0, 0), 0.2, 0.1, bark)
			_limb(holder, Vector3(0, 3.2, 0), Vector3(-1.6, 5.2, 0.6), 0.2, 0.1, bark)
			_blob(holder, Vector3(0, 5.4, 0), 3.4, Vector3(1.2, 0.8, 1.2), g[0])
			for i in 38:
				var a := rng.randf() * TAU
				var r := rng.randf_range(1.6, 3.5)
				var x := cos(a) * r
				var z := sin(a) * r
				var top_y := 5.4 + 2.2 * sqrt(max(0.0, 1.0 - (r / 4.2) * (r / 4.2)))
				var len := rng.randf_range(3.0, 4.6)
				_limb(holder, Vector3(x, top_y, z), Vector3(x * 1.08, top_y - len, z * 1.08), 0.05, 0.02, strand)
		_:
			trunk_h = 4.0
	# Trunk collision only (the crown is walk-through so you can stroll under branches).
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = max(0.3, trunk_r * s * 0.9)
	cs.height = min(trunk_h, 4.0) * s
	col.shape = cs
	col.position.y = cs.height * 0.5
	body.add_child(col)
	return body
