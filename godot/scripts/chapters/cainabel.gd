extends RefCounted
## Cain & Abel (Genesis 4), set EAST of Eden: dry farmland instead of the lush garden. Cain tills a wheat field, Abel keeps a
## flock in a fenced pasture, and an altar of stones stands between them. The garden's gate is shut behind a flaming sword.
## Both brothers are real characters (their own models, different from Adam and Eve) who act out the story.

const Terrain := preload("res://scripts/terrain.gd")
const Npc := preload("res://scripts/npc.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")

var eve: Node3D
var cain: Node3D
var abel: Node3D
var altar: Vector3
var cain_field: Vector3
var abel_field: Vector3
var _pile: Node3D          # Cain's offering
var _lamb: Node3D          # Abel's offering
var _lamb_light: OmniLight3D
var _flame: MeshInstance3D
var _sword: Node3D
var _done := {}
var _wheat_mat: StandardMaterial3D
var _basket: Node3D        # Cain's offering, carried beside him until he sets it on the altar
var _blood: Node3D
var _blood_light: OmniLight3D
var _fruits: Array = []    # pickable fruit in Cain's orchard
var _orchard := Vector3.ZERO
var _people: Array = []    # the multiplying generations

# ---------------------------------------------------------------- building the place

var _sites: Array = []   # places already taken, so the altar, field and pasture never overlap

func _flat(cx: float, cz: float, reach := 30.0, gap := 22.0) -> Vector3:
	var r := 0.0
	while r <= reach:
		for k in 12:
			var a := k * TAU / 12.0
			var x := cx + cos(a) * r
			var z := cz + sin(a) * r
			var h := Terrain.height(x, z)
			if h < Terrain.WATER_LEVEL + 1.4:
				continue
			var near := false
			for s in _sites:
				if Vector2(x - s.x, z - s.z).length() < gap:
					near = true
			if near:
				continue
			var ok := true
			for o in [Vector2(7, 0), Vector2(-7, 0), Vector2(0, 7), Vector2(0, -7)]:
				if absf(Terrain.height(x + o.x, z + o.y) - h) > 0.7 or Terrain.height(x + o.x, z + o.y) < Terrain.WATER_LEVEL + 1.0:
					ok = false
					break
			if ok:
				var site := Vector3(x, h, z)
				_sites.append(site)
				return site
		r += 4.0
	var fallback := Vector3(cx, Terrain.height(cx, cz), cz)
	_sites.append(fallback)
	return fallback

func _mat(c: Color, rough := 0.95, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, col: Color, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation.y = rot_y
	mi.material_override = _mat(col)
	parent.add_child(mi)
	return mi

func build(ch) -> void:
	# --- the layout: altar ahead of the camera, Cain's field on the left, Abel's pasture on the right
	altar = _flat(0.0, 18.0, 30.0)
	cain_field = _flat(32.0, 24.0, 50.0)
	abel_field = _flat(-32.0, 24.0, 50.0)
	_build_altar(ch)
	_build_field(ch, cain_field)
	_build_pasture(ch, abel_field)
	_build_orchard(ch, _flat(cain_field.x + 4.0, cain_field.z - 22.0, 25.0, 12.0))
	_build_gate(ch)
	ch.goal_override = {"pos": altar, "kind": "none"}   # the 'walk to the altar' goal ends at the real altar

	# Abel's flock graze in his pasture; there are no lions, elephants or doves out here
	var n := 0
	for a in ch.fauna_root.get_children():
		var ang := n * 2.4
		var p := abel_field + Vector3(cos(ang) * 3.5, 0, sin(ang) * 3.0)
		p.y = Terrain.height(p.x, p.z)
		a.position = p
		a.home = p
		a.radius = 4.5
		n += 1

	# --- the family
	eve = Npc.spawn(ch, "res://assets/characters/eve.fbx", ch.player.global_position + Vector3(-2.2, 0, 1.0))
	eve.target = ch.player
	eve.follow = false      # Eve stays at home with Adam; she does not trail after Cain
	cain = ch.player      # YOU are Cain (a young man in a linen tunic), not Adam
	abel = Npc.spawn(ch, "res://assets/characters/abel.fbx", abel_field + Vector3(-2, 0, 0))
	abel.target = ch.player
	_hide(abel)   # he is born in the first beats; he appears (grown) at "Abel was a keeper of sheep"

## Pins for the map: where everything is.
func map_pins(_ch) -> Array:
	var out: Array = [
		{"pos": altar, "col": Color("e6c27a"), "kind": "place", "label": "Altar of stones"},
		{"pos": cain_field, "col": Color("d6b14a"), "kind": "place", "label": "Cain's field"},
		{"pos": _orchard, "col": Color("d63c28"), "kind": "place", "label": "Orchard"},
		{"pos": abel_field, "col": Color("f3f0e4"), "kind": "place", "label": "Abel's flock"},
		{"pos": _gate, "col": Color("ff8a3a"), "kind": "place", "label": "Eden (closed)"},
	]
	for n in [eve, abel]:
		if n and is_instance_valid(n) and n.visible:
			out.append({"pos": (n as Node3D).global_position, "col": Color("7fd0ff"), "kind": "person", "label": "Eve" if n == eve else "Abel"})
	for p in _people:
		if is_instance_valid(p) and p.visible:
			out.append({"pos": (p as Node3D).global_position, "col": Color("c9a06a"), "kind": "person", "label": ""})
	return out

var _gate := Vector3.ZERO

func _hide(n: Node3D) -> void:
	n.set_meta("full", n.model.scale)
	n.model.scale = n.model.scale * 0.001
	n.visible = false

func _appear(ch, n: Node3D) -> void:
	n.visible = true
	var full: Vector3 = n.get_meta("full")
	ch.create_tween().tween_property(n.model, "scale", full, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _build_altar(ch) -> void:
	var root := Node3D.new()
	root.position = altar
	ch.add_child(root)
	for i in 3:
		var st := _box(root, Vector3(3.4 - i * 0.9, 0.5, 2.6 - i * 0.6), Vector3(0, 0.25 + i * 0.5, 0), Color("8d877a").darkened(i * 0.07), i * 0.22)
	for i in 10:   # a ring of rough stones around the base
		var a := i * TAU / 10.0
		var s := _box(root, Vector3(0.7, 0.5 + (i % 3) * 0.2, 0.6), Vector3(cos(a) * 3.2, 0.3, sin(a) * 3.2), Color("7f796c").darkened((i % 4) * 0.05), a)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.2, 1.4, 2.4)
	cs.shape = bs
	cs.position.y = 0.7
	body.add_child(cs)
	root.add_child(body)
	# the altar fire, unlit until the offerings
	_flame = MeshInstance3D.new()
	var fc := CylinderMesh.new()
	fc.top_radius = 0.0
	fc.bottom_radius = 0.28
	fc.height = 0.9
	_flame.mesh = fc
	_flame.position = Vector3(0, 1.95, 0)
	_flame.material_override = _mat(Color(1.0, 0.55, 0.15), 0.5, 4.0)
	_flame.visible = false
	root.add_child(_flame)
	_lamb_light = OmniLight3D.new()
	_lamb_light.position = Vector3(0, 2.4, 0)
	_lamb_light.light_color = Color(1.0, 0.7, 0.35)
	_lamb_light.light_energy = 0.0
	_lamb_light.omni_range = 12.0
	root.add_child(_lamb_light)

func _build_field(ch, c: Vector3) -> void:
	# tilled soil ridges with golden wheat (Cain: "a tiller of the ground")
	var soil := Node3D.new()
	soil.position = c
	ch.add_child(soil)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var rows := 7
	var stalks: Array = []
	for r in rows:
		var z := (r - (rows - 1) * 0.5) * 1.5
		_box(soil, Vector3(12.0, 0.22, 0.8), Vector3(0, Terrain.height(c.x, c.z + z) - c.y + 0.08, z), Color("4a3622"))
		for k in 46:
			var x := -5.8 + k * 0.255 + rng.randf() * 0.1
			stalks.append(Vector3(x, Terrain.height(c.x + x, c.z + z) - c.y, z + rng.randf_range(-0.25, 0.25)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.04
	cm.height = 0.95
	cm.radial_segments = 4
	_wheat_mat = _mat(Color("c9a64a"), 0.8)
	cm.material = _wheat_mat
	mm.mesh = cm
	mm.instance_count = stalks.size()
	for i in stalks.size():
		var s: Vector3 = stalks[i]
		var b := Basis(Vector3(rng.randf_range(-0.12, 0.12), 0, rng.randf_range(-0.12, 0.12)).normalized(), rng.randf_range(0.0, 0.2))
		mm.set_instance_transform(i, Transform3D(b, Vector3(s.x, s.y + 0.5, s.z)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	soil.add_child(mi)
	# a stack of sheaves and a hoe-less tool shed corner
	for k in 3:
		var sheaf := Node3D.new()
		sheaf.position = Vector3(7.2 + k * 0.7, 0, -4.0 + k * 0.3)
		soil.add_child(sheaf)
		for j in 5:
			var cyl := MeshInstance3D.new()
			var c2 := CylinderMesh.new()
			c2.top_radius = 0.05
			c2.bottom_radius = 0.16
			c2.height = 1.1
			cyl.mesh = c2
			cyl.position = Vector3(cos(j * 1.3) * 0.12, 0.55, sin(j * 1.3) * 0.12)
			cyl.rotation = Vector3(sin(j) * 0.12, 0, cos(j) * 0.12)
			cyl.material_override = _mat(Color("d1b04e"))
			sheaf.add_child(cyl)

func _build_pasture(ch, c: Vector3) -> void:
	# a fence of posts and rails around the flock (Abel: "a keeper of sheep")
	var fence := Node3D.new()
	fence.position = c
	ch.add_child(fence)
	var hx := 8.0
	var hz := 6.5
	var wood := Color("6b5238")
	var pts: Array = []
	var step := 2.0
	var x := -hx
	while x <= hx:
		pts.append(Vector2(x, -hz))
		pts.append(Vector2(x, hz))
		x += step
	var z := -hz + step
	while z < hz:
		pts.append(Vector2(-hx, z))
		pts.append(Vector2(hx, z))
		z += step
	for p in pts:
		var gy: float = Terrain.height(c.x + p.x, c.z + p.y) - c.y
		_box(fence, Vector3(0.14, 1.2, 0.14), Vector3(p.x, gy + 0.6, p.y), wood)
	for side in [[Vector3(0, 0.45, -hz), 2 * hx, 0.0], [Vector3(0, 0.9, -hz), 2 * hx, 0.0], [Vector3(0, 0.45, hz), 2 * hx, 0.0], [Vector3(0, 0.9, hz), 2 * hx, 0.0]]:
		var pos: Vector3 = side[0]
		var gy2: float = Terrain.height(c.x, c.z + pos.z) - c.y
		_box(fence, Vector3(side[1], 0.07, 0.07), Vector3(0, gy2 + pos.y, pos.z), wood)
	for side in [[Vector3(-hx, 0.45, 0), 0.0], [Vector3(-hx, 0.9, 0), 0.0], [Vector3(hx, 0.45, 0), 0.0], [Vector3(hx, 0.9, 0), 0.0]]:
		var pos2: Vector3 = side[0]
		var gy3: float = Terrain.height(c.x + pos2.x, c.z) - c.y
		_box(fence, Vector3(0.07, 0.07, 2 * hz), Vector3(pos2.x, gy3 + pos2.y, 0), wood)
	# a water trough
	_box(fence, Vector3(2.0, 0.5, 0.7), Vector3(-hx + 1.8, Terrain.height(c.x - hx + 1.8, c.z + hz - 1.2) - c.y + 0.25, hz - 1.2), Color("7a5f40"))

func _build_gate(ch) -> void:
	# The way back into Eden: two pillars, and a flaming sword that turns every way (Genesis 3:24).
	var g := _flat(46.0, 62.0, 40.0, 30.0)
	_gate = g
	var root := Node3D.new()
	root.position = g
	root.rotation.y = atan2(-g.x, -g.z)   # facing the player's start
	ch.add_child(root)
	for s in [-1, 1]:
		_box(root, Vector3(1.4, 8.0, 1.4), Vector3(4.0 * s, 4.0, 0), Color("a09a8a"))
		_box(root, Vector3(1.8, 0.5, 1.8), Vector3(4.0 * s, 8.2, 0), Color("b6b09e"))
	_box(root, Vector3(10.4, 1.0, 1.6), Vector3(0, 8.6, 0), Color("a09a8a"))
	_sword = Node3D.new()
	_sword.position = Vector3(0, 4.2, 0)
	root.add_child(_sword)
	var blade := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.35, 5.2, 0.06)
	blade.mesh = bm
	blade.material_override = _mat(Color(1.0, 0.55, 0.12), 0.4, 5.0)
	_sword.add_child(blade)
	var guard := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(1.6, 0.25, 0.1)
	guard.mesh = gm
	guard.position.y = -1.8
	guard.material_override = _mat(Color(1.0, 0.7, 0.2), 0.4, 4.0)
	_sword.add_child(guard)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 4.2, 1.0)
	light.light_color = Color(1.0, 0.6, 0.25)
	light.light_energy = 3.0
	light.omni_range = 26.0
	root.add_child(light)
	var sign := Label3D.new()
	sign.text = "EDEN\nthe way is closed"
	sign.font_size = 72
	sign.pixel_size = 0.014
	sign.position = Vector3(0, 10.4, 0.2)
	sign.modulate = Color(1.0, 0.9, 0.7)
	sign.outline_modulate = Color(0.2, 0.1, 0.0)
	sign.outline_size = 12
	root.add_child(sign)
	var spin: Tween = ch.create_tween().set_loops()
	spin.tween_property(_sword, "rotation:y", TAU, 5.0).from(0.0)

# ---------------------------------------------------------------- the story

const Props := preload("res://scripts/props.gd")

func _fwd(ch) -> Vector3:
	return Vector3(-sin(ch.player.yaw), 0, -cos(ch.player.yaw))

## Play a clip on the player (you are Cain) even while the story has movement locked, then hand control back.
func _act(ch, clip: String, secs: float) -> void:
	ch.player.force_anim(clip, 0.25)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(secs)
	tw.tween_callback(ch.player.release_anim)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if b.get("character", "") == "God":
		_presence(ch)
	if t.contains("I have gotten a man"):
		eve.gesture("talk")
	elif t.contains("keeper of sheep") and not _done.has("born"):
		_done["born"] = true
		_appear(ch, abel)
		Sfx.play_chime(ch)
		abel.gesture("wave")
	elif t.contains("brought of the fruit of the ground") and not _done.has("co"):
		_done["co"] = true
		_gather(ch)
	elif t.contains("he also brought of the firstlings") and not _done.has("ao"):
		_done["ao"] = true
		abel.walk_to(altar + Vector3(-2.4, 0, 0.8))
		abel.arrived.connect(_abel_offers.bind(ch), CONNECT_ONE_SHOT)
	elif t.contains("had respect unto Abel"):
		_present(ch)       # in case the player has not walked up yet, the offering is set on the altar now
		_accepted(ch)
	elif t.contains("not respect"):
		_rejected(ch)
	elif t.contains("very wroth"):
		ch.set_weather("cloudy")
		_act(ch, "angry", 3.2)
	elif t.contains("Cain talked with Abel"):
		abel.follow = false
		abel.target = ch.player
		abel.walk_to(ch.player.global_position + _fwd(ch) * 3.0, 2.2)
	elif t.contains("rose up against Abel"):
		ch.set_weather("rain")
		_strike(ch)
	elif t.contains("I know not"):
		_act(ch, "talk", 2.5)
	elif t.contains("voice of thy brother"):
		ch.set_weather("mist")
		_blood_cries()
	elif t.contains("not henceforth yield") or t.contains("tillest the ground"):
		_wither(ch)
	elif t.contains("set a mark upon Cain"):
		_mark(ch)
	elif t.contains("went out from the presence"):
		_to_nod(ch)
	elif t.contains("bare a son, and called his name Seth"):
		ch.set_weather("clear")
		eve.gesture("talk")
	elif t.contains("men began to multiply"):
		_multiply(ch)
	elif t.contains("wickedness of man was great"):
		ch.set_weather("cloudy")
		_fighting(ch, false)
	elif t.contains("filled with violence"):
		ch.set_weather("storm")
		_fighting(ch, true)
	elif t.contains("repented the Lord"):
		ch.set_weather("rain")
		_calm()
	elif t.contains("Noah found grace"):
		_noah_glow(ch)

# ---------------------------------------------------------------- the offerings

## Cain's orchard, beside his field: fruiting bushes he picks from for the offering ("the fruit of the ground").
func _build_orchard(ch, c: Vector3) -> void:
	_orchard = c
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var cols := [Color("d63c28"), Color("e0a020"), Color("8a2f6a"), Color("e8c040"), Color("c85a1c")]
	for k in 7:
		var x := (k - 3) * 2.3
		var bush := Node3D.new()
		bush.position = Vector3(c.x + x, 0, c.z + absf(x) * 0.25)
		bush.position.y = Terrain.height(bush.position.x, bush.position.z)
		ch.add_child(bush)
		var leaf := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 1.5
		leaf.mesh = sm
		leaf.position.y = 0.7
		leaf.material_override = _mat(Color("4f7a2c").darkened(0.1 * (k % 3)))
		bush.add_child(leaf)
		for j in 6:
			var a := rng.randf() * TAU
			var fm := SphereMesh.new()
			fm.radius = 0.14
			fm.height = 0.28
			fm.radial_segments = 8
			fm.rings = 4
			var f := MeshInstance3D.new()
			f.mesh = fm
			f.position = Vector3(cos(a) * 0.92, 0.7 + rng.randf_range(-0.2, 0.35), sin(a) * 0.92)
			f.material_override = _mat(cols[(k + j) % cols.size()], 0.45)
			bush.add_child(f)
			_fruits.append(f)
	var sign := Label3D.new()
	sign.text = "Cain's orchard"
	sign.font_size = 48
	sign.pixel_size = 0.006
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.position = c + Vector3(0, 3.2, 0)
	sign.modulate = Color(1.0, 0.92, 0.7)
	sign.outline_modulate = Color(0.2, 0.1, 0.0)
	sign.outline_size = 10
	ch.add_child(sign)

## "Cain brought of the fruit of the ground": you are taken to the orchard, pick the fruit and carry the basket in your arms.
func _gather(ch) -> void:
	await ch.hud.fade_out(0.5).finished
	var pos := _orchard + Vector3(0, 0, -4.2)
	pos.y = Terrain.height(pos.x, pos.z) + 0.4
	ch.player.global_position = pos
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = PI                                   # facing the bushes
	ch.player.pitch = 0.32
	_basket = Node3D.new()
	ch.player.pivot.add_child(_basket)                   # held in front of your chest: it moves with you
	_basket.position = Vector3(0, 0.15, 0.62)
	var wick := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.38
	cy.bottom_radius = 0.28
	cy.height = 0.3
	wick.mesh = cy
	wick.position.y = 0.0
	wick.material_override = _mat(Color("9a7440"))
	_basket.add_child(wick)
	ch.hud.fade_in(0.6)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(1.0)
	var n := mini(12, _fruits.size())
	for i in n:
		tw.tween_interval(0.38)
		tw.tween_callback(_pick.bind(ch, i * 3 % _fruits.size()))
	tw.tween_interval(0.8)
	tw.tween_callback(_basket_done.bind(ch))

func _pick(ch, idx: int) -> void:
	var src: MeshInstance3D = _fruits[idx]
	if not src.visible:
		return
	var fly := MeshInstance3D.new()          # the fruit flies from the bush into the basket
	fly.mesh = src.mesh
	fly.material_override = src.material_override
	ch.add_child(fly)
	fly.global_position = src.global_position
	src.visible = false
	var dest: Vector3 = _basket.global_position + Vector3(0, 0.2, 0)
	var tw: Tween = ch.create_tween()
	tw.tween_property(fly, "global_position", dest, 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		fly.queue_free()
		var k := _basket.get_child_count()
		var f := MeshInstance3D.new()
		f.mesh = src.mesh
		f.material_override = src.material_override
		f.position = Vector3(cos(k * 1.9) * 0.2, 0.18 + (k % 3) * 0.06, sin(k * 1.9) * 0.2)
		_basket.add_child(f))

func _basket_done(ch) -> void:
	for j in 5:    # a bundle of grain laid across the top
		var cyl := MeshInstance3D.new()
		var c2 := CylinderMesh.new()
		c2.top_radius = 0.025
		c2.bottom_radius = 0.05
		c2.height = 0.8
		cyl.mesh = c2
		cyl.position = Vector3(-0.1 + j * 0.05, 0.42, 0.0)
		cyl.rotation.z = -0.4 + j * 0.15
		cyl.material_override = _mat(Color("d1b04e"))
		_basket.add_child(cyl)
	Sfx.play_chime(ch)
	Props.bubble(_basket, "Carry the fruit to the altar", 5.0, 1.1)

## The player walked to the altar (the quest goal): set the offering on it and pray.
func on_marker(ch, _idx: int) -> void:
	_present(ch)

func _present(ch) -> void:
	if _pile != null or _basket == null:
		return
	_pile = _basket
	_basket.reparent(ch, true)           # set it down: it leaves your arms and rises onto the altar
	var to: Vector3 = altar + Vector3(0.7, 1.5, 0.2)
	var tw: Tween = ch.create_tween().set_parallel(true)
	tw.tween_property(_pile, "position", to, 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_pile, "scale", Vector3.ONE, 1.6)
	_act(ch, "pray", 3.5)

func _abel_offers(ch) -> void:
	_lamb = Fauna.create("sheep")
	_lamb.set_process(false)
	_lamb.position = altar + Vector3(-0.8, 1.55, 0.2)
	_lamb.rotation.y = -0.5
	ch.add_child(_lamb)
	_lamb.scale = Vector3.ONE * 0.01
	ch.create_tween().tween_property(_lamb, "scale", Vector3.ONE * 0.55, 0.8).set_trans(Tween.TRANS_BACK)
	Props.bubble(_lamb, "Abel's offering: the firstlings of his flock", 6.0, 2.6)
	abel.gesture("pray")

func _accepted(ch) -> void:
	_flame.visible = true
	Sfx.play_chime(ch)
	ch.create_tween().tween_property(_lamb_light, "light_energy", 3.5, 2.0)
	abel.gesture("wave")

func _rejected(_ch) -> void:
	# Cain's offering is passed over: the light stays on Abel's side and the grain greys.
	if _pile:
		for c in _pile.get_children():
			if c is MeshInstance3D:
				var m := (c as MeshInstance3D).material_override as StandardMaterial3D
				if m:
					m.albedo_color = m.albedo_color.lerp(Color("55524a"), 0.75)
			elif c is OmniLight3D:
				(c as OmniLight3D).light_energy = 0.0

# ---------------------------------------------------------------- the murder

func _strike(ch) -> void:
	# the brothers are in the field; Cain (you) turns on Abel: a blow, and Abel falls and does not rise.
	var d: Vector3 = abel.global_position - ch.player.global_position
	if d.length() > 4.0:
		abel.global_position = ch.player.global_position + _fwd(ch) * 2.0
	_act(ch, "punch", 2.0)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(0.7)
	tw.tween_callback(func():
		abel.target = null
		abel.hold("dying")
		_spill(ch, abel.global_position)
		ch.hud.set_veil(0.4, 2.5))

## Abel's blood soaks into the ground: a dark pool that spreads, with a few splashes.
func _spill(ch, at: Vector3) -> void:
	_blood = Node3D.new()
	_blood.position = Vector3(at.x, Terrain.height(at.x, at.z) + 0.04, at.z)
	ch.add_child(_blood)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.26, 0.0, 0.01)
	bm.roughness = 0.2
	bm.metallic_specular = 0.25
	bm.emission_enabled = true
	bm.emission = Color(0.25, 0.0, 0.0)
	bm.emission_energy_multiplier = 0.25
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 7:
		var disc := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 1.0
		cm.bottom_radius = 1.0
		cm.height = 0.02
		cm.radial_segments = 20
		disc.mesh = cm
		disc.material_override = bm
		disc.position = Vector3(rng.randf_range(-0.5, 0.5), 0.0, rng.randf_range(-0.5, 0.5)) if i > 0 else Vector3.ZERO
		disc.scale = Vector3(0.05, 1.0, 0.05)
		_blood.add_child(disc)
		var r: float = 0.9 if i == 0 else rng.randf_range(0.2, 0.45)
		ch.create_tween().tween_property(disc, "scale", Vector3(r, 1.0, r), 5.0 + i * 0.4).set_trans(Tween.TRANS_SINE)
	_blood_light = OmniLight3D.new()
	_blood_light.position.y = 0.6
	_blood_light.light_color = Color(0.9, 0.1, 0.05)
	_blood_light.light_energy = 0.0
	_blood_light.omni_range = 4.0
	_blood.add_child(_blood_light)
	ch.create_tween().tween_property(_blood_light, "light_energy", 0.4, 4.0)

## "The voice of thy brother's blood crieth unto me from the ground": the pool swells and pulses red.
func _blood_cries() -> void:
	if _blood == null:
		return
	for c in _blood.get_children():
		if c is MeshInstance3D:
			var cm := c as MeshInstance3D
			_blood.create_tween().tween_property(cm, "scale", cm.scale * 2.0, 3.0)
	var tw: Tween = _blood.create_tween().set_loops()
	tw.tween_property(_blood_light, "light_energy", 1.6, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_blood_light, "light_energy", 0.3, 0.9).set_trans(Tween.TRANS_SINE)

## "It shall not henceforth yield unto thee her strength": the wheat withers and greys.
func _wither(ch) -> void:
	if _done.has("wither"):
		return
	_done["wither"] = true
	var tw: Tween = ch.create_tween()
	tw.tween_property(_wheat_mat, "albedo_color", Color("4d463a"), 6.0)

## The mark of Cain: a soft glowing sign over your brow.
func _mark(ch) -> void:
	ch.hud.set_veil(0.0, 3.0)
	var m := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	m.mesh = sm
	m.material_override = _mat(Color(1.0, 0.82, 0.35), 0.3, 6.0)
	m.position = Vector3(0, 2.15, 0.0)
	m.scale = Vector3.ONE * 0.01
	ch.player.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.8, 0.4)
	l.light_energy = 1.5
	l.omni_range = 5.0
	m.add_child(l)
	var tw: Tween = ch.create_tween()
	tw.tween_property(m, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(14.0)
	tw.tween_property(m, "scale", Vector3.ONE * 0.01, 1.5)
	tw.tween_callback(m.queue_free)
	Sfx.play_chime(ch)

# ---------------------------------------------------------------- the land of Nod and the generations

var _nod := Vector3.ZERO
var _nod_ready := false

## "Cain went out from the presence of the Lord, and dwelt in the land of Nod": you are taken far to the east.
func _to_nod(ch) -> void:
	if _done.has("nod"):
		return
	_done["nod"] = true
	await ch.hud.fade_out(0.8).finished
	_nod = _flat(-70.0, 70.0, 60.0, 25.0)
	ch.player.global_position = _nod + Vector3(0, 0.6, 0)
	ch.player.velocity = Vector3.ZERO
	_nod_ready = true
	ch.player.yaw = PI * 0.75
	ch.hud.set_veil(0.0, 0.1)
	abel.visible = false
	ch.set_weather("cloudy")
	var sign := Label3D.new()
	sign.text = "The land of Nod\neast of Eden"
	sign.font_size = 64
	sign.pixel_size = 0.0065
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.position = _nod + _fwd(ch) * 22.0 + Vector3(0, 7.0, 0)
	sign.modulate = Color(1.0, 0.9, 0.7)
	sign.outline_modulate = Color(0.2, 0.1, 0.0)
	sign.outline_size = 12
	ch.add_child(sign)
	ch.hud.fade_in(1.2)

func _adam_returns(ch) -> void:
	if _done.has("adam"):
		return
	_done["adam"] = true
	var p: Vector3 = ch.player.global_position + _fwd(ch) * 4.0 + Vector3(1.5, 0, 0)
	p.y = Terrain.height(p.x, p.z)
	var adam: Node3D = Npc.spawn(ch, "res://assets/characters/adam.fbx", p)
	adam.target = ch.player
	adam.gesture("wave")

const City := preload("res://scripts/city.gd")
const FOLK := ["abel", "builder", "isaac", "eve", "nimrod", "eve", "cain", "abel", "eve", "builder", "isaac", "eve", "cain", "eve", "builder", "abel"]
var _houses: Array = []

## "When men began to multiply on the face of the earth": families appear around you, one after another, with huts rising
## among them, and set about their days.
func _multiply(ch) -> void:
	if _done.has("multiply"):
		return
	_done["multiply"] = true
	while _done.has("nod") and not _nod_ready:     # the move to Nod is still fading in
		if not is_instance_valid(ch) or not ch.is_inside_tree():
			return
		await ch.get_tree().process_frame
	if not is_instance_valid(ch):
		return
	var centre := _dry_centre(ch)
	var d: Vector3 = centre - ch.player.global_position
	ch.player.yaw = atan2(-d.x, -d.z)      # turn to face the gathering crowd
	Sfx.play_chime(ch)
	# the city of Enoch rises piece by piece (plaza, streets, well, houses, stalls, the feasting table, fires, towers)...
	var city: Dictionary = City.build(ch, centre, atan2(centre.z - ch.player.global_position.z, centre.x - ch.player.global_position.x), ch.player.global_position)
	_houses = city["houses"]
	var pieces: Array = city["pieces"]
	for pc in pieces:
		(pc as Node3D).scale = Vector3.ONE * 0.01
	var rise: Tween = ch.create_tween()
	for k in pieces.size():
		rise.tween_interval(0.32)
		rise.tween_callback(_rise.bind(ch, pieces[k]))
		if k == 0:
			rise.tween_callback(_enoch_sign.bind(ch, centre))
	# ...while the people arrive and go about their lives
	var tw: Tween = ch.create_tween()
	for i in FOLK.size():
		tw.tween_interval(0.6)
		tw.tween_callback(_add_person.bind(ch, i, centre))

## The direction (within 18 m) with the most dry ground around it, so the crowd stands on land and not in the lake.
func _dry_centre(ch) -> Vector3:
	var pp: Vector3 = ch.player.global_position
	var best := pp
	var best_score := -1
	for k in 12:
		var a := k * TAU / 12.0
		var c := pp + Vector3(cos(a) * 18.0, 0, sin(a) * 18.0)
		var score := 0
		for j in 12:
			var b := j * TAU / 12.0
			for rr in [10.0, 20.0, 30.0]:
				if Terrain.height(c.x + cos(b) * rr, c.z + sin(b) * rr) > Terrain.WATER_LEVEL + 1.0:
					score += 1
		if score > best_score:
			best_score = score
			best = c
	best.y = Terrain.height(best.x, best.z)
	return best

func _add_person(ch, i: int, centre: Vector3) -> void:
	var ang := i * 2.399 + 0.5
	var rad := 3.0 + (i % 5) * 3.2
	var p := centre + Vector3(cos(ang) * rad, 0, sin(ang) * rad)
	if Terrain.height(p.x, p.z) < Terrain.WATER_LEVEL + 1.0:
		p = centre + Vector3(cos(ang) * 2.0, 0, sin(ang) * 2.0)
	p.y = Terrain.height(p.x, p.z)
	var n: Node3D = Npc.spawn(ch, "res://assets/characters/%s.fbx" % FOLK[i], p)
	n.set_meta("home", centre)
	_people.append(n)
	_hide(n)
	_appear(ch, n)
	n.target = null
	_wander(n)
	if n.has_signal("arrived"):
		n.arrived.connect(_wander.bind(n))

func _wander(n: Node3D) -> void:
	if not is_instance_valid(n) or n.get_meta("busy", false):
		return
	var home: Vector3 = n.get_meta("home")
	var p := home + Vector3(randf_range(-16, 16), 0, randf_range(-14, 14))
	p.y = Terrain.height(p.x, p.z)
	if p.y < Terrain.WATER_LEVEL + 1.0:
		p = home
	n.walk_to(p, randf_range(1.1, 1.8))

func _rise(ch, piece: Node3D) -> void:
	if is_instance_valid(piece):
		ch.create_tween().tween_property(piece, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _enoch_sign(ch, centre: Vector3) -> void:
	var sign := Label3D.new()
	sign.text = "Enoch\nthe city of Cain"
	sign.font_size = 64
	sign.pixel_size = 0.012
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.position = centre + Vector3(0, 13.0, 0)
	sign.modulate = Color(1.0, 0.9, 0.7)
	sign.outline_modulate = Color(0.2, 0.1, 0.0)
	sign.outline_size = 12
	ch.add_child(sign)

func _add_hut(ch, k: int, centre: Vector3) -> void:
	var ang := k * 1.9 + 2.2
	var p := centre + Vector3(cos(ang) * 13.0, 0, sin(ang) * 11.0)
	p.y = Terrain.height(p.x, p.z)
	if p.y < Terrain.WATER_LEVEL + 1.2:
		return
	var hut := Props.tent(ch, p, ang, [Color("7d6a52"), Color("8a7358"), Color("6f5c46"), Color("86694a")][k % 4])
	hut.scale = Vector3.ONE * 0.01
	ch.create_tween().tween_property(hut, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_BACK)

## Wickedness and violence: the people turn on one another; some fall.
var _chref
func _fighting(ch, deadly: bool) -> void:
	_chref = ch
	if deadly:
		for k in mini(3, _houses.size()):
			var h: Node3D = _houses[(k * 3 + 1) % _houses.size()]
			Props.fire(h, Vector3(0, 3.8, 0), 2.4, 4.5)
	var i := 0
	for p in _people:
		if not is_instance_valid(p):
			continue
		p.set_meta("busy", true)
		p.target = null
		if deadly and i % 4 == 3:
			p.hold("dying")
			_spill(_chref, p.global_position)
		elif i % 2 == 0:
			p.gesture("punch")
		else:
			p.gesture("angry")
		i += 1

func _calm() -> void:
	for p in _people:
		if is_instance_valid(p):
			p.set_meta("busy", false)
			p.release()
			_wander(p)

## "But Noah found grace in the eyes of the Lord": a lone figure far off, lit from above.
func _noah_glow(ch) -> void:
	if _done.has("noah"):
		return
	_done["noah"] = true
	ch.set_weather("clear")
	var p: Vector3 = ch.player.global_position + _fwd(ch) * 26.0 + Vector3(6, 0, 0)
	p.y = Terrain.height(p.x, p.z)
	var noah: Node3D = Npc.spawn(ch, "res://assets/characters/elder.fbx", p)
	noah.target = ch.player
	noah.gesture("pray")
	var beam := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.4
	cm.bottom_radius = 1.4
	cm.height = 40.0
	beam.mesh = cm
	beam.position = p + Vector3(0, 20, 0)
	var bm := _mat(Color(1.0, 0.95, 0.75), 1.0, 2.0)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.albedo_color.a = 0.0
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.material_override = bm
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ch.add_child(beam)
	ch.create_tween().tween_property(bm, "albedo_color:a", 0.22, 3.0)
	Props.bubble(noah, "Noah", 6.0, 2.4)
	Sfx.play_chime(ch)

## The Lord speaks: a soft light settles over Cain (no tower, just a glow).
func _presence(ch) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.92, 0.7)
	l.light_energy = 0.0
	l.omni_range = 16.0
	l.position = ch.player.global_position + Vector3(0, 4.0, 1.0)
	ch.add_child(l)
	var tw: Tween = ch.create_tween()
	tw.tween_property(l, "light_energy", 4.0, 1.5)
	tw.tween_interval(2.0)
	tw.tween_property(l, "light_energy", 0.0, 2.0)
	tw.tween_callback(l.queue_free)
