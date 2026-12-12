extends RefCounted
## The Passover and the Exodus (Exodus 11-13). You are an Israelite in Goshen: take the lamb, mark the doorposts with blood, endure the midnight, then follow
## the pillar of cloud and fire out of Egypt with the people.

const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Exodus := preload("res://scripts/exodus.gd")

const FOLK := ["builder", "cain", "abel", "isaac", "eve"]

var goshen: Vector3
var goshen_crowd: Node3D
var houses: Array = []      # {"door": Vector3, "rot": float, "mark": Vector3}
var lamb: Node3D
var pillar_at: Vector3
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	goshen = Props.flat(_taken, -50.0, -30.0, 40.0, 40.0)
	for i in 6:
		var a := i * TAU / 6.0
		var p := Kit.ground(goshen + Vector3(cos(a) * 17.0, 0, sin(a) * 17.0))
		var rot := atan2(-cos(a), -sin(a))
		Egypt.mudhouse(ch, p, rot, i)
		var d := 4.0 + (i % 2) * 0.9
		var dir := Vector3(sin(rot), 0, cos(rot))
		houses.append({"door": Kit.ground(p + dir * (d * 0.5 + 0.1)), "rot": rot, "mark": Kit.ground(p + dir * (d * 0.5 + 2.4))})
	lamb = Fauna.create("sheep")
	lamb.position = Kit.ground(goshen + Vector3(0, 0, 6.0))
	ch.fauna_root.add_child(lamb)
	lamb.home = lamb.position
	lamb.discovered = true
	lamb.follow_target = ch.player
	lamb.follow_dist = 2.5
	pillar_at = Kit.ground(goshen + Vector3(90.0, 0, -50.0))
	ch.player.global_position = Kit.ground(goshen + Vector3(0, 0, 11.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(goshen, goshen + Vector3(0, 0, -17.0))
	ch.goal_override = {"pos": houses[0]["mark"], "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": goshen, "col": Color("e6c27a"), "kind": "place", "label": "Goshen"}]

func _marks() -> Array:
	var pts: Array = []
	for i in 3:
		pts.append(houses[i]["mark"])
	return pts

func on_marker(ch, idx: int) -> void:
	if _done.has("doors") and not _done.has("night") and idx < 3:
		var h: Dictionary = houses[idx]
		Exodus.blood(ch, h["door"], h["rot"])
		Kit.act(ch, "pray", 1.5)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("lamb"):
			_done["doors"] = true
			ch.goal_override = {"points": _marks(), "kind": "none"}
		elif ins.contains("pillar"):
			ch.goal_override = {"pos": pillar_at + Vector3(0, 0, 6.0), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("at midnight the Lord smote") and not _done.has("night"):
		_done["night"] = true
		_midnight(ch)
	elif t.contains("Rise up, and get you forth") and not _done.has("rise"):
		_done["rise"] = true
		_people(ch)
	elif t.contains("pillar of a cloud") and not _done.has("pillar"):
		_done["pillar"] = true
		ch.sky.hour = 8.0
		ch.set_weather("clear")
		Exodus.pillar(ch, pillar_at, false)

func _midnight(ch) -> void:
	ch.sky.hour = 0.3
	ch.set_weather("mist")
	var red := OmniLight3D.new()
	red.light_color = Color(0.9, 0.1, 0.1)
	red.light_energy = 6.0
	red.omni_range = 60.0
	red.position = goshen + Vector3(-60.0, 8.0, -20.0)
	ch.add_child(red)
	var tw: Tween = ch.create_tween()
	tw.tween_property(red, "position:x", goshen.x + 70.0, 9.0)
	tw.tween_callback(red.queue_free)

## The whole people set out behind you.
func _people(ch) -> void:
	for i in 18:
		var a := i * 0.7
		var p := Kit.person(ch, FOLK[i % FOLK.size()], goshen + Vector3(cos(a) * 14.0, 0, sin(a) * 14.0), 1.0, {"shirt": Color("c9b27a").lerp(Color("8a6a4a"), (i % 4) / 4.0), "shorts": Color("6a5a40")})
		p.target = ch.player
		p.follow = true
		p.follow_dist = 3.0 + (i % 6) * 1.4
	ch.sky.hour = 5.0
	# and the whole host behind them: they set out after the pillar in a long column
	goshen_crowd.call("go_to", pillar_at + Vector3(0, 0, 14.0), 2.2)
	for k in 5:
		var c: Node3D = Multitude.spawn(ch, goshen + Vector3(-18.0 - k * 10.0, 0, 6.0 * (k % 2)), 70, 7.0, 0.0, 50 + k)
		c.call("go_to", pillar_at + Vector3(-6.0 - k * 4.0, 0, 18.0 + k * 3.0), 2.0)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	goshen_crowd = Multitude.spawn(ch, goshen, 130, 13.0, 2.0, 36)
