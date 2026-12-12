extends RefCounted
## Procedural animals built from primitives (no model files needed). All face +Z with origin on the ground.

const AnimalScript := preload("res://scripts/animal.gd")
const Models := preload("res://scripts/models.gd")

## species -> [model, height (m), walk speed, wander radius]
const MODEL_ANIMALS := {
	"cow": ["Cow", 1.5, 1.3, 12.0],
	"deer": ["Deer", 1.7, 2.2, 16.0],
	"horse": ["Horse", 2.0, 2.6, 18.0],
	"fox": ["Fox", 0.6, 2.0, 13.0],
	"wolf": ["Wolf", 0.9, 2.4, 16.0],
	"donkey": ["Donkey", 1.3, 1.8, 12.0],
	# static meshes (molochdadev, CC-BY): no skeleton, so animal.gd bobs and sways them while they walk
	"sheep": ["Sheep", 0.95, 1.1, 10.0],
	"goat": ["Goat", 0.9, 1.5, 12.0],
	"lion": ["Lion", 1.25, 1.6, 14.0],
	"zebra": ["Zebra", 1.55, 2.0, 16.0],
	"giraffe": ["Giraffe", 4.6, 1.5, 16.0],
	"elephant": ["Elephant", 3.2, 1.2, 14.0],
	"bear": ["Bear", 1.5, 1.4, 12.0],
	"ostrich": ["Ostrich", 2.2, 2.0, 14.0],
	"antelope": ["Antelope", 1.3, 2.4, 16.0],
	"buffalo": ["Buffalo", 1.7, 1.2, 12.0],
	"rhino": ["rhino", 1.8, 1.3, 12.0],
	"tiger": ["BengalTiger", 1.1, 1.8, 14.0],
}

const SPECIES := ["lion", "sheep", "cow", "deer", "dove", "horse", "zebra", "giraffe", "elephant", "camel", "goat", "rabbit", "fox", "bear", "wolf", "eagle", "raven", "ostrich"]
const NAMES := {"lion": "Lion", "sheep": "Lamb", "cow": "Ox", "deer": "Stag", "dove": "Dove", "horse": "Horse", "zebra": "Zebra",
	"giraffe": "Giraffe", "elephant": "Elephant", "camel": "Camel", "goat": "Goat", "rabbit": "Hare", "fox": "Fox", "bear": "Bear",
	"wolf": "Wolf", "eagle": "Eagle", "raven": "Raven", "ostrich": "Ostrich"}

## A garden's worth of life: every species several times over (birds circle overhead).
const GARDEN := ["antelope", "buffalo", "rhino", "tiger", "lion", "sheep", "cow", "deer", "horse", "zebra", "giraffe", "elephant", "camel", "goat", "rabbit", "fox", "bear", "wolf", "ostrich",
	"sheep", "cow", "deer", "horse", "zebra", "goat", "rabbit", "sheep", "cow", "deer", "lion", "giraffe", "elephant", "rabbit", "fox", "goat", "camel",
	"dove", "dove", "dove", "dove", "eagle", "eagle", "raven", "raven", "dove", "raven"]
const FLOCK := ["sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "goat", "goat", "cow", "cow", "dove", "dove", "eagle", "camel", "camel", "rabbit", "deer", "raven"]

static func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, col: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = _mat(col)
	parent.add_child(mi)
	return mi

static func _sphere(r: float, sx := 1.0, sy := 1.0, sz := 1.0) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 16
	s.rings = 8
	s.is_hemisphere = false
	# Non-uniform scaling is applied through the node scale by callers; keep mesh round.
	return s

static func _box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b

static func _cyl(r_top: float, r_bot: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = 8
	return c

static func _ellipsoid(parent: Node3D, r: float, scale_v: Vector3, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := _part(parent, _sphere(r), pos, col)
	mi.scale = scale_v
	return mi

static func _leg(parent: Node3D, pos: Vector3, length: float, r: float, col: Color, legs: Array) -> void:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	_part(pivot, _cyl(r * 0.8, r, length), Vector3(0, -length / 2.0, 0), col)
	legs.append(pivot)

static func create(species: String) -> Node3D:
	var root := Node3D.new()
	root.set_script(AnimalScript)
	root.species = species
	root.display_name = NAMES.get(species, species.capitalize())
	if MODEL_ANIMALS.has(species) and Models.has(MODEL_ANIMALS[species][0]):    # rigged models (Quaternius animals)
		var e: Array = MODEL_ANIMALS[species]
		var m := Models.spawn(root, e[0], Vector3.ZERO, e[1])
		if m != null:
			root.speed = e[2]
			root.radius = e[3]
			var aps := m.find_children("*", "AnimationPlayer", true, false)
			if aps.size() > 0:
				root.use_model_anim(aps[0])
			else:
				root.body = m
			return root
	match species:
		"lion": _lion(root)
		"sheep": _sheep(root)
		"cow": _cow(root)
		"deer": _deer(root)
		"dove": _dove(root)
		"horse": _horse(root)
		"zebra": _zebra(root)
		"giraffe": _giraffe(root)
		"elephant": _elephant(root)
		"camel": _camel(root)
		"goat": _goat(root)
		"rabbit": _rabbit(root)
		"fox": _fox(root)
		"bear": _bear(root)
		"wolf": _wolf(root)
		"eagle": _bird(root, Color("5a3f28"), Color("6e4e30"), 3.2, 24.0, 0.75)
		"raven": _bird(root, Color("1c1c24"), Color("2a2a34"), 1.6, 14.0, 1.3)
		"ostrich": _ostrich(root)
		_: _sheep(root)
	return root

## Generic four-legged body. o keys: body, belly, leg (Colors); bl body length scale, br body radius, legl, legr,
## neck (length, 0 = none), neck_ang (deg from vertical), head_r, head_len, ears ("long"|"short"|"none"), tail ("bushy"|"thin"|"none").
static func _quad(r: Node3D, o: Dictionary) -> Dictionary:
	var body: Color = o["body"]
	var legl: float = o["legl"]
	var br: float = o["br"]
	var bl: float = o.get("bl", 1.6)
	var by: float = legl + br * 0.8
	_ellipsoid(r, br, Vector3(0.8, 0.82, bl), Vector3(0, by, 0), body)
	if o.has("belly"):
		_ellipsoid(r, br * 0.7, Vector3(0.7, 0.45, bl * 0.8), Vector3(0, by - br * 0.35, 0.03), o["belly"])
	var lr: float = o["legr"]
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			_leg(r, Vector3(br * 0.5 * sx, legl + br * 0.15, br * bl * 0.55 * sz), legl + br * 0.15, lr, o.get("leg", body), r.legs)
	var head_pos: Vector3
	var hr: float = o["head_r"]
	var nl: float = o.get("neck", 0.0)
	if nl > 0.0:
		var ang := deg_to_rad(o.get("neck_ang", 35.0))
		var base := Vector3(0, by + br * 0.3, br * bl * 0.5)
		var dir := Vector3(0, cos(ang), sin(ang))
		_part(r, _cyl(hr * 0.75, hr * 1.2, nl), base + dir * nl * 0.5, body, Vector3(ang, 0, 0))
		head_pos = base + dir * nl
	else:
		head_pos = Vector3(0, by + br * 0.25, br * bl * 0.55 + hr * 0.7)
	var hl: float = o.get("head_len", 1.4)
	_ellipsoid(r, hr, Vector3(0.85, 0.9, hl), head_pos + Vector3(0, 0, hr * 0.5), o.get("head", body))
	_ellipsoid(r, hr * 0.28, Vector3.ONE, head_pos + Vector3(0, hr * 0.1, hr * (0.5 + hl * 0.85)), Color("1c1410"))  # nose
	var ears: String = o.get("ears", "short")
	if ears != "none":
		var el := 0.9 if ears == "long" else 0.4
		for s in [-1, 1]:
			_ellipsoid(r, hr * 0.35, Vector3(0.45, el * 1.8, 0.7), head_pos + Vector3(hr * 0.55 * s, hr * (0.85 + el * 0.4), 0), o.get("ear_col", body))
	var tl: String = o.get("tail", "thin")
	if tl == "bushy":
		_ellipsoid(r, br * 0.4, Vector3(0.8, 0.8, 2.0), Vector3(0, by + br * 0.1, -br * bl * 0.9), o.get("tail_col", body))
	elif tl == "thin":
		_part(r, _cyl(0.025, 0.04, br * 1.6), Vector3(0, by, -br * bl * 0.95), o.get("tail_col", body), Vector3(deg_to_rad(-55), 0, 0))
	r.speed = o.get("speed", 1.4)
	r.radius = o.get("radius", 14.0)
	return {"by": by, "br": br, "bl": bl, "head": head_pos, "hr": hr}

static func _horse(r: Node3D) -> void:
	var m := _quad(r, {"body": Color("7a4a2a"), "belly": Color("8a5a38"), "leg": Color("3a2416"), "legl": 1.0, "legr": 0.06, "br": 0.45, "bl": 1.7,
		"neck": 0.9, "neck_ang": 38.0, "head_r": 0.16, "head_len": 1.9, "ears": "short", "tail": "bushy", "tail_col": Color("2a1a10"), "speed": 2.6, "radius": 18.0})
	_part(r, _box(0.07, 0.8, 0.22), Vector3(0, m["by"] + 0.65, m["br"] * m["bl"] * 0.38), Color("2a1a10"), Vector3(deg_to_rad(38), 0, 0))  # mane

static func _zebra(r: Node3D) -> void:
	var m := _quad(r, {"body": Color("f2f0ea"), "leg": Color("2a2a2c"), "legl": 0.95, "legr": 0.055, "br": 0.42, "bl": 1.7,
		"neck": 0.8, "neck_ang": 38.0, "head_r": 0.15, "head_len": 1.8, "ears": "short", "tail": "thin", "tail_col": Color("1e1e20"), "speed": 2.4, "radius": 18.0})
	var by: float = m["by"]
	for i in 7:
		var z := (-0.55 + i * 0.19) * 1.1
		_part(r, _box(0.72, 0.05, 0.07), Vector3(0, by + 0.34, z), Color("1e1e20"))
		for s in [-1, 1]:
			_part(r, _box(0.05, 0.6, 0.07), Vector3(0.33 * s, by - 0.02, z), Color("1e1e20"))
	_part(r, _box(0.06, 0.7, 0.2), Vector3(0, by + 0.6, m["br"] * m["bl"] * 0.38), Color("1e1e20"), Vector3(deg_to_rad(38), 0, 0))

static func _giraffe(r: Node3D) -> void:
	var m := _quad(r, {"body": Color("d8a640"), "belly": Color("efdca0"), "leg": Color("c99a38"), "legl": 1.9, "legr": 0.07, "br": 0.5, "bl": 1.4,
		"neck": 2.3, "neck_ang": 22.0, "head_r": 0.17, "head_len": 1.6, "ears": "short", "tail": "thin", "tail_col": Color("3a2a14"), "speed": 1.5, "radius": 16.0})
	var by: float = m["by"]
	for sp in [Vector3(0.36, 0.1, 0.4), Vector3(-0.36, 0.0, 0.1), Vector3(0.35, -0.1, -0.35), Vector3(-0.34, 0.12, -0.5), Vector3(0.0, 0.42, 0.1), Vector3(0.0, 0.4, -0.5)]:
		_ellipsoid(r, 0.16, Vector3(1.0, 1.0, 0.45), Vector3(sp.x, by + sp.y, sp.z), Color("6a3f16"))
	var hp: Vector3 = m["head"]
	for s in [-1, 1]:
		_part(r, _cyl(0.02, 0.03, 0.22), hp + Vector3(0.07 * s, 0.28, 0.0), Color("5a3a1a"))
		_ellipsoid(r, 0.04, Vector3.ONE, hp + Vector3(0.07 * s, 0.4, 0.0), Color("3a2410"))

static func _elephant(r: Node3D) -> void:
	var grey := Color("8b8b92")
	var m := _quad(r, {"body": grey, "leg": Color("7a7a82"), "legl": 1.15, "legr": 0.2, "br": 0.95, "bl": 1.25, "neck": 0.0,
		"head_r": 0.55, "head_len": 1.0, "ears": "none", "tail": "thin", "tail_col": Color("6a6a72"), "speed": 1.0, "radius": 14.0})
	var hp: Vector3 = m["head"]
	for s in [-1, 1]:
		_ellipsoid(r, 0.5, Vector3(0.18, 1.0, 0.9), hp + Vector3(0.5 * s, 0.0, -0.2), Color("999aa2"))  # ears
		_part(r, _cyl(0.04, 0.07, 0.8), hp + Vector3(0.22 * s, -0.3, 0.7), Color("f2ecd8"), Vector3(deg_to_rad(70), 0, deg_to_rad(10 * s)))  # tusks
	_part(r, _cyl(0.1, 0.22, 1.5), hp + Vector3(0, -0.55, 0.65), grey, Vector3(deg_to_rad(18), 0, 0))
	_part(r, _cyl(0.07, 0.1, 0.5), hp + Vector3(0, -1.25, 0.82), grey, Vector3(deg_to_rad(40), 0, 0))

static func _camel(r: Node3D) -> void:
	var sand := Color("c9a060")
	var m := _quad(r, {"body": sand, "leg": Color("b48e50"), "legl": 1.3, "legr": 0.07, "br": 0.5, "bl": 1.7, "neck": 1.2, "neck_ang": 55.0,
		"head_r": 0.17, "head_len": 1.7, "ears": "short", "tail": "thin", "tail_col": Color("8a6a38"), "speed": 1.5, "radius": 16.0})
	var by: float = m["by"]
	_ellipsoid(r, 0.38, Vector3(0.85, 1.1, 0.95), Vector3(0, by + 0.55, 0.35), sand.darkened(0.06))
	_ellipsoid(r, 0.34, Vector3(0.85, 1.05, 0.95), Vector3(0, by + 0.5, -0.45), sand.darkened(0.06))

static func _goat(r: Node3D) -> void:
	var m := _quad(r, {"body": Color("e6dfd2"), "leg": Color("8a7a66"), "legl": 0.55, "legr": 0.04, "br": 0.3, "bl": 1.5, "neck": 0.35, "neck_ang": 45.0,
		"head_r": 0.12, "head_len": 1.6, "ears": "short", "tail": "thin", "speed": 1.8, "radius": 12.0})
	var hp: Vector3 = m["head"]
	for s in [-1, 1]:
		_part(r, _cyl(0.01, 0.03, 0.34), hp + Vector3(0.06 * s, 0.2, -0.04), Color("4a3a2a"), Vector3(deg_to_rad(-35), 0, deg_to_rad(-12 * s)))
	_part(r, _cyl(0.0, 0.035, 0.18), hp + Vector3(0, -0.14, 0.2), Color("e6dfd2"))  # beard

static func _rabbit(r: Node3D) -> void:
	var fur := Color("a89880")
	_ellipsoid(r, 0.22, Vector3(0.8, 0.85, 1.3), Vector3(0, 0.26, 0), fur)
	_ellipsoid(r, 0.15, Vector3.ONE, Vector3(0, 0.36, 0.27), fur)
	for s in [-1, 1]:
		_ellipsoid(r, 0.05, Vector3(0.5, 3.0, 0.9), Vector3(0.06 * s, 0.6, 0.27), fur)
		_leg(r, Vector3(0.1 * s, 0.14, -0.1), 0.14, 0.04, fur, r.legs)
		_leg(r, Vector3(0.08 * s, 0.14, 0.14), 0.14, 0.03, fur, r.legs)
	_ellipsoid(r, 0.07, Vector3.ONE, Vector3(0, 0.3, -0.3), Color("f4f0e8"))
	r.speed = 2.6
	r.radius = 9.0

static func _fox(r: Node3D) -> void:
	var m := _quad(r, {"body": Color("c8622a"), "belly": Color("f2e6d2"), "leg": Color("3a2a22"), "legl": 0.4, "legr": 0.04, "br": 0.22, "bl": 1.7,
		"neck": 0.0, "head_r": 0.14, "head_len": 1.7, "ears": "long", "ear_col": Color("3a2a22"), "tail": "bushy", "speed": 2.0, "radius": 13.0})
	_ellipsoid(r, 0.08, Vector3(1, 1, 1.4), Vector3(0, m["by"] + 0.03, -m["br"] * m["bl"] * 1.55), Color("f4f0e8"))

static func _bear(r: Node3D) -> void:
	_quad(r, {"body": Color("4e3320"), "leg": Color("3a2616"), "legl": 0.6, "legr": 0.14, "br": 0.62, "bl": 1.4, "neck": 0.0, "head_r": 0.3, "head_len": 1.2,
		"ears": "short", "tail": "none", "speed": 1.2, "radius": 12.0})

static func _wolf(r: Node3D) -> void:
	_quad(r, {"body": Color("7a7a80"), "belly": Color("b8b8bc"), "leg": Color("5a5a60"), "legl": 0.65, "legr": 0.05, "br": 0.3, "bl": 1.7,
		"neck": 0.0, "head_r": 0.17, "head_len": 1.8, "ears": "long", "tail": "bushy", "tail_col": Color("5a5a60"), "speed": 2.4, "radius": 16.0})

static func _ostrich(r: Node3D) -> void:
	var dark := Color("2a2622")
	_ellipsoid(r, 0.4, Vector3(0.85, 0.95, 1.3), Vector3(0, 1.25, 0), dark)
	_ellipsoid(r, 0.25, Vector3(0.6, 0.5, 1.0), Vector3(0, 1.15, -0.5), Color("e8e4dc"))
	for s in [-1, 1]:
		_leg(r, Vector3(0.14 * s, 1.1, 0.0), 1.1, 0.045, Color("d8b8a0"), r.legs)
	_part(r, _cyl(0.04, 0.06, 1.0), Vector3(0, 1.9, 0.28), Color("d8b8a0"), Vector3(deg_to_rad(12), 0, 0))
	_ellipsoid(r, 0.1, Vector3(0.9, 0.8, 1.4), Vector3(0, 2.45, 0.4), Color("d8b8a0"))
	_part(r, _cyl(0.0, 0.03, 0.12), Vector3(0, 2.44, 0.6), Color("e8c060"), Vector3(deg_to_rad(90), 0, 0))
	r.speed = 2.6
	r.radius = 16.0

## Flying bird: body colour, wing colour, scale, (unused span), flap-rate factor.
static func _bird(r: Node3D, body: Color, wing: Color, sc: float, _span: float, flap: float) -> void:
	var h := Node3D.new()
	h.scale = Vector3.ONE * sc
	r.add_child(h)
	_ellipsoid(h, 0.13, Vector3(0.8, 0.8, 1.6), Vector3.ZERO, body)
	_ellipsoid(h, 0.07, Vector3.ONE, Vector3(0, 0.05, 0.2), body.lightened(0.1))
	_part(h, _cyl(0.0, 0.025, 0.07), Vector3(0, 0.03, 0.28), Color("d8a038"), Vector3(deg_to_rad(90), 0, 0))
	_part(h, _box(0.12, 0.02, 0.22), Vector3(0, 0, -0.26), body.darkened(0.1))
	for s in [-1, 1]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.07 * s, 0.04, 0)
		h.add_child(pivot)
		_part(pivot, _box(0.6, 0.015, 0.24), Vector3(0.3 * s, 0, 0), wing)
		r.wings.append(pivot)
	r.is_bird = true
	r.radius = 22.0
	r.flap = flap

static func _lion(r: Node3D) -> void:
	var tan := Color("c99a52")
	var dark := Color("5a3a1c")
	_ellipsoid(r, 0.5, Vector3(0.85, 0.8, 1.6), Vector3(0, 1.0, 0), tan)
	_ellipsoid(r, 0.5, Vector3(1.1, 1.1, 0.8), Vector3(0, 1.25, 0.72), dark)  # mane
	_ellipsoid(r, 0.3, Vector3(0.95, 0.9, 1.0), Vector3(0, 1.2, 1.0), tan)  # head
	_ellipsoid(r, 0.08, Vector3(1, 0.8, 1.2), Vector3(0, 1.1, 1.27), Color("2a1a10"))  # nose
	for s in [-1, 1]:
		_ellipsoid(r, 0.07, Vector3(1, 1, 0.6), Vector3(0.18 * s, 1.5, 0.95), tan)
	for p in [Vector3(0.28, 0.85, 0.55), Vector3(-0.28, 0.85, 0.55), Vector3(0.28, 0.85, -0.55), Vector3(-0.28, 0.85, -0.55)]:
		_leg(r, p, 0.85, 0.11, tan, r.legs)
	var tail := _part(r, _cyl(0.04, 0.05, 0.9), Vector3(0, 1.0, -0.95), tan, Vector3(deg_to_rad(-60), 0, 0))
	_ellipsoid(r, 0.1, Vector3(1, 1, 1.3), Vector3(0, 0.62, -1.3), dark)
	r.speed = 1.6
	r.radius = 12.0

static func _sheep(r: Node3D) -> void:
	var wool := Color("efe9dc")
	var face := Color("2f2a28")
	_ellipsoid(r, 0.5, Vector3(0.95, 0.9, 1.3), Vector3(0, 0.78, 0), wool)
	for o in [Vector3(0.25, 1.05, 0.2), Vector3(-0.25, 1.05, 0.1), Vector3(0, 1.1, -0.3), Vector3(0.28, 0.85, -0.45), Vector3(-0.28, 0.85, -0.4)]:
		_ellipsoid(r, 0.28, Vector3.ONE, o, wool)
	_ellipsoid(r, 0.2, Vector3(0.9, 1.0, 1.2), Vector3(0, 0.95, 0.72), face)
	for s in [-1, 1]:
		_ellipsoid(r, 0.07, Vector3(1.4, 0.5, 0.8), Vector3(0.2 * s, 1.0, 0.68), face)
	for p in [Vector3(0.2, 0.5, 0.4), Vector3(-0.2, 0.5, 0.4), Vector3(0.2, 0.5, -0.4), Vector3(-0.2, 0.5, -0.4)]:
		_leg(r, p, 0.5, 0.045, face, r.legs)
	r.speed = 1.0
	r.radius = 10.0

static func _cow(r: Node3D) -> void:
	var hide := Color("f1ece4")
	var patch := Color("2c2522")
	_part(r, _box(0.8, 0.8, 1.6), Vector3(0, 1.05, 0), hide)
	_part(r, _box(0.5, 0.3, 0.5), Vector3(0.28, 1.25, 0.2), patch)
	_part(r, _box(0.5, 0.3, 0.5), Vector3(-0.3, 1.3, -0.35), patch)
	_part(r, _box(0.7, 0.62, 0.6), Vector3(0, 1.2, 0.95), hide)
	_part(r, _box(0.34, 0.3, 0.3), Vector3(0, 1.1, 1.3), Color("d9a89a"))
	for s in [-1, 1]:
		_part(r, _cyl(0.02, 0.04, 0.28), Vector3(0.28 * s, 1.58, 0.9), Color("e8dcc0"), Vector3(0, 0, deg_to_rad(40 * s)))
		_part(r, _box(0.16, 0.08, 0.22), Vector3(0.42 * s, 1.42, 0.85), hide)
	for p in [Vector3(0.28, 0.7, 0.6), Vector3(-0.28, 0.7, 0.6), Vector3(0.28, 0.7, -0.6), Vector3(-0.28, 0.7, -0.6)]:
		_leg(r, p, 0.7, 0.09, hide, r.legs)
	_part(r, _cyl(0.025, 0.03, 0.8), Vector3(0, 0.95, -0.85), patch, Vector3(deg_to_rad(15), 0, 0))
	r.speed = 0.9
	r.radius = 12.0

static func _deer(r: Node3D) -> void:
	var fur := Color("a8733a")
	var belly := Color("e4cfa8")
	_ellipsoid(r, 0.4, Vector3(0.75, 0.85, 1.7), Vector3(0, 1.25, 0), fur)
	_ellipsoid(r, 0.3, Vector3(0.6, 0.5, 1.2), Vector3(0, 1.05, 0.05), belly)
	_part(r, _cyl(0.09, 0.14, 0.75), Vector3(0, 1.7, 0.5), fur, Vector3(deg_to_rad(35), 0, 0))
	_ellipsoid(r, 0.16, Vector3(0.8, 0.85, 1.5), Vector3(0, 2.1, 0.75), fur)
	_ellipsoid(r, 0.04, Vector3.ONE, Vector3(0, 2.07, 0.97), Color("201510"))
	for s in [-1, 1]:
		_ellipsoid(r, 0.07, Vector3(0.5, 1.3, 0.8), Vector3(0.12 * s, 2.25, 0.68), fur)
		var a := _part(r, _cyl(0.012, 0.025, 0.5), Vector3(0.1 * s, 2.45, 0.68), Color("5c4630"), Vector3(0, 0, deg_to_rad(-25 * s)))
		_part(r, _cyl(0.01, 0.018, 0.3), Vector3(0.22 * s, 2.55, 0.74), Color("5c4630"), Vector3(deg_to_rad(-25), 0, deg_to_rad(-30 * s)))
	for p in [Vector3(0.18, 1.0, 0.5), Vector3(-0.18, 1.0, 0.5), Vector3(0.18, 1.0, -0.5), Vector3(-0.18, 1.0, -0.5)]:
		_leg(r, p, 1.0, 0.045, Color("6b4a28"), r.legs)
	_ellipsoid(r, 0.08, Vector3(0.8, 1.2, 0.8), Vector3(0, 1.35, -0.85), belly)
	r.speed = 2.2
	r.radius = 16.0

static func _dove(r: Node3D) -> void:
	var white := Color("f7f7f2")
	# Built at 2.2x so a flying dove is clearly visible from the ground.
	var h := Node3D.new()
	h.scale = Vector3.ONE * 2.2
	r.add_child(h)
	_ellipsoid(h, 0.13, Vector3(0.8, 0.8, 1.6), Vector3.ZERO, white)
	_ellipsoid(h, 0.07, Vector3.ONE, Vector3(0, 0.05, 0.2), white)
	_part(h, _cyl(0.0, 0.02, 0.06), Vector3(0, 0.04, 0.28), Color("e8a24a"), Vector3(deg_to_rad(90), 0, 0))
	_part(h, _box(0.12, 0.02, 0.2), Vector3(0, 0, -0.25), white)
	for s in [-1, 1]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.07 * s, 0.04, 0)
		h.add_child(pivot)
		_part(pivot, _box(0.5, 0.015, 0.22), Vector3(0.25 * s, 0, 0), white)
		r.wings.append(pivot)
	r.is_bird = true
	r.radius = 16.0
