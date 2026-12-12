extends RefCounted
## Pharaoh's dreams (Genesis 41). You play Joseph. You stand in Pharaoh's dream by the river (seven fat cattle eaten by seven lean ones, seven full ears
## eaten by seven thin), are brought from the dungeon, interpret the dreams, receive the ring and the chain, and store the grain of the plenteous years.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Rig := preload("res://scripts/rig.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")

const ROYAL := {"shirt": Color("f4efe0"), "shorts": Color("d9aa3a"), "sneakers": Color("7a5a2a")}
const LINEN := {"shirt": Color("eee6d2"), "shorts": Color("eee6d2"), "sneakers": Color("8a6a3a")}

var river: Vector3
var prison: Dictionary
var palace: Dictionary
var gate: Vector3
var pharaoh: Node3D
var courtiers: Array = []
var fat: Array = []
var lean: Array = []
var ears_full: Array = []
var ears_thin: Array = []
var granaries: Array = []
var heaps: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	river = Props.flat(_taken, -20.0, 20.0, 50.0, 30.0)
	prison = Egypt.prison(ch, Props.flat(_taken, 80.0, 70.0, 40.0, 40.0), PI * 0.5)
	var city: Dictionary = Egypt.city(ch, _taken, 90.0, -70.0, 9)
	palace = city["palace"]
	gate = city["gate"]
	pharaoh = Kit.person(ch, "nimrod", palace["throne"], 1.0, ROYAL)
	pharaoh.visible = false
	for i in 4:
		var c := Kit.person(ch, ["builder", "isaac", "abel", "cain"][i], palace["hall"] + Vector3(-4.5 + (i % 2) * 9.0, 0, 3.0 + (i / 2) * 4.0), 1.0, {"shirt": Color("eee6d2"), "shorts": Color("2f6fa8")})
		c.visible = false
		courtiers.append(c)
	for i in 4:
		var g: Vector3 = Props.flat(_taken, [-130.0, 120.0, -70.0, 150.0][i], [-20.0, 110.0, 130.0, -10.0][i], 40.0, 36.0)
		granaries.append(g)
		Egypt.granary(ch, g, 1.0)
		var heap := Egypt.grain_heap(ch, g + Vector3(4.5, 0, 0), 0.2)
		heaps.append(heap)
	ch.player.global_position = Kit.ground(river + Vector3(0, 0, 8)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, river)
	ch.sky.hour = 5.6
	ch.goal_override = {"points": [Kit.ground(river + Vector3(-4, 0, 0)), Kit.ground(river + Vector3(4, 0, 0))], "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": river, "col": Color("7fd0ff"), "kind": "place", "label": "The river"},
		{"pos": prison["yard"], "col": Color("9a9a9a"), "kind": "place", "label": "The dungeon"},
		{"pos": palace["throne"], "col": Color("e0b43a"), "kind": "place", "label": "Pharaoh's palace"}]
	for g in granaries:
		out.append({"pos": g, "col": Color("d4ae48"), "kind": "place", "label": "Storehouse"})
	return out

func on_marker(ch, idx: int) -> void:
	if _done.has("grain_phase"):
		var h: Node3D = heaps[idx]
		var tw: Tween = ch.create_tween()
		tw.tween_property(h, "scale", Vector3.ONE * 6.0, 1.6).set_trans(Tween.TRANS_BACK)
		Props.bubble(h, "Stored", 2.0, 2.0)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins: String = b["instruction"]
		if ins.contains("dungeon"):
			ch.goal_override = {"pos": palace["door"], "kind": "none"}
		elif ins.contains("storehouses"):
			var pts: Array = []
			for g in granaries:
				pts.append(Kit.ground(g + Vector3(0, 0, 5.0)))
			ch.goal_override = {"points": pts, "kind": "none"}
			_done["grain_phase"] = true
		return
	var t: String = b["text"]
	if t.contains("seven well favoured kine") and not _done.has("fat"):
		_done["fat"] = true
		_cattle(ch)
	elif t.contains("did eat up the seven well favoured") and not _done.has("eaten"):
		_done["eaten"] = true
		_devour(ch, fat)
	elif t.contains("seven ears of corn") and not _done.has("corn"):
		_done["corn"] = true
		_ears(ch)
	elif t.contains("thin ears devoured") and not _done.has("ears_eaten"):
		_done["ears_eaten"] = true
		_devour(ch, ears_full)
	elif t.contains("his spirit was troubled") and not _done.has("trouble"):
		_done["trouble"] = true
		ch.sky.hour = 8.0
		ch.set_weather("cloudy")
	elif t.contains("brought him hastily out of the dungeon") and not _done.has("dungeon"):
		_done["dungeon"] = true
		_dungeon(ch)
	elif t.contains("I have dreamed a dream, and there is none") and not _done.has("palace"):
		_done["palace"] = true
		_hall(ch)
	elif t.contains("It is not in me") and not _done.has("god"):
		_done["god"] = true
		ch.player.do_action("pray")
	elif t.contains("seven good kine are seven years") and not _done.has("kine"):
		_done["kine"] = true
		ch.player.do_action("talk")
	elif t.contains("seven years of famine; and all the plenty") and not _done.has("fam"):
		_done["fam"] = true
		ch.set_weather("cloudy")
		pharaoh.gesture("talk")
	elif t.contains("Can we find such a one") and not _done.has("spirit"):
		_done["spirit"] = true
		pharaoh.gesture("wave")
		for c in courtiers:
			c.gesture("talk")
	elif t.contains("took off his ring") and not _done.has("ring"):
		_done["ring"] = true
		_ring(ch)
	elif t.contains("thirty years old when he stood") and not _done.has("land"):
		_done["land"] = true
		_go_out(ch)
	elif t.contains("the earth brought forth by handfuls") and not _done.has("plenty"):
		_done["plenty"] = true
		ch.sky.hour = 12.0
		ch.set_weather("clear")
		for h in heaps:
			(h as Node3D).scale = Vector3.ONE * 6.0
	elif t.contains("years of dearth began") and not _done.has("dearth"):
		_done["dearth"] = true
		ch.set_weather("cloudy")
		_crowd(ch)
	elif t.contains("opened all the storehouses") and not _done.has("open"):
		_done["open"] = true
		Sfx.play_chime(ch)
		ch.player.do_action("wave")

func _herd(ch, n: int, centre: Vector3, sc: Vector3, out: Array) -> void:
	for i in n:
		var c: Node3D = Fauna.create("cow")
		var p := Kit.ground(centre + Vector3(cos(i * 0.9) * 5.0, 0, sin(i * 0.9) * 4.0))
		c.position = p
		ch.fauna_root.add_child(c)
		c.scale = sc
		c.home = p
		c.radius = 3.0
		c.discovered = true
		out.append(c)

func _cattle(ch) -> void:
	_herd(ch, 7, river + Vector3(-5, 0, -9), Vector3(1.12, 1.12, 1.12), fat)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(4.0)
	tw.tween_callback(_herd.bind(ch, 7, river + Vector3(6, 0, -9), Vector3(0.7, 0.95, 0.9), lean))
	tw.tween_callback(func(): Sfx.play_chime(ch))

func _devour(ch, victims: Array) -> void:
	var tw: Tween = ch.create_tween().set_parallel(true)
	for i in victims.size():
		var v: Node3D = victims[i]
		if is_instance_valid(v):
			tw.tween_property(v, "scale", Vector3.ONE * 0.02, 1.4).set_delay(i * 0.3)
	Sfx.play_chime(ch)

func _ears(ch) -> void:
	for i in 7:
		var p := river + Vector3(-9.0 + i * 1.2, 0, -3.0)
		ears_full.append(Kit.sheaf(ch, p, 1.0))
		var q := river + Vector3(-9.0 + i * 1.2, 0, -5.5)
		var th := Kit.sheaf(ch, q, 0.45)
		th.scale = Vector3(0.45, 1.4, 0.45)
		ears_thin.append(th)

func _dungeon(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 9.0
	ch.set_weather("clear")
	if ch.player.model:
		Rig.dress(ch.player.model, LINEN)
	var p: Vector3 = prison["yard"]
	ch.player.global_position = p + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(p, prison["gate"])
	ch.hud.fade_in(1.0)
	ch.goal_override = {"pos": palace["door"], "kind": "none"}

func _hall(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	pharaoh.visible = true
	for c in courtiers:
		c.visible = true
	var hall: Vector3 = palace["hall"]
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, 7.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, palace["throne"])
	pharaoh.target = ch.player
	pharaoh.gesture("talk")
	ch.hud.fade_in(1.0)

func _ring(ch) -> void:
	if ch.player.model:
		Rig.dress(ch.player.model, ROYAL)
	var chain := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.2        # a thin gold collar resting on the shoulders (the pivot is at the hips, so +0.58 m is the base of the neck)
	tm.outer_radius = 0.225
	tm.rings = 24
	chain.mesh = tm
	chain.material_override = Props.mat(Egypt.GOLD, 0.25, 0.6)
	chain.position = Vector3(0, 0.6, 0.03)
	chain.rotation.x = deg_to_rad(12)
	chain.scale = Vector3(1.0, 1.0, 0.7)
	ch.player.pivot.add_child(chain)
	for c in courtiers:
		c.hold("pray")
	Sfx.play_chime(ch)
	Props.bubble(pharaoh, "Bow the knee!", 3.5)

func _go_out(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 10.5
	for c in courtiers:
		c.release()
	ch.player.global_position = Kit.ground(gate + Vector3(0, 0, -4)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(gate, granaries[1])
	ch.hud.fade_in(1.2)

## The famished people come to the storehouse by the palace.
func _crowd(ch) -> void:
	var door: Vector3 = palace["door"]
	for i in 9:
		var a := Kit.person(ch, ["abel", "cain", "builder", "isaac", "eve"][i % 5], gate + Vector3(-14 + i * 3.5, 0, 20.0 + (i % 3) * 3.0), 1.0, {"shirt": Color("a89a78"), "shorts": Color("7a6a50")})
		a.walk_to(Kit.ground(door + Vector3(-12 + i * 3.0, 0, 9.0)), 2.0 + (i % 3) * 0.3)
		if i == 2:
			Props.bubble(a, "Bread!", 5.0)
		if i == 6:
			Props.bubble(a, "Go to Joseph!", 5.0)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, palace["hall"], 34, 7.0, 2.0, 24)
	Multitude.spawn(ch, gate, 70, 30.0, 6.0, 25)
