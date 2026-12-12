extends RefCounted
## The famine and the brothers (Genesis 42). You play Judah. Jacob sends his sons to buy grain; they cross the wilderness, bow before the governor (their
## brother Joseph, whom they do not know), are called spies, are kept in ward, leave Simeon behind, find their money in the sacks, and bring the news to Jacob.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")

const BROS := ["builder", "nimrod", "cain", "abel", "isaac", "builder", "cain", "nimrod", "abel"]
const ROBE := [Color("8a4a3a"), Color("5a6a8a"), Color("7a6a3a"), Color("4a7a5a"), Color("8a5a7a"), Color("6a5a48"), Color("a06a3a"), Color("4a5a6a"), Color("7a4a4a")]

var camp: Vector3
var city: Dictionary
var inn: Vector3
var prison: Dictionary
var jacob: Node3D
var joseph: Node3D
var brothers: Array = []
var donkeys: Array = []
var sacks: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	camp = Props.flat(_taken, 20.0, 110.0, 40.0, 40.0)
	Kit.camp(ch, camp, 4, 12.0, [Color("7d6a52"), Color("8a7358"), Color("6f5c46")], 1.1)
	jacob = Kit.person(ch, "elder", camp + Vector3(3, 0, -3))
	jacob.target = ch.player
	for i in BROS.size():
		var a := i * TAU / BROS.size()
		var b := Kit.person(ch, BROS[i], camp + Vector3(cos(a) * 6.5, 0, sin(a) * 6.5), 1.0, {"shirt": ROBE[i], "shorts": ROBE[i].darkened(0.35)})
		b.target = jacob
		brothers.append(b)
	city = Egypt.city(ch, _taken, 60.0, -80.0, 17)
	joseph = Kit.person(ch, "youth", city["palace"]["throne"], 1.0, {"shirt": Color("f4efe0"), "shorts": Color("d9aa3a"), "sneakers": Color("7a5a2a")})
	joseph.visible = false
	prison = Egypt.prison(ch, Props.flat(_taken, -90.0, -10.0, 40.0, 40.0), 0.0)
	inn = Props.flat(_taken, -40.0, 50.0, 40.0, 40.0)
	for i in 4:
		var d: Node3D = Fauna.create("donkey")
		d.position = Kit.ground(camp + Vector3(7 + i * 2.5, 0, 6))
		ch.fauna_root.add_child(d)
		d.home = d.position
		d.radius = 2.0
		d.discovered = true
		d.follow_target = ch.player
		d.follow_dist = 4.5 + i * 1.7
		donkeys.append(d)
		_load_donkey(d, 0)         # provisions and money for the journey
	var g0: Vector3 = city["gate"]
	Egypt.granary(ch, g0 + Vector3(15.0, 0, 6.0), 0.9)
	for i in 3:
		Egypt.grain_heap(ch, g0 + Vector3(-14.0 + i * 3.0, 0, 3.0), 1.4)
	Egypt.food(ch, g0 + Vector3(-18.0, 0, 8.0), 1.4)
	Egypt.food(ch, g0 + Vector3(-8.0, 0, 9.0), 1.4)
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 9)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	ch.goal_override = {"pos": city["gate"], "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Jacob's camp"},
		{"pos": city["centre"], "col": Color("e0b43a"), "kind": "place", "label": "Egypt"}]

func on_marker(ch, idx: int) -> void:
	if _done.has("sacks") and idx < sacks.size():
		var s: Node3D = sacks[idx]
		var d: Node3D = donkeys[idx % donkeys.size()]
		s.queue_free()
		_load_donkey(d, 1 + idx)
		Sfx.play_chime(ch)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		if String(b["instruction"]).contains("Load the sacks"):
			ch.goal_override = {"points": _sack_points(), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("Why do ye look one upon another") and not _done.has("look"):
		_done["look"] = true
		jacob.gesture("talk")
	elif t.contains("ten brethren went down") and not _done.has("go"):
		_done["go"] = true
		_follow(ch)
	elif t.contains("bowed down themselves before him") and not _done.has("bow"):
		_done["bow"] = true
		_hall(ch)
	elif t.contains("Whence come ye") and not _done.has("whence"):
		_done["whence"] = true
		joseph.gesture("angry")
	elif t.contains("Ye are spies") and not _done.has("spies"):
		_done["spies"] = true
		joseph.gesture("angry")
		Props.bubble(joseph, "Ye are spies!", 3.5)
	elif t.contains("put them all together into ward") and not _done.has("ward"):
		_done["ward"] = true
		_ward(ch)
	elif t.contains("This do, and live") and not _done.has("live"):
		_done["live"] = true
		_hall(ch)
		joseph.gesture("talk")
	elif t.contains("verily guilty concerning our brother") and not _done.has("guilty"):
		_done["guilty"] = true
		(brothers[0] as Node3D).gesture("pray")
		for br in brothers:
			(br as Node3D).hold("pray")
	elif t.contains("took from them Simeon") and not _done.has("simeon"):
		_done["simeon"] = true
		_simeon(ch)
	elif t.contains("fill their sacks with corn") and not _done.has("sacks"):
		_done["sacks"] = true
		_gate_scene(ch)
	elif t.contains("opened his sack") and not _done.has("inn"):
		_done["inn"] = true
		_inn(ch)
	elif t.contains("came unto Jacob their father") and not _done.has("home"):
		_done["home"] = true
		_home(ch)
	elif t.contains("Me have ye bereaved") and not _done.has("bereaved"):
		_done["bereaved"] = true
		jacob.gesture("angry")
	elif t.contains("Slay my two sons") and not _done.has("reuben"):
		_done["reuben"] = true
		Props.bubble(brothers[0], "Slay my two sons, if I bring him not", 4.5)
	elif t.contains("My son shall not go down") and not _done.has("no"):
		_done["no"] = true
		jacob.hold("pray")

func _load_donkey(d: Node3D, n: int) -> void:
	var side := -1.0 if n % 2 == 0 else 1.0
	var s: Node3D = Egypt.sack(d, Vector3(side * 0.32, 0.95 + 0.18 * float(n / 2), 0.0), 0.85)
	s.rotation.z = side * -0.2

## Donkeys trail the player; after a fade-and-teleport scene they catch up at once instead of crossing the map.
func process(ch, _delta: float) -> void:
	for d in donkeys:
		var dn: Node3D = d
		if dn.global_position.distance_to(ch.player.global_position) > 40.0:
			var k := donkeys.find(d)
			dn.global_position = Kit.ground(ch.player.global_position + Vector3(-3.0 - k * 1.6, 0, 4.0 + (k % 2) * 2.0))

func _follow(ch) -> void:
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.target = ch.player
		br.follow = true
		br.follow_dist = 3.2 + (i % 4) * 0.9

func _hall(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 11.0
	var hall: Vector3 = city["palace"]["hall"]
	joseph.visible = true
	joseph.target = ch.player
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, 6.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, city["palace"]["throne"])
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.follow = false
		br.global_position = Kit.ground(hall + Vector3(-7.0 + i * 1.75, 0, 8.0 + (i % 2) * 1.6))
		br.target = joseph
		br.hold("pray")
	ch.hud.fade_in(1.0)
	Kit.act(ch, "pray", 4.0)

## Three days in ward: the brothers are shut in the prison yard.
func _ward(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 20.0
	var yard: Vector3 = prison["yard"]
	ch.player.global_position = Kit.ground(yard) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(yard, prison["gate"])
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.release()
		br.global_position = Kit.ground(yard + Vector3(-5.0 + (i % 5) * 2.5, 0, -1.0 + (i / 5) * 2.5))
		br.target = null
	ch.hud.fade_in(1.4)

func _simeon(ch) -> void:
	var sim: Node3D = brothers[1]
	Props.bubble(sim, "Simeon is bound", 4.0)
	joseph.hold("pray")
	var tw: Tween = ch.create_tween()
	tw.tween_interval(3.0)
	tw.tween_callback(func():
		sim.global_position = Kit.ground(prison["yard"] + Vector3(0, 0, -2.0))
		sim.hold("sleep"))

func _sack_points() -> Array:
	var pts: Array = []
	for i in 3:
		pts.append(Kit.ground(city["gate"] + Vector3(-5.0 + i * 5.0, 0, 3.5)))
	return pts

func _gate_scene(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 8.5
	joseph.visible = false
	var g: Vector3 = city["gate"]
	ch.player.global_position = Kit.ground(g + Vector3(0, 0, 10.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, g)
	for i in brothers.size():
		if i == 1:
			continue
		var br: Node3D = brothers[i]
		br.release()
		br.global_position = Kit.ground(g + Vector3(-8.0 + i * 2.0, 0, 12.0))
		br.target = ch.player
	for p in _sack_points():
		sacks.append(Egypt.sack(ch, p, 1.3))
	ch.hud.fade_in(1.0)

func _inn(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 19.5
	Props.fire(ch, inn + Vector3(0, 0, 2.0), 1.0, 2.0)
	ch.player.global_position = Kit.ground(inn + Vector3(-2, 0, 6.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, inn)
	for i in brothers.size():
		if i == 1:
			continue
		var br: Node3D = brothers[i]
		var a := i * 0.8
		br.global_position = Kit.ground(inn + Vector3(cos(a) * 4.5, 0, sin(a) * 4.5))
		br.target = ch.player
		br.follow = false
	Egypt.food(ch, inn + Vector3(2.5, 0, 3.0), 1.3)
	var money := Props.box(ch, Vector3(0.5, 0.06, 0.4), inn + Vector3(-1.5, 0.2, 4.2), Color("e4e8f0"))
	money.material_override = Props.mat(Color("e4e8f0"), 0.3, 1.2)
	Props.bubble(ch.player, "My money is restored!", 4.5)
	for br2 in brothers:
		(br2 as Node3D).gesture("angry")
	ch.hud.fade_in(1.0)

func _home(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 17.0
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 8.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	jacob.global_position = Kit.ground(camp + Vector3(0, 0, 1.0))
	jacob.target = ch.player
	for i in brothers.size():
		if i == 1:
			continue
		var br: Node3D = brothers[i]
		br.global_position = Kit.ground(camp + Vector3(-5 + i * 1.3, 0, 5.0))
		br.target = jacob
	ch.hud.fade_in(1.2)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, city["centre"], 100, 46.0, 24.0, 26)
	Multitude.spawn(ch, camp, 34, 16.0, 5.0, 27)
