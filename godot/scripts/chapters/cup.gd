extends RefCounted
## Benjamin and the silver cup (Genesis 43-44). You play Judah. Jacob lets Benjamin go with you; Joseph feasts the brothers, hides his silver cup in
## Benjamin's sack, sends the steward after you, and Judah offers himself in Benjamin's place.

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
var road: Vector3
var jacob: Node3D
var joseph: Node3D
var benjamin: Node3D
var steward: Node3D
var brothers: Array = []
var donkeys: Array = []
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
	benjamin = Kit.person(ch, "youth", camp + Vector3(-3, 0, 4), 0.95, {"shirt": Color("5a8aa8"), "shorts": Color("3a4a5a"), "sneakers": Color("3a2a1a")})
	city = Egypt.city(ch, _taken, 60.0, -80.0, 17)
	joseph = Kit.person(ch, "youth", city["palace"]["throne"], 1.0, {"shirt": Color("f4efe0"), "shorts": Color("d9aa3a"), "sneakers": Color("7a5a2a")})
	steward = Kit.person(ch, "builder", city["gate"] + Vector3(0, 0, -12), 1.0, {"shirt": Color("2f6fa8"), "shorts": Color("eee6d2")})
	steward.visible = false
	road = Kit.ground(city["gate"] + Vector3(-70, 0, 30))
	for i in 4:
		var d: Node3D = Fauna.create("donkey")
		d.position = Kit.ground(camp + Vector3(8 + i * 2.5, 0, 6))
		ch.fauna_root.add_child(d)
		d.home = d.position
		d.radius = 2.0
		d.discovered = true
		d.follow_target = ch.player
		d.follow_dist = 4.5 + i * 1.7
		donkeys.append(d)
		_load_donkey(d, 0)
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 9)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	ch.goal_override = {"pos": city["gate"], "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Jacob's camp"},
		{"pos": city["centre"], "col": Color("e0b43a"), "kind": "place", "label": "Egypt"}]

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins: String = b["instruction"]
		if ins.contains("governor and come to his table"):
			ch.goal_override = {"pos": Kit.ground(city["palace"]["hall"] + Vector3(0, 0, 5.0)), "kind": "none"}
		elif ins.contains("Leave the city"):
			ch.goal_override = {"pos": road, "kind": "none"}
		elif ins.contains("Return to the governor"):
			ch.goal_override = {"pos": city["palace"]["door"], "kind": "none"}
		elif ins.contains("Step forward"):
			ch.goal_override = {"pos": Kit.ground(city["palace"]["hall"] + Vector3(0, 0, -2.0)), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("Go again, buy us a little food") and not _done.has("again"):
		_done["again"] = true
		jacob.gesture("talk")
	elif t.contains("I will be surety for him") and not _done.has("surety"):
		_done["surety"] = true
		ch.player.do_action("talk")
		benjamin.target = ch.player
	elif t.contains("If I be bereaved of my children") and not _done.has("bereaved"):
		_done["bereaved"] = true
		jacob.gesture("pray")
		_go(ch)
	elif t.contains("when Joseph saw Benjamin with them") and not _done.has("saw"):
		_done["saw"] = true
		_arrive(ch)
	elif t.contains("lifted up his eyes, and saw his brother Benjamin") and not _done.has("feast"):
		_done["feast"] = true
		_feast(ch)
	elif t.contains("made haste; for his bowels did yearn") and not _done.has("wept"):
		_done["wept"] = true
		_joseph_weeps(ch)
	elif t.contains("five times so much") and not _done.has("mess"):
		_done["mess"] = true
		_plates(ch)
	elif t.contains("put my cup, the silver cup") and not _done.has("cup"):
		_done["cup"] = true
		Egypt.cup(ch, joseph.global_position + Vector3(1.2, 0, 1.0), true)
		joseph.gesture("talk")
	elif t.contains("As soon as the morning was light") and not _done.has("morning"):
		_done["morning"] = true
		_morning(ch)
	elif t.contains("And he overtook them") and not _done.has("overtook"):
		_done["overtook"] = true
		_steward_arrives(ch)
	elif t.contains("the cup was found in Benjamin's sack") and not _done.has("found"):
		_done["found"] = true
		_found(ch)
	elif t.contains("What shall we say unto my lord") and not _done.has("judah"):
		_done["judah"] = true
		_hall(ch)
	elif t.contains("God forbid that I should do so") and not _done.has("forbid"):
		_done["forbid"] = true
		joseph.gesture("talk")
	elif t.contains("Then Judah came near unto him") and not _done.has("near"):
		_done["near"] = true
		ch.player.do_action("talk")
	elif t.contains("let thy servant abide instead of the lad") and not _done.has("instead"):
		_done["instead"] = true
		Kit.act(ch, "pray", 4.0)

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

func _go(ch) -> void:
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.target = ch.player
		br.follow = true
		br.follow_dist = 3.2 + (i % 4) * 0.9
	benjamin.target = ch.player
	benjamin.follow = true
	benjamin.follow_dist = 2.2

func _arrive(ch) -> void:
	await ch.hud.fade_out(0.7).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 11.5
	var g: Vector3 = city["gate"]
	ch.player.global_position = Kit.ground(g + Vector3(0, 0, 5.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, city["palace"]["door"])
	for i in brothers.size():
		(brothers[i] as Node3D).global_position = Kit.ground(g + Vector3(-5.0 + i * 1.2, 0, 8.0 + (i % 2) * 2.0))
	benjamin.global_position = Kit.ground(g + Vector3(1.5, 0, 6.5))
	ch.hud.fade_in(0.8)

## The table in the governor's hall: brothers seated by age, Benjamin's portion five times as much.
func _feast(ch) -> void:
	await ch.hud.fade_out(0.7).finished
	if not is_instance_valid(ch):
		return
	var hall: Vector3 = city["palace"]["hall"]
	Props.box(ch, Vector3(14.0, 0.9, 2.4), Kit.ground(hall + Vector3(0, 0.5, 2.0)) + Vector3(0, 0.4, 0), Color("6a4a2a"))
	ch.player.global_position = Kit.ground(hall + Vector3(-5.0, 0, 5.5)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, hall + Vector3(0, 0, 0))
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.follow = false
		br.global_position = Kit.ground(hall + Vector3(-6.0 + i * 1.5, 0, 4.4))
		br.target = joseph
	benjamin.follow = false
	benjamin.global_position = Kit.ground(hall + Vector3(7.0, 0, 4.4))
	benjamin.target = joseph
	joseph.global_position = Kit.ground(hall + Vector3(0, 0, -0.4))
	joseph.target = benjamin
	ch.hud.fade_in(1.0)

func _joseph_weeps(ch) -> void:
	var back: Vector3 = Kit.ground(city["palace"]["hall"] + Vector3(-9.0, 0, -6.0))
	joseph.walk_to(back, 2.6)
	Props.bubble(joseph, "...", 4.0)
	Sfx.play_chime(ch)

func _plates(ch) -> void:
	var hall: Vector3 = city["palace"]["hall"]
	for i in 5:
		Props.box(ch, Vector3(0.45, 0.12, 0.45), Kit.ground(hall + Vector3(6.0 + (i % 3) * 0.55, 1.5, 2.4 + (i / 3) * 0.55)) + Vector3(0, 0.9, 0), Color("c9a24a"))
	for i in brothers.size():
		Props.box(ch, Vector3(0.45, 0.12, 0.45), Kit.ground(hall + Vector3(-6.0 + i * 1.5, 1.5, 2.8)) + Vector3(0, 0.9, 0), Color("d8d2c0"))
	for i in brothers.size():
		Egypt.food(ch, Kit.ground(hall + Vector3(-6.0 + i * 1.5, 0, 2.6)) + Vector3(0, 0.86, 0), 0.7)
	for i in 3:
		Egypt.food(ch, Kit.ground(hall + Vector3(5.9 + i * 0.9, 0, 2.6)) + Vector3(0, 0.86, 0), 0.9)
	joseph.walk_to(Kit.ground(hall + Vector3(0, 0, -0.4)), 2.4)

func _morning(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 6.2
	var g: Vector3 = city["gate"]
	ch.player.global_position = Kit.ground(g + Vector3(0, 0, 12.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, road)
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.global_position = Kit.ground(g + Vector3(-6.0 + i * 1.4, 0, 14.0 + (i % 2) * 2.0))
		br.target = ch.player
		br.follow = true
		br.follow_dist = 3.0 + (i % 4) * 0.8
	benjamin.global_position = Kit.ground(g + Vector3(1.0, 0, 13.0))
	benjamin.follow = true
	benjamin.target = ch.player
	for i in donkeys.size():
		var d: Node3D = donkeys[i]
		d.position = Kit.ground(g + Vector3(-5 + i * 3.0, 0, 11.0))
		d.home = d.position
		_load_donkey(d, 1)
		_load_donkey(d, 2)
	ch.hud.fade_in(1.0)

func _steward_arrives(ch) -> void:
	steward.visible = true
	steward.global_position = Kit.ground(city["gate"] + Vector3(0, 0, 2.0))
	steward.walk_to(Kit.ground(ch.player.global_position + Vector3(2.0, 0, 2.0)), 4.8)
	Props.bubble(steward, "Wherefore have ye rewarded evil for good?", 5.0)

func _found(ch) -> void:
	var c: Node3D = Egypt.cup(ch, benjamin.global_position + Vector3(0.9, 0, 0.4), true)
	var glow := OmniLight3D.new()
	glow.light_energy = 1.2
	glow.omni_range = 5.0
	glow.position.y = 0.6
	c.add_child(glow)
	for br in brothers:
		(br as Node3D).gesture("angry")
	benjamin.gesture("pray")
	Sfx.play_chime(ch)

func _hall(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 9.5
	steward.visible = false
	var hall: Vector3 = city["palace"]["hall"]
	joseph.global_position = Kit.ground(city["palace"]["throne"])
	joseph.target = ch.player
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, 7.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, city["palace"]["throne"])
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.follow = false
		br.global_position = Kit.ground(hall + Vector3(-7.0 + i * 1.75, 0, 8.5 + (i % 2) * 1.5))
		br.target = joseph
		br.hold("pray")
	benjamin.follow = false
	benjamin.global_position = Kit.ground(hall + Vector3(2.0, 0, 7.0))
	benjamin.hold("pray")
	ch.hud.fade_in(1.0)
	Kit.act(ch, "pray", 3.0)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, city["centre"], 80, 46.0, 24.0, 28)
	Multitude.spawn(ch, camp, 30, 15.0, 5.0, 29)
