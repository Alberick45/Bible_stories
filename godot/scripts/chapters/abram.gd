extends RefCounted
## Abram (Genesis 12 and 15): a night in Canaan. You are Abram, a rich man: a great camp of tents and fires, servants, a corral of flocks and
## camels, Lot's camp nearby, an altar to the Lord, and the promise of descendants as many as the stars. The land around is already full:
## the map is dotted with the villages and cities of the Canaanites.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Npc := preload("res://scripts/npc.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Fauna := preload("res://scripts/fauna.gd")
const World := preload("res://scripts/world.gd")
const Kit := preload("res://scripts/kit.gd")

const SERVANTS := ["abel", "builder", "isaac", "eve", "eve", "cain", "nimrod", "eve"]
const CANAAN := ["Sichem", "Hebron", "Sodom", "Gomorrah", "Salem", "Admah", "Zeboiim", "Hazor", "Gerar", "Beersheba", "Ai", "Damascus", "Bela", "Luz"]

var camp: Vector3
var lot_camp: Vector3
var corral: Vector3
var altar_pos: Vector3
var abram: Node3D   # you (Abram)
var lot: Node3D
var villages: Array = []
var homeland: Vector3
var _caravan: Array = []
var _altar: Node3D
var _taken: Array = []
var _done := {}
var _sky_stars: MultiMeshInstance3D

func build(ch) -> void:
	camp = Props.flat(_taken, 0.0, 26.0, 30.0, 20.0)
	corral = Props.flat(_taken, camp.x + 34.0, camp.z + 6.0, 30.0, 18.0)
	lot_camp = Props.flat(_taken, camp.x - 52.0, camp.z + 8.0, 35.0, 30.0)
	altar_pos = Props.flat(_taken, camp.x + 6.0, camp.z + 22.0, 30.0, 14.0)
	_build_camp(ch)
	_build_lot_camp(ch)
	_build_corral(ch)
	abram = ch.player
	# servants about the fires, going about their work
	for k in SERVANTS.size():
		var a := k * TAU / SERVANTS.size() + 0.4
		var p := camp + Vector3(cos(a) * 7.0, 0, sin(a) * 7.0)
		p.y = Terrain.height(p.x, p.z)
		var n: Node3D = Npc.spawn(ch, "res://assets/characters/%s.fbx" % SERVANTS[k], p)
		World.wander(n, camp)
	lot = Npc.spawn(ch, "res://assets/characters/abel.fbx", lot_camp + Vector3(3.0, 0, 3.0))
	lot.target = ch.player
	_build_homeland(ch)
	# the altar appears when Abram builds it
	_altar = Props.stone_altar(ch, altar_pos, 1.0)
	_altar.visible = false
	_altar.scale = Vector3.ONE * 0.01
	_build_stars(ch)
	# the land is full of people: villages and cities all over the map
	var avoid: Array = [Vector3.ZERO, camp, lot_camp, corral, altar_pos]
	villages = World.villages(ch, 13, 77, avoid, CANAAN, 5, 62.0, 56.0)
	# the goal: three stars to gaze at, scattered under the sky
	var pts: Array = []
	for i in 3:
		var a := -0.9 + i * 0.9
		var p := Vector3(sin(a) * (22.0 + i * 5.0), 0, 22.0 + cos(a) * 12.0 + i * 3.0)
		p.y = Terrain.height(p.x, p.z)
		pts.append(p)
	ch.goal_override = {"points": pts, "kind": "stars"}
	_crowds(ch)

## Abram's camp: a ring of tents, a great tent of his own, several fires, water jars, and crates.
func _build_camp(ch) -> void:
	var cols := [Color("7d6a52"), Color("8a7358"), Color("6f5c46"), Color("86694a"), Color("756146")]
	for i in 9:
		var a := i * TAU / 9.0 + 0.2
		var r := 14.0 + (i % 2) * 5.0
		var p := camp + Vector3(cos(a) * r, 0, sin(a) * r)
		p.y = Terrain.height(p.x, p.z)
		Props.tent(ch, p, atan2(-cos(a), -sin(a)) + PI, cols[i % cols.size()])
	var chief := Props.tent(ch, camp + Vector3(0, 0, -17.0) + Vector3(0, Terrain.height(camp.x, camp.z - 17.0) - camp.y, 0), 0.0, Color("9a8460"))
	chief.scale = Vector3.ONE * 1.7
	Props.fire(ch, camp, 1.5, 3.4)
	for i in 4:
		var a2 := i * TAU / 4.0 + 0.8
		var fp := camp + Vector3(cos(a2) * 10.0, 0, sin(a2) * 10.0)
		Props.fire(ch, Vector3(fp.x, Terrain.height(fp.x, fp.z), fp.z), 0.8, 1.8)
	for i in 8:
		var a3 := i * 0.9
		var jp := camp + Vector3(cos(a3) * 11.5, 0, sin(a3) * 11.5)
		var jar := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.25
		cm.bottom_radius = 0.38
		cm.height = 0.9
		jar.mesh = cm
		jar.position = Vector3(jp.x, Terrain.height(jp.x, jp.z) + 0.45, jp.z)
		jar.material_override = Props.mat(Color("a8683a"), 0.9)
		ch.add_child(jar)
	# sacks and crates of the caravan's goods
	for i in 10:
		var a4 := i * 0.63 + 0.3
		var cp := camp + Vector3(cos(a4) * 12.5, 0, sin(a4) * 12.5)
		Props.box(ch, Vector3(1.1, 0.9, 0.9), Vector3(cp.x, Terrain.height(cp.x, cp.z) + 0.45, cp.z), Color("6b5238"), a4)

func _build_lot_camp(ch) -> void:
	for i in 5:
		var a := i * TAU / 5.0
		var p := lot_camp + Vector3(cos(a) * 9.0, 0, sin(a) * 9.0)
		p.y = Terrain.height(p.x, p.z)
		Props.tent(ch, p, atan2(-cos(a), -sin(a)) + PI, Color("75604a"))
	Props.fire(ch, lot_camp, 1.0, 2.4)

## A fenced corral of sheep, goats and camels beside the camp.
func _build_corral(ch) -> void:
	var hx := 11.0
	var hz := 8.0
	var wood := Color("6b5238")
	var x := -hx
	while x <= hx:
		for zz in [-hz, hz]:
			var gy: float = Terrain.height(corral.x + x, corral.z + zz)
			Props.box(ch, Vector3(0.16, 1.3, 0.16), Vector3(corral.x + x, gy + 0.65, corral.z + zz), wood)
		x += 2.0
	var z := -hz + 2.0
	while z < hz:
		for xx in [-hx, hx]:
			var gy2: float = Terrain.height(corral.x + xx, corral.z + z)
			Props.box(ch, Vector3(0.16, 1.3, 0.16), Vector3(corral.x + xx, gy2 + 0.65, corral.z + z), wood)
		z += 2.0
	for yh in [0.5, 1.0]:
		for zz in [-hz, hz]:
			Props.box(ch, Vector3(2 * hx, 0.08, 0.08), Vector3(corral.x, Terrain.height(corral.x, corral.z + zz) + yh, corral.z + zz), wood)
		for xx in [-hx, hx]:
			Props.box(ch, Vector3(0.08, 0.08, 2 * hz), Vector3(corral.x + xx, Terrain.height(corral.x + xx, corral.z) + yh, corral.z), wood)
	# Abram's flocks: "he had sheep, and oxen, and he asses, and menservants, and maidservants, and she asses, and camels"
	var kinds := ["sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "goat", "goat", "goat", "goat", "goat", "cow", "cow", "cow", "camel", "camel", "camel", "horse"]
	# make room: the generic night fauna is moved into the corral too
	var n := 0
	for a in ch.fauna_root.get_children():
		var ang := n * 2.4
		var p := corral + Vector3(cos(ang) * 6.0, 0, sin(ang) * 4.0)
		p.y = Terrain.height(p.x, p.z)
		a.position = p
		a.home = p
		a.radius = 5.0
		n += 1
	for kd in kinds:
		var an: Node3D = Fauna.create(kd)
		var ang2 := n * 2.4
		var p2 := corral + Vector3(cos(ang2) * 7.0, 0, sin(ang2) * 4.5)
		p2.y = Terrain.height(p2.x, p2.z)
		an.position = p2
		ch.fauna_root.add_child(an)
		an.home = p2
		an.radius = 4.5
		n += 1

func _build_stars(ch) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := SphereMesh.new()
	sm.radius = 1.6
	sm.height = 3.2
	sm.radial_segments = 6
	sm.rings = 3
	var sx := Props.mat(Color(1.0, 0.96, 0.8), 1.0, 5.0)
	sx.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sx.disable_fog = true
	sm.material = sx
	mm.mesh = sm
	mm.instance_count = 700
	var rng := RandomNumberGenerator.new()
	rng.seed = 1215
	for i in 700:
		var u := rng.randf_range(0.06, 1.0)
		var th := rng.randf() * TAU
		var r := 700.0
		var dir := Vector3(cos(th) * sqrt(1.0 - u * u), u, sin(th) * sqrt(1.0 - u * u))
		var s := rng.randf_range(0.4, 1.3)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * s), dir * r))
	_sky_stars = MultiMeshInstance3D.new()
	_sky_stars.multimesh = mm
	_sky_stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky_stars.visible = false
	ch.add_child(_sky_stars)

## The chapter opens in Abram's own country (Haran): houses, his household packing camels. "So Abram departed" takes you to Canaan.
func _build_homeland(ch) -> void:
	homeland = Props.flat(_taken, 125.0, -125.0, 45.0, 45.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	World.village(ch, homeland, rng, 0, true)
	World.village(ch, Kit.ground(homeland + Vector3(-32, 0, 6)), rng, 1, true)
	Props.tent(ch, Kit.ground(homeland + Vector3(0, 0, -16)), 0.0, Color("8a7358"))
	for i in 6:        # the camels loaded for the journey
		var c: Node3D = Fauna.create("camel")
		var p := Kit.ground(homeland + Vector3(-5 + i * 2.6, 0, 11))
		c.position = p
		ch.fauna_root.add_child(c)
		c.home = p
		c.radius = 1.5
		c.discovered = true
		Props.box(c, Vector3(0.5, 0.3, 0.4), Vector3(0, 2.1, 0.1), Color("9b3b2a").darkened(0.1 * (i % 3)))
		_caravan.append(c)
	var wife := Kit.person(ch, "eve", homeland + Vector3(2, 0, -6), 1.0, {"tint": Color("bcd0ff")})
	wife.target = ch.player
	_caravan.append(wife)
	lot.global_position = Kit.ground(homeland + Vector3(-3, 0, 3))
	ch.player.global_position = Kit.ground(homeland + Vector3(0, 0, 5)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(homeland, camp)
	ch.player.pitch = 0.28

func _depart(ch) -> void:
	await ch.hud.fade_out(1.0).finished
	if not is_instance_valid(ch):
		return
	ch.hud.show_day("The road to Canaan", "")
	ch.player.global_position = Kit.ground(camp + Vector3(-4, 0, -28)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(camp + Vector3(-4, 0, -28), camp)
	ch.player.pitch = 0.3
	lot.global_position = Kit.ground(lot_camp + Vector3(3, 0, 3))
	await ch.get_tree().create_timer(1.6).timeout
	if is_instance_valid(ch):
		ch.hud.fade_in(1.6)

func map_pins(_ch) -> Array:
	var out: Array = [
		{"pos": homeland, "col": Color("b0a090"), "kind": "place", "label": "Haran (his country)"},
		{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Abram's camp"},
		{"pos": lot_camp, "col": Color("c9985a"), "kind": "place", "label": "Lot's camp"},
		{"pos": corral, "col": Color("f3f0e4"), "kind": "place", "label": "Flocks"},
		{"pos": altar_pos, "col": Color("e6c27a"), "kind": "place", "label": "Altar"},
	]
	out.append_array(villages)
	if lot and is_instance_valid(lot):
		out.append({"pos": (lot as Node3D).global_position, "col": Color("7fd0ff"), "kind": "person", "label": "Lot"})
	return out

func _act(ch, clip: String, secs: float) -> void:
	ch.player.force_anim(clip, 0.25)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(secs)
	tw.tween_callback(ch.player.release_anim)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("Get thee out of thy country"):
		_act(ch, "talk", 3.0)
	elif t.contains("So Abram departed") and not _done.has("go"):
		_done["go"] = true
		lot.gesture("wave")
		_act(ch, "wave", 2.5)
		_depart(ch)
	elif t.contains("builded he an altar") and not _done.has("altar"):
		_done["altar"] = true
		_altar.visible = true
		ch.create_tween().tween_property(_altar, "scale", Vector3.ONE, 1.6).set_trans(Tween.TRANS_BACK)
		Props.fire(ch, altar_pos + Vector3(0, 1.6, 0), 0.9, 2.2)
		Sfx.play_chime(ch)
		_act(ch, "pray", 4.0)
	elif t.contains("tell the stars") and not _done.has("stars"):
		_done["stars"] = true
		_sky_stars.visible = true
		_sky_stars.scale = Vector3.ONE * 0.001
		ch.create_tween().tween_property(_sky_stars, "scale", Vector3.ONE, 7.0).set_trans(Tween.TRANS_SINE)
		Sfx.play_chime(ch)
	elif t.contains("he believed in the Lord"):
		_act(ch, "pray", 3.5)

func on_marker(ch, _idx: int) -> void:
	# touching a star: it flares, and Abram counts it
	Sfx.play_chime(ch)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 40, 28.0, 6.0, 13)
	Multitude.spawn(ch, lot_camp, 24, 16.0, 4.0, 14)
