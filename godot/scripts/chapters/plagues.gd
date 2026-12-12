extends RefCounted
## Pharaoh and the plagues (Exodus 5-10). You play Moses: before Pharaoh, the bricks without straw, the Nile turned to blood, the frogs, then the hail,
## the locusts and the darkness that can be felt.

const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Waters := preload("res://scripts/waters.gd")
const Exodus := preload("res://scripts/exodus.gd")

var city: Dictionary
var pharaoh: Node3D
var river: Vector3
var bank: Vector3
var stand: Vector3
var fields: Vector3
var gate: Vector3
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	city = Egypt.city(ch, _taken, 70.0, -70.0, 9)
	gate = city["gate"]
	pharaoh = Kit.person(ch, "nimrod", city["palace"]["throne"], 1.0, {"shirt": Color("f4efe0"), "shorts": Color("d9aa3a"), "sneakers": Color("7a5a2a")})
	pharaoh.visible = false
	var nile: Dictionary = Waters.feature("river")
	var half := float(nile["width"]) * 0.5
	var info: Dictionary = Waters.nearest_on_path(nile["pts"], Vector3(-70.0, 0, 40.0))
	river = info["pt"]
	var nrm: Vector3 = info["normal"]
	var bank_dir: Vector3 = nrm if nrm.x > 0.0 else -nrm
	var edge := Waters.dry_from(river, bank_dir, half * 0.5)
	bank = edge + bank_dir * 1.0
	stand = edge + bank_dir * 10.0
	fields = Props.flat(_taken, -30.0, -70.0, 40.0, 30.0)
	ch.player.global_position = Kit.ground(gate + Vector3(0, 0, 8.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(gate, city["palace"]["door"])
	ch.goal_override = {"pos": gate, "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": city["centre"], "col": Color("e0b43a"), "kind": "place", "label": "Pharaoh's palace"},
		{"pos": river, "col": Color("5aa0c8"), "kind": "place", "label": "The Nile"}]

func _stubble_points() -> Array:
	var pts: Array = []
	for i in 3:
		pts.append(Kit.ground(fields + Vector3(-8.0 + i * 8.0, 0, (i % 2) * 6.0)))
	return pts

func _plague_points(c: Vector3) -> Array:
	var pts: Array = []
	for i in 3:
		pts.append(Kit.ground(c + Vector3(-12.0 + i * 12.0, 0, -10.0 - (i % 2) * 6.0)))
	return pts

func on_marker(ch, idx: int) -> void:
	if not _done.has("plague"):
		return
	var p: Vector3 = ch.player.global_position
	if idx == 0:
		ch.set_weather("storm")
		Exodus.plague_fall(ch, p, false, 9.0)
	elif idx == 1:
		ch.set_weather("cloudy")
		Exodus.plague_fall(ch, p, true, 10.0)
	else:
		ch.set_weather("mist")
		ch.sky.hour = 23.5
	Kit.act(ch, "pray", 2.0)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("stubble"):
			for p in _stubble_points():
				Kit.sheaf(ch, p, 1.0)
			ch.goal_override = {"points": _stubble_points(), "kind": "none"}
			Kit.teleport(ch, fields + Vector3(0, 0, 14.0), Kit.yaw_to(fields + Vector3(0, 0, 14.0), fields))
		elif ins.contains("river"):
			ch.goal_override = {"pos": Kit.ground(bank), "kind": "none"}
			Kit.teleport(ch, stand, Kit.yaw_to(stand, river))
		elif ins.contains("rod"):
			_done["plague"] = true
			ch.sky.hour = 11.0
			ch.goal_override = {"points": _plague_points(city["centre"] + Vector3(0, 0, 55.0)), "kind": "none"}
			Kit.teleport(ch, city["centre"] + Vector3(0, 0, 60.0), PI)
		return
	var t: String = b["text"]
	if t.contains("went in, and told Pharaoh") and not _done.has("pharaoh"):
		_done["pharaoh"] = true
		_hall(ch)
	elif t.contains("lifted up the rod") and not _done.has("blood"):
		_done["blood"] = true
		_blood(ch)
	elif t.contains("frogs") and not _done.has("frogs"):
		_done["frogs"] = true
		_frogs(ch)
	elif t.contains("Pharaoh's heart is hardened") and not _done.has("hard"):
		_done["hard"] = true
		if is_instance_valid(pharaoh):
			pharaoh.gesture("angry")

func _hall(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	var hall: Vector3 = city["palace"]["hall"]
	pharaoh.visible = true
	pharaoh.target = ch.player
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, 6.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, city["palace"]["throne"])
	var aar := Kit.person(ch, "elder", hall + Vector3(2.0, 0, 8.0), 1.0, {"shirt": Color("e8e0cc"), "shorts": Color("c9a96a")})
	aar.target = pharaoh
	ch.hud.fade_in(1.0)

## The Nile turns to blood: the water runs red and the fish die.
func _blood(ch) -> void:
	var m: ShaderMaterial = ch.water.material_override
	m.set_shader_parameter("shallow", Color(0.55, 0.06, 0.05))
	m.set_shader_parameter("deep", Color(0.25, 0.02, 0.02))
	ch.lake.visible = false

func _frogs(ch) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in 26:
		var f := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.16
		sm.height = 0.26
		f.mesh = sm
		f.material_override = Props.mat(Color("4a8a2a"), 0.6)
		var p: Vector3 = ch.player.global_position + Vector3(rng.randf_range(-10.0, 10.0), 0, rng.randf_range(-10.0, 10.0))
		var g := Kit.ground(p)
		f.position = g + Vector3(0, 0.15, 0)
		ch.add_child(f)
		var tw: Tween = f.create_tween().set_loops(8)
		tw.tween_interval(rng.randf_range(0.1, 0.9))
		tw.tween_property(f, "position:y", g.y + 0.9, 0.22)
		tw.tween_property(f, "position:y", g.y + 0.15, 0.22)
		tw.tween_interval(rng.randf_range(0.2, 1.0))
		f.create_tween().tween_callback(f.queue_free).set_delay(30.0)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, city["centre"], 90, 48.0, 24.0, 34)
	Multitude.spawn(ch, fields, 130, 26.0, 3.0, 35)
