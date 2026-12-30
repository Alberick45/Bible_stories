extends RefCounted
## Mount Sinai (Exodus 19-20, 24). The people camp below and may not touch the mount; thunder, lightning and a trumpet; Moses climbs to the cloud and receives
## the ten commandments and the tables of stone.

const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Exodus := preload("res://scripts/exodus.gd")

var camp: Vector3
var peak: Vector3
var foot: Vector3
var tablets: Node3D
var look: Node3D
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	peak = Props.summit(120.0)
	foot = Props.flat(_taken, peak.x * 0.55, peak.z * 0.55, 40.0, 20.0)
	camp = Props.flat(_taken, foot.x - 30.0, foot.z + 30.0, 40.0, 30.0)
	Kit.camp(ch, camp, 8, 14.0, [Color("d9d0b8"), Color("c4b89a"), Color("e6dcc4"), Color("b8a888")], 1.1)
	look = Node3D.new()
	look.position = Kit.ground(foot) + Vector3(0, 3.0, 0)
	ch.add_child(look)
	for i in 10:
		var a := i * 0.65
		var p := Kit.person(ch, ["builder", "cain", "abel", "isaac", "eve"][i % 5], camp + Vector3(cos(a) * 6.0, 0, sin(a) * 6.0), 1.0, {"shirt": Color("e0d6bc"), "shorts": Color("7a6a50")})
		p.target = look
	for i in 17:          # the bounds set about the mount: low posts along its foot, with a way through for Moses
		if i == 8:
			continue
		var ang := atan2(camp.z - peak.z, camp.x - peak.x) + (i - 8) * 0.07
		var post := Kit.ground(peak + Vector3(cos(ang) * 64.0, 0, sin(ang) * 64.0))
		Props.box(ch, Vector3(0.22, 1.1, 0.22), post + Vector3(0, 0.55, 0), Color("c9b891"))
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 9.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(camp, foot)
	ch.goal_override = {"pos": Kit.ground(foot + Vector3(0, 0, 10.0)), "kind": "none"}
	tablets = Exodus.tablets(ch, Kit.ground(peak + Vector3(3.0, 0, 2.0)), 0.9)
	tablets.visible = false
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Camp"},
		{"pos": peak, "col": Color("c8d0e8"), "kind": "place", "label": "Mount Sinai"}]

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("Receive"):
			ch.goal_override = {"pos": Kit.ground(peak + Vector3(3.0, 0, 2.0)), "kind": "none"}
			tablets.visible = true
		elif ins.contains("top"):
			ch.goal_override = {"pos": Kit.ground(peak + Vector3(-6.0, 0, 5.0)), "kind": "none"}     # walk up: the goal is on the summit
		return
	var t: String = b["text"]
	if t.contains("thunders and lightnings") and not _done.has("storm"):
		_done["storm"] = true
		ch.set_weather("storm")
		ch.sky.hour = 6.5
	elif t.contains("the Lord came down upon mount Sinai") and not _done.has("fire"):
		_done["fire"] = true
		Props.fire(ch, Kit.ground(peak + Vector3(0, 0, -3.0)), 3.0, 5.0)
		Exodus.pillar(ch, peak, false)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 380, 34.0, 5.0, 38)
