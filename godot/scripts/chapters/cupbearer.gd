extends RefCounted
## The cupbearer and the baker (Genesis 40). You play Joseph in the king's prison. You enter the butler's dream (a vine, three ripe branches, Pharaoh's cup)
## and the baker's dream (three baskets on the head, and the birds), interpret them, and on Pharaoh's birthday both come true. The butler forgets.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Rig := preload("res://scripts/rig.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")

const LINEN := {"shirt": Color("eee6d2"), "shorts": Color("eee6d2"), "sneakers": Color("8a6a3a")}

var prison: Dictionary
var palace: Dictionary
var vine_pos: Vector3
var field_pos: Vector3
var butler: Node3D
var baker: Node3D
var pharaoh: Node3D
var guard: Node3D
var birds: Array = []
var baskets: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	prison = Egypt.prison(ch, Props.flat(_taken, 0.0, 40.0, 40.0, 40.0), 0.0)
	butler = Kit.person(ch, "abel", prison["cells"][0], 1.0, {"shirt": Color("5a7ab0"), "shorts": Color("3a3a44")})
	baker = Kit.person(ch, "cain", prison["cells"][2], 1.0, {"shirt": Color("c9a24a"), "shorts": Color("5a4630")})
	guard = Kit.person(ch, "nimrod", prison["gate"] + Vector3(2.5, 0, -1.0), 1.0, {"shirt": Color("6a5a48"), "shorts": Color("3a3028")})
	butler.target = ch.player
	baker.target = ch.player
	vine_pos = Props.flat(_taken, 70.0, -40.0, 40.0, 40.0)
	Egypt.vine(ch, vine_pos, 0.0)
	field_pos = Props.flat(_taken, -70.0, -30.0, 40.0, 40.0)
	var city: Dictionary = Egypt.city(ch, _taken, 20.0, -110.0, 5)
	palace = city["palace"]
	pharaoh = Kit.person(ch, "nimrod", palace["throne"], 1.0, {"shirt": Color("f4efe0"), "shorts": Color("d9aa3a"), "sneakers": Color("7a5a2a")})
	pharaoh.rotation.y = 0.0
	pharaoh.visible = false
	ch.player.global_position = Kit.ground(prison["yard"]) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, prison["cells"][1])
	ch.goal_override = {"points": _around(vine_pos + Vector3(0, 0, 3.0), 2.6), "kind": "none"}
	_crowds(ch)

func _around(c: Vector3, r: float) -> Array:
	var pts: Array = []
	for i in 3:
		var a := i * TAU / 3.0 + 0.4
		pts.append(Kit.ground(c + Vector3(cos(a) * r, 0, sin(a) * r)))
	return pts

func map_pins(_ch) -> Array:
	return [{"pos": prison["yard"], "col": Color("9a9a9a"), "kind": "place", "label": "The king's prison"}]

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins: String = b["instruction"]
		if ins.contains("butler's dream"):
			ch.goal_override = {"points": _around(vine_pos + Vector3(0, 0, 3.0), 2.6), "kind": "none"}
			_grapes(ch)
		elif ins.contains("baker's dream"):
			ch.goal_override = {"points": _around(field_pos, 3.4), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("they were sad") and not _done.has("sad"):
		_done["sad"] = true
		butler.gesture("pray")
		baker.gesture("angry")
	elif t.contains("told his dream to Joseph") and not _done.has("vine"):
		_done["vine"] = true
		_dream_scene(ch, vine_pos + Vector3(0, 0, 8.0), vine_pos, 11.5, "clear")      # a bright, golden dream
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.9, 0.6)
		glow.light_energy = 2.5
		glow.omni_range = 16.0
		glow.position = vine_pos + Vector3(0, 3.0, 3.0)
		ch.add_child(glow)
	elif t.contains("This is the interpretation of it") and not _done.has("back1"):
		_done["back1"] = true
		_back_to_prison(ch)
		butler.gesture("wave")
	elif t.contains("chief baker saw that the interpretation was good") and not _done.has("baker"):
		_done["baker"] = true
		_dream_scene(ch, field_pos + Vector3(0, 0, 7.0), field_pos, 16.5, "clear")
		_baskets(ch)
	elif t.contains("three baskets are three days") and not _done.has("back2"):
		_done["back2"] = true
		_clear_dream(ch)
		_back_to_prison(ch)
		baker.hold("pray")
	elif t.contains("Pharaoh's birthday") and not _done.has("feast"):
		_done["feast"] = true
		_feast(ch)
	elif t.contains("restored the chief butler") and not _done.has("restore"):
		_done["restore"] = true
		_restore(ch)
	elif t.contains("forgat him") and not _done.has("forgot"):
		_done["forgot"] = true
		_forgotten(ch)

## Fade into a dream: Joseph is placed at the dream and the sky changes.
func _dream_scene(ch, at: Vector3, look: Vector3, hour: float, weather: String) -> void:
	await ch.hud.fade_out(0.7).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = hour
	ch.set_weather(weather)
	ch.player.global_position = Kit.ground(at) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(at, look)
	ch.hud.fade_in(1.0)
	Sfx.play_chime(ch)

func _grapes(ch) -> void:
	for p in ch.goal_override["points"]:
		var g: Node3D = Egypt.grapes(ch, p)
		g.position.y += 1.7

func _baskets(ch) -> void:
	var stack := Node3D.new()
	stack.position = Vector3(0, 2.15, 0)
	ch.player.pivot.add_child(stack)
	for i in 3:
		Props.box(stack, Vector3(0.7, 0.28, 0.7), Vector3(0, i * 0.3, 0), Color("f1ead8"))
	baskets.append(stack)
	for i in 5:
		var d: Node3D = Fauna.create("dove")
		d.position = Kit.ground(field_pos + Vector3(cos(i * 1.3) * 6.0, 0, sin(i * 1.3) * 6.0))
		ch.fauna_root.add_child(d)
		d.home = field_pos
		d.radius = 7.0
		d.discovered = true
		birds.append(d)

func _clear_dream(_ch) -> void:
	for s in baskets:
		if is_instance_valid(s):
			(s as Node3D).queue_free()
	baskets.clear()
	for d in birds:
		if is_instance_valid(d):
			(d as Node3D).queue_free()
	birds.clear()

func _back_to_prison(ch) -> void:
	await ch.hud.fade_out(0.7).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 15.0
	ch.set_weather("clear")
	var p: Vector3 = prison["yard"]
	ch.player.global_position = Kit.ground(p + Vector3(0, 0, 1.5)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(p, prison["cells"][1])
	ch.hud.fade_in(0.9)

func _feast(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 13.0
	pharaoh.visible = true
	var hall: Vector3 = palace["hall"]
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, 8.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, palace["throne"])
	butler.global_position = Kit.ground(hall + Vector3(-1.5, 0, 3.0))
	baker.global_position = Kit.ground(hall + Vector3(1.5, 0, 3.0))
	butler.target = pharaoh
	baker.target = pharaoh
	baker.release()
	butler.release()
	Props.bubble(pharaoh, "It is my birthday!", 3.5)
	ch.hud.fade_in(1.2)

func _restore(ch) -> void:
	var chalice: Node3D = Egypt.cup(butler, Vector3.ZERO, false)
	chalice.position = Vector3(0.3, 1.2, 0.45)
	butler.walk_to(Kit.ground(pharaoh.global_position + Vector3(0, 0, 2.0)), 1.6)
	baker.walk_to(Kit.ground(palace["door"] + Vector3(0, 0, 4.0)), 2.0)         # led away
	Sfx.play_chime(ch)

func _forgotten(ch) -> void:
	await ch.hud.fade_out(1.0).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 21.5
	pharaoh.visible = false
	var p: Vector3 = prison["yard"]
	ch.player.global_position = Kit.ground(p + Vector3(0, 0, -1.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(p, prison["cells"][1])
	ch.hud.fade_in(1.6)
	Kit.act(ch, "pray", 6.0)
	Props.bubble(ch.player, "...", 4.0, 2.4)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, prison["yard"], 16, 7.0, 1.0, 21)
	Multitude.spawn(ch, field_pos, 34, 16.0, 2.0, 22)
	Multitude.spawn(ch, vine_pos, 18, 12.0, 2.0, 23)
