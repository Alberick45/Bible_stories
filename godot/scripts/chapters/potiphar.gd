extends RefCounted
## Joseph in Potiphar's house (Genesis 39). You play Joseph: you run the household, refuse Potiphar's wife, flee, and are thrown into the king's prison,
## where the keeper trusts you with the other prisoners.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Rig := preload("res://scripts/rig.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

const LINEN := {"shirt": Color("eee6d2"), "shorts": Color("eee6d2"), "sneakers": Color("8a6a3a")}
const RICH := {"shirt": Color("f4efe0"), "shorts": Color("2f6fa8"), "sneakers": Color("7a5a2a")}

var estate: Vector3
var gate: Vector3
var store_pos: Vector3
var kitchen_pos: Vector3
var garden_pos: Vector3
var prison: Dictionary
var potiphar: Node3D
var wife: Node3D
var keeper: Node3D
var servants: Array = []
var prisoners: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	estate = Props.flat(_taken, 0.0, 30.0, 40.0, 40.0)
	var main_house := Egypt.mudhouse(ch, estate + Vector3(0, 0, -11), 0.0, 4)
	main_house.scale = Vector3(1.7, 1.2, 1.7)
	store_pos = Kit.ground(estate + Vector3(-15, 0, -2))
	Egypt.granary(ch, store_pos, 1.0)
	kitchen_pos = Kit.ground(estate + Vector3(15, 0, -2))
	Egypt.mudhouse(ch, kitchen_pos, PI, 1)
	Props.fire(ch, kitchen_pos + Vector3(0, 0, 4.5), 0.8, 1.6)
	garden_pos = Kit.ground(estate + Vector3(0, 0, 7))
	for i in 6:
		var a := i * TAU / 6.0
		Props.box(ch, Vector3(1.2, 0.4, 1.2), garden_pos + Vector3(cos(a) * 4.0, 0.2, sin(a) * 4.0), Color("4f7a38"))
	for s in [-1, 1]:                                  # the courtyard wall and its gate
		Props.box(ch, Vector3(13.0, 2.4, 0.8), estate + Vector3(10.5 * s, 1.0, 20.0), Egypt.MUD.darkened(0.1))
		Props.solid(ch, Vector3(13.0, 2.4, 0.8), estate + Vector3(10.5 * s, 1.0, 20.0))
	Props.box(ch, Vector3(1.0, 3.6, 1.0), estate + Vector3(-3.6, 1.6, 20.0), Egypt.STONE)
	Props.box(ch, Vector3(1.0, 3.6, 1.0), estate + Vector3(3.6, 1.6, 20.0), Egypt.STONE)
	gate = Kit.ground(estate + Vector3(0, 0, 26.0))
	potiphar = Kit.person(ch, "builder", estate + Vector3(0, 0, -5), 1.0, RICH)
	potiphar.target = ch.player
	wife = Kit.person(ch, "eve", estate + Vector3(-7, 0, -6), 1.0, {"shirt": Color("a8402e"), "shorts": Color("a8402e")})
	wife.visible = false
	for i in 3:
		var s := Kit.person(ch, ["abel", "isaac", "cain"][i], estate + Vector3(-6 + i * 6.0, 0, 2.0), 1.0, LINEN)
		World.wander(s, estate + Vector3(0, 0, 4))
		servants.append(s)
	prison = Egypt.prison(ch, Props.flat(_taken, -95.0, -60.0, 40.0, 40.0), 0.0)
	keeper = Kit.person(ch, "nimrod", prison["gate"] + Vector3(2.5, 0, -1.0), 1.0, {"shirt": Color("6a5a48"), "shorts": Color("3a3028")})
	for i in 3:
		var c: Vector3 = prison["cells"][i]
		var pr := Kit.person(ch, ["cain", "builder", "abel"][i], c, 1.0, {"shirt": Color("8a7a60"), "shorts": Color("5a4a38")})
		pr.hold("sleep" if i == 1 else "idle")
		prisoners.append(pr)
	Egypt.town(ch, estate + Vector3(60, 0, 40), 11, 7, 20.0)
	Egypt.pyramid(ch, Vector3(-175.0, 0, -190.0), 120.0)
	Egypt.pyramid(ch, Vector3(-95.0, 0, -205.0), 70.0)
	ch.player.global_position = Kit.ground(estate + Vector3(0, 0, 14)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, estate)
	ch.goal_override = {"points": [store_pos + Vector3(0, 0, 4), kitchen_pos + Vector3(0, 0, 8), garden_pos], "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": estate, "col": Color("e6c27a"), "kind": "place", "label": "Potiphar's house"},
		{"pos": prison["yard"], "col": Color("9a9a9a"), "kind": "place", "label": "The king's prison"}]

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		if String(b["instruction"]).contains("Flee"):
			ch.goal_override = {"pos": gate, "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("cast her eyes upon Joseph") and not _done.has("eyes"):
		_done["eyes"] = true
		_wife_comes(ch)
	elif t.contains("But he refused") and not _done.has("refuse"):
		_done["refuse"] = true
		Kit.act(ch, "angry", 2.2)
		wife.gesture("angry")
	elif t.contains("as she spake to Joseph day by day") and not _done.has("day"):
		_done["day"] = true
		wife.gesture("talk")
	elif t.contains("about this time, that Joseph went into the house") and not _done.has("house"):
		_done["house"] = true
		_alone(ch)
	elif t.contains("she caught him by his garment") and not _done.has("garment"):
		_done["garment"] = true
		_garment(ch)
	elif t.contains("she called unto the men of her house") and not _done.has("call"):
		_done["call"] = true
		_accuse(ch)
	elif t.contains("his wrath was kindled") and not _done.has("wrath"):
		_done["wrath"] = true
		potiphar.gesture("angry")
		ch.set_weather("cloudy")
	elif t.contains("put him into the prison") and not _done.has("prison"):
		_done["prison"] = true
		_to_prison(ch)
	elif t.contains("committed to Joseph's hand all the prisoners") and not _done.has("trust"):
		_done["trust"] = true
		keeper.gesture("wave")
		for p in prisoners:
			p.release()
			p.target = ch.player

func _wife_comes(ch) -> void:
	wife.visible = true
	wife.global_position = Kit.ground(estate + Vector3(-4, 0, 6))
	wife.walk_to(Kit.ground(ch.player.global_position + Vector3(-1.6, 0, 0.8)), 2.2)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, wife.global_position)
	Props.bubble(wife, "Lie with me", 3.5)

## He goes into the empty house to do his business.
func _alone(ch) -> void:
	await ch.hud.fade_out(0.6).finished
	if not is_instance_valid(ch):
		return
	for s in servants:
		(s as Node3D).global_position = Kit.ground(estate + Vector3(-20, 0, 18))
	var p := Kit.ground(estate + Vector3(0, 0, -2.5))
	ch.player.global_position = p + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(p, estate + Vector3(0, 0, 14))
	wife.global_position = Kit.ground(estate + Vector3(-2, 0, -3.5))
	wife.target = ch.player
	ch.hud.fade_in(0.8)

func _garment(ch) -> void:
	wife.walk_to(Kit.ground(ch.player.global_position + Vector3(0.9, 0, 0.3)), 2.6)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(1.4)
	tw.tween_callback(_strip_cloak.bind(ch))

func _strip_cloak(ch) -> void:
	if ch.player.model:
		Rig.dress(ch.player.model, {"shirt": null})            # he leaves his garment in her hand
	var cloak := Props.box(wife, Vector3(0.7, 0.08, 0.5), Vector3(0.3, 1.1, 0.5), Color("f4efe0"))
	cloak.rotation.x = 0.5
	Sfx.play_chime(ch)

func _accuse(ch) -> void:
	for i in servants.size():
		var s: Node3D = servants[i]
		s.global_position = Kit.ground(estate + Vector3(-5 + i * 2.5, 0, 6.0))
		s.target = wife
	wife.target = ch.player
	wife.gesture("angry")
	Props.bubble(wife, "He came in unto me to mock us!", 4.5)

func _to_prison(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 20.0
	ch.set_weather("clear")
	if ch.player.model:
		Rig.dress(ch.player.model, LINEN)
	var p: Vector3 = prison["yard"]
	ch.player.global_position = p + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(p, prison["gate"])
	ch.hud.fade_in(1.2)
	keeper.global_position = Kit.ground(p + Vector3(2.0, 0, 3.0))
	keeper.target = ch.player

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, estate, 30, 26.0, 8.0, 19)
	Multitude.spawn(ch, prison["yard"], 12, 6.0, 1.0, 20)
