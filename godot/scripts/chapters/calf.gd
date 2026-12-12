extends RefCounted
## The golden calf (Exodus 32-34). The people grow tired of waiting and Aaron casts a calf of gold. Moses comes down with the tables, breaks them, destroys
## the calf, and is called up again to hew two new tables.

const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Exodus := preload("res://scripts/exodus.gd")

var peak: Vector3
var camp: Vector3
var calf: Node3D
var joshua: Node3D
var tablets: Node3D
var revellers: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	peak = Props.summit(120.0)
	camp = Props.flat(_taken, peak.x * 0.5 - 30.0, peak.z * 0.5 + 30.0, 40.0, 40.0)
	calf = Exodus.calf(ch, camp)
	Kit.camp(ch, camp + Vector3(0, 0, 0), 7, 20.0, [Color("d9d0b8"), Color("c4b89a"), Color("e6dcc4")], 0.8)
	for i in 14:
		var a := i * TAU / 14.0
		var p := Kit.person(ch, ["builder", "cain", "abel", "isaac", "eve"][i % 5], camp + Vector3(cos(a) * 7.0, 0, sin(a) * 7.0), 1.0, {"shirt": Color("d98a5a").lerp(Color("c9b27a"), (i % 3) / 3.0), "shorts": Color("6a5a40")})
		p.target = calf
		p.gesture("pray")
		revellers.append(p)
	joshua = Kit.person(ch, "youth", peak + Vector3(5.0, 0, 3.0), 1.0, {"shirt": Color("e0d6bc"), "shorts": Color("7a6a50")})
	tablets = Exodus.tablets(ch, Kit.ground(peak + Vector3(2.0, 0, 3.0)), 0.9)
	tablets.visible = false
	ch.player.global_position = Kit.ground(peak + Vector3(-2.0, 0, 3.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(peak, camp)
	ch.sky.hour = 6.0
	ch.goal_override = {"pos": Kit.ground(camp + Vector3(5.0, 0, 5.0)), "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": camp, "col": Color("e0b43a"), "kind": "place", "label": "The camp"},
		{"pos": peak, "col": Color("c8d0e8"), "kind": "place", "label": "Mount Sinai"}]

func on_marker(ch, _idx: int) -> void:
	if _done.has("calf") and not _done.has("burn"):
		_done["burn"] = true
		calf.visible = false
		Props.fire(ch, Kit.ground(camp), 2.2, 4.0)
		for r in revellers:
			(r as Node3D).hold("pray")
	elif _done.has("up") and not _done.has("climbed"):
		_done["climbed"] = true
		_to_summit(ch)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("calf"):
			_done["calf"] = true
		elif ins.contains("Hew"):
			_done["up"] = true
			ch.goal_override = {"pos": Kit.ground(camp + Vector3(30.0, 0, -30.0)), "kind": "none"}
			ch.sky.hour = 6.0
		return
	var t: String = b["text"]
	if t.contains("Moses turned, and went down") and not _done.has("down"):
		_done["down"] = true
		_down(ch)
	elif t.contains("the Lord spake unto Moses face to face") and not _done.has("tent"):
		_done["tent"] = true
		Exodus.pillar(ch, camp + Vector3(40.0, 0, -10.0), false)

func _down(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.player.global_position = Kit.ground(camp + Vector3(10.0, 0, 10.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(camp + Vector3(10.0, 0, 10.0), camp)
	joshua.global_position = Kit.ground(camp + Vector3(12.0, 0, 11.0))
	joshua.target = ch.player
	joshua.follow = true
	joshua.follow_dist = 2.5
	tablets.global_position = Kit.ground(camp + Vector3(7.0, 0, 6.0))
	tablets.visible = true
	ch.hud.fade_in(1.0)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(5.0)
	tw.tween_callback(func() -> void:
		if is_instance_valid(tablets):
			tablets.rotation.z = 1.2           # the tables are cast down and broken
			tablets.position.y -= 0.35)

func _to_summit(ch) -> void:
	await ch.hud.fade_out(1.0).finished
	if not is_instance_valid(ch):
		return
	ch.player.global_position = Kit.ground(peak + Vector3(-3.0, 0, 3.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(peak, peak + Vector3(5.0, 0, 0))
	ch.hud.fade_in(1.2)
	Exodus.pillar(ch, peak, false)
	tablets.global_position = Kit.ground(peak + Vector3(2.0, 0, 3.0))
	tablets.rotation.z = 0.0

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 420, 34.0, 8.0, 40)
