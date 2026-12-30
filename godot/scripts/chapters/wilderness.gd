extends RefCounted
## The wilderness (Exodus 15-17): manna on the ground each morning, water from the rock at Horeb, and the battle with Amalek while Aaron and Hur
## hold up Moses' hands on the hill.

const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Exodus := preload("res://scripts/exodus.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Waters := preload("res://scripts/waters.gd")
const ActionPlay := preload("res://scripts/action.gd")

var camp: Vector3
var rock: Vector3
var peak: Vector3
var flakes: Array = []
var folk: Array = []
var rock_node: Node3D
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	camp = Props.flat(_taken, -30.0, 30.0, 30.0, 30.0)
	Kit.camp(ch, camp, 6, 11.0, [Color("d9d0b8"), Color("c4b89a"), Color("e6dcc4")], 1.0)
	for i in 8:
		var a := i * 0.8
		var p := Kit.person(ch, ["builder", "cain", "abel", "isaac"][i % 4], camp + Vector3(cos(a) * 5.0, 0, sin(a) * 5.0), 1.0, {"shirt": Color("c9b891"), "shorts": Color("7a6a50")})
		folk.append(p)
	rock = Kit.ground(Vector3(80.0, 0, 60.0))
	var r := Props.box(ch, Vector3(4.5, 3.2, 3.2), Kit.ground(rock) + Vector3(0, 1.6, 0), Color("8f8777"), 0.4)
	Props.solid(ch, Vector3(4.5, 3.2, 3.2), r.position)
	rock_node = r
	peak = Props.summit(110.0)
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 9.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(camp + Vector3(0, 0, 9.0), camp)
	ch.goal_override = {"pos": rock, "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Camp"},
		{"pos": rock, "col": Color("8fb4d8"), "kind": "place", "label": "Rock in Horeb"}]

func _manna_points() -> Array:
	var pts: Array = []
	for i in 4:
		var a := i * 1.7 + 0.4
		pts.append(Kit.ground(camp + Vector3(cos(a) * 16.0, 0, sin(a) * 16.0)))
	return pts

func on_marker(ch, idx: int) -> void:
	if _done.has("manna") and not _done.has("rock"):
		if idx < flakes.size():
			(flakes[idx] as Node3D).queue_free()
	elif _done.has("rock") and not _done.has("water"):
		_done["water"] = true
		var mouth := Kit.ground(rock) + Vector3(0.4, 1.3, 3.2)
		Exodus.gush(ch, mouth, Vector3(0.25, 0, 1))
		Exodus.stream(ch, Waters.feature("wadi")["pts"], 4.5)
		Sfx.play_splash(ch, -2.0)
		Kit.act(ch, "pray", 2.0)
		for p in folk:
			(p as Node3D).gesture("jump")
	elif _done.has("hill"):
		Kit.act(ch, "pray", 12.0)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("manna"):
			for p in _manna_points():
				var f := Node3D.new()
				f.position = p
				ch.add_child(f)
				for k in 9:
					var fl := Props.box(f, Vector3(0.18, 0.05, 0.18), Vector3(cos(k * 0.7) * 0.7, 0.05, sin(k * 0.7) * 0.7), Color("f4f0e0"))
					fl.material_override = Props.mat(Color("f4f0e0"), 0.5, 0.6)
				flakes.append(f)
			_done["manna"] = true
			ch.goal_override = {"points": _manna_points(), "kind": "none"}
		elif ins.contains("rock"):
			_done["rock"] = true
			_gather(ch)
			ActionPlay.take_over(ch, "smite", Kit.ground(rock) + Vector3(0.4, 0.0, 3.4), 1.6)
		elif ins.contains("hill"):
			_done["hill"] = true
			ActionPlay.take_over(ch, "raise", Kit.ground(peak + Vector3(-30.0, 0, 20.0)))
		return
	var t: String = b["text"]
	if t.contains("Then came Amalek") and not _done.has("amalek"):
		_done["amalek"] = true
		_battle(ch)
	elif t.contains("hands were heavy") and not _done.has("heavy"):
		_done["heavy"] = true
		_hold_hands(ch)

## The people come out to the rock and stand round it, watching it, not the player.
func _gather(ch) -> void:
	for i in folk.size():
		var p: Node3D = folk[i]
		var a := PI * 0.15 + i * (PI * 0.7 / float(folk.size()))
		p.target = rock_node
		p.walk_to(Kit.ground(rock + Vector3(cos(a) * 10.0, 0, sin(a) * 10.0 + 4.0)), 5.0)

## Two lines of fighters below the hill.
func _battle(ch) -> void:
	var c := peak + Vector3(-30.0, 0, 20.0)
	for i in 6:
		var a := Kit.person(ch, "nimrod", c + Vector3(-3.0, 0, i * 2.0), 1.0, {"shirt": Color("8a2f2f"), "shorts": Color("3a2a2a")})
		var d := Kit.person(ch, "builder", c + Vector3(3.0, 0, i * 2.0), 1.0, {"shirt": Color("3f6a9a"), "shorts": Color("3a3a4a")})
		a.target = d
		d.target = a
		a.gesture("angry")
		d.gesture("angry")

func _hold_hands(ch) -> void:
	var stone := Props.box(ch, Vector3(1.0, 0.5, 1.0), Kit.ground(peak + Vector3(-8.0, 0, 0)) + Vector3(1.5, 0.25, 0), Color("8f8777"))
	stone.rotation.y = 0.4
	var aa := Kit.person(ch, "elder", peak + Vector3(-10.0, 0, 1.5), 1.0, {"shirt": Color("e8e0cc"), "shorts": Color("c9a96a")})
	var hur := Kit.person(ch, "cain", peak + Vector3(-6.0, 0, 1.5), 1.0, {"shirt": Color("c9b891"), "shorts": Color("7a6a50")})
	aa.hold("pray")
	hur.hold("pray")
	Kit.act(ch, "pray", 10.0)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 300, 32.0, 5.0, 39)
