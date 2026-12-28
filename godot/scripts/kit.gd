extends RefCounted
## Small shared scene pieces for the later Genesis chapters (Hagar ... Joseph): wells, camps, sheaves, pits, a pillar of salt,
## falling fire, crowds of people and sky lights.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Npc := preload("res://scripts/npc.gd")
const Rig := preload("res://scripts/rig.gd")
const City := preload("res://scripts/city.gd")
const Fauna := preload("res://scripts/fauna.gd")

const CH := "res://assets/characters/%s.fbx"

static func ground(p: Vector3) -> Vector3:
	return Vector3(p.x, Terrain.height(p.x, p.z), p.z)

## Named women take these in turn, so they do not all look alike (see tools/make_characters.py).
const WOMEN := ["kate", "louise", "jody", "suzie", "martha"]
const WOMEN_PATH := "res://assets/characters/%s.fbx"
static var _woman_next := 0

## The next woman, or "" when none are built.
static func _woman_path() -> String:
	for k in WOMEN.size():
		var nm: String = WOMEN[(_woman_next + k) % WOMEN.size()]
		var p: String = WOMEN_PATH % nm
		if ResourceLoader.exists(Rig.resolve(p)):
			_woman_next = (_woman_next + k + 1) % WOMEN.size()
			return p
	return ""

## A dress in the given colour (the other keys only matter to models with separate modern garments).
static func period_dress(c: Color) -> Dictionary:
	var base := c.darkened(0.2)
	return {"shirt": base, "pants": base.darkened(0.1), "cloth": base, "suit": base, "coat": base.lightened(0.1),
		"shoe": Color("5a4630"), "sneakers": Color("5a4630"), "heels": Color("5a4630"), "socks": null, "zipper": null}

static func person(ch, model: String, pos: Vector3, size := 1.0, clothes := {}) -> Node3D:
	if size < 0.8 and model != "eve":
		model = "isaac"          # a child: the grown men are bearded
	var path: String = CH % model
	var dress: Dictionary = clothes
	var sz: float = size
	if model == "eve" and clothes.has("tint"):          # a named woman: take the next of the women
		var w: String = _woman_path()
		if w != "":
			path = w
			dress = period_dress(clothes["tint"])
			sz = size * 0.96
	var n: Node3D = Npc.spawn(ch, path, ground(pos), dress)
	if sz != 1.0:
		n.scale = Vector3.ONE * sz
	return n

## A ring of tents round a fire; returns the tents.
static func camp(parent: Node3D, c: Vector3, count: int, radius: float, cols: Array, fire_size := 1.2) -> Array:
	var out: Array = []
	for i in count:
		var a := i * TAU / count + 0.3
		var p := ground(c + Vector3(cos(a) * radius, 0, sin(a) * radius))
		out.append(Props.tent(parent, p, atan2(-cos(a), -sin(a)) + PI, cols[i % cols.size()]))
	Props.fire(parent, ground(c), fire_size, 2.6)
	return out

## A stone-ringed well with a heavy round stone that can be rolled off the mouth.
static func stone_well(parent: Node3D, pos: Vector3, with_stone: bool) -> Dictionary:
	var w := City.well(parent, ground(pos))
	var stone: Node3D = null
	if with_stone:
		stone = Node3D.new()
		stone.position = Vector3(0, 1.45, 0)
		w.add_child(stone)
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 1.45
		cm.bottom_radius = 1.45
		cm.height = 0.5
		cm.radial_segments = 16
		mi.mesh = cm
		mi.material_override = Props.mat(Color("7b756a"), 1.0)
		stone.add_child(mi)
	return {"well": w, "stone": stone}

static func sheaf(parent: Node3D, pos: Vector3, size := 1.0) -> Node3D:
	var s := Node3D.new()
	s.position = ground(pos)
	parent.add_child(s)
	for i in 9:
		var st := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.05
		cm.bottom_radius = 0.18
		cm.height = 1.5 * size
		st.mesh = cm
		var a := i * 0.7
		st.position = Vector3(cos(a) * 0.14, 0.75 * size, sin(a) * 0.14)
		st.rotation = Vector3(sin(a) * 0.14, 0, -cos(a) * 0.14)
		st.material_override = Props.mat(Color("d9b24c").darkened(0.08 * (i % 3)), 0.9)
		s.add_child(st)
	Props.box(s, Vector3(0.5, 0.08, 0.5), Vector3(0, 0.7 * size, 0), Color("8a5a2a"))
	return s

## An empty dry pit with a stone rim.
static func pit(parent: Node3D, pos: Vector3) -> Node3D:
	var p := Node3D.new()
	p.position = ground(pos)
	parent.add_child(p)
	var hole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.5
	cm.bottom_radius = 1.5
	cm.height = 0.05
	hole.mesh = cm
	hole.position.y = 0.06
	hole.material_override = Props.mat(Color("0c0a08"), 1.0)
	p.add_child(hole)
	for i in 10:
		var a := i * TAU / 10.0
		Props.box(p, Vector3(0.7, 0.45, 0.5), Vector3(cos(a) * 1.7, 0.2, sin(a) * 1.7), Color("7d786d"), -a)
	return p

## The pillar of salt: a pale, rough column with a hint of a shrouded figure.
static func salt_pillar(parent: Node3D, pos: Vector3) -> Node3D:
	var p := Node3D.new()
	p.position = ground(pos)
	parent.add_child(p)
	var white := Props.mat(Color("ece8de"), 0.7, 0.25)
	var body := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.38
	cm.bottom_radius = 0.7
	cm.height = 2.2
	cm.radial_segments = 7
	body.mesh = cm
	body.position.y = 1.1
	body.material_override = white
	p.add_child(body)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.36
	sm.height = 0.7
	head.mesh = sm
	head.position = Vector3(0.0, 2.45, 0.1)
	head.material_override = white
	p.add_child(head)
	for i in 8:     # crystals and crust
		var a := i * 0.8
		Props.box(p, Vector3(0.25, 0.3, 0.2), Vector3(cos(a) * 0.55, 0.35 + (i % 4) * 0.45, sin(a) * 0.5), Color("f6f3ea"), a)
	Props.solid(p, Vector3(1.2, 2.6, 1.2), Vector3(0, 1.3, 0))
	return p

## A crowd of people milling about a point.
static func crowd(ch, centre: Vector3, models: Array, count: int, radius: float, rng: RandomNumberGenerator, wander := true) -> Array:
	var out: Array = []
	for i in count:
		var a := rng.randf() * TAU
		var r := rng.randf_range(2.0, radius)
		var n := person(ch, models[i % models.size()], centre + Vector3(cos(a) * r, 0, sin(a) * r), rng.randf_range(0.92, 1.08))
		out.append(n)
		if wander:
			var World := load("res://scripts/world.gd")
			World.wander(n, centre)
	return out

## Fire and brimstone: glowing meteors that fall on a point for `secs`, each exploding into flame.
static func fire_rain(ch, centre: Vector3, radius: float, secs: float, per_sec := 7.0) -> void:
	var tw: Tween = ch.create_tween()
	var n := int(secs * per_sec)
	for i in n:
		tw.tween_interval(1.0 / per_sec)
		tw.tween_callback(_drop.bind(ch, centre, radius))

static func _drop(ch, centre: Vector3, radius: float) -> void:
	if not is_instance_valid(ch):
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var a := rng.randf() * TAU
	var r := sqrt(rng.randf()) * radius
	var land := ground(centre + Vector3(cos(a) * r, 0, sin(a) * r))
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.55
	sm.height = 1.1
	orb.mesh = sm
	orb.material_override = Props.mat(Color(1.0, 0.55, 0.15), 0.5, 6.0)
	orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	orb.position = land + Vector3(rng.randf_range(-12, 12), 90.0, rng.randf_range(-12, 12))
	ch.add_child(orb)
	var tw: Tween = ch.create_tween()
	tw.tween_property(orb, "position", land + Vector3(0, 0.4, 0), 1.3).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if is_instance_valid(orb):
			orb.queue_free()
		if is_instance_valid(ch):
			Props.fire(ch, land, rng.randf_range(0.8, 1.6), 2.4))

## Lights in the sky for a dream: returns the glowing nodes (sun, moon, count stars) so they can bow.
static func dream_sky(ch, around: Vector3, count: int) -> Array:
	var out: Array = []
	var items: Array = [[Color(1.0, 0.85, 0.35), 11.0], [Color(0.85, 0.9, 1.0), 8.0]]
	for i in count:
		items.append([Color(1.0, 0.97, 0.8), 3.6])
	var n := items.size()
	for i in n:
		var a: float = -1.1 + 2.2 * float(i) / float(n - 1)
		var pos := around + Vector3(sin(a) * 120.0, 62.0 + cos(a * 3.0) * 8.0, cos(a) * 120.0)
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = items[i][1]
		sm.height = items[i][1] * 2.0
		mi.mesh = sm
		var m := Props.mat(items[i][0], 1.0, 4.0)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.disable_fog = true
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = pos
		mi.visible = false
		ch.add_child(mi)
		out.append(mi)
	return out

## Walk-and-follow for a caravan: each animal's home keeps moving to the player so they trail behind.
static func trail(animals: Array, leader: Node3D, spacing: float) -> void:
	var i := 0
	for a in animals:
		if is_instance_valid(a):
			var back := Vector3(sin(leader.rotation.y), 0, cos(leader.rotation.y))
			var p: Vector3 = leader.global_position + back * (spacing * (i + 1) + 2.0)
			a.home = Vector3(p.x, Terrain.height(p.x, p.z), p.z)
			a.radius = 2.5
		i += 1

static func act(ch, clip: String, secs: float) -> void:
	ch.player.force_anim(clip, 0.25)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(secs)
	tw.tween_callback(ch.player.release_anim)

static func teleport(ch, p: Vector3, yaw: float, fade := 0.7) -> void:
	await ch.hud.fade_out(fade).finished
	if not is_instance_valid(ch):
		return
	ch.player.global_position = Vector3(p.x, Terrain.height(p.x, p.z) + 0.4, p.z)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = yaw
	ch.player.pitch = 0.3
	ch.hud.fade_in(fade + 0.2)

## Yaw that makes the player face `target` from `from` (forward is (-sin yaw, 0, -cos yaw)).
static func yaw_to(from: Vector3, target: Vector3) -> float:
	var d := target - from
	return atan2(-d.x, -d.z)
