extends RefCounted
## The Red Sea (Exodus 14-15). You play Moses at the shore: Pharaoh's chariots behind, the sea ahead. Stretch out the rod, cross between the walls of water,
## watch the sea return, and hear Miriam's song.

const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/kit.gd")
const Exodus := preload("res://scripts/exodus.gd")

const SEA := Color("2f6f9a")

var shore: Vector3
var far: Vector3
var mid_water: Node3D
var walls: Array = []
var chariots: Array = []
var miriam: Node3D
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	shore = Props.flat(_taken, -40.0, 0.0, 40.0, 40.0)
	var cx := shore.x + 40.0
	Exodus.water(ch, Vector3(cx, 0, shore.z - 20.0), 64.0, 30.0, SEA, 0.9, 8.0)
	Exodus.water(ch, Vector3(cx, 0, shore.z + 20.0), 64.0, 30.0, SEA, 0.9, 8.0)
	mid_water = Exodus.water(ch, Vector3(cx, 0, shore.z), 64.0, 10.0, SEA, 0.9, 8.0)
	for s in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(cx, _top_h(cx, shore.z) - 0.2, shore.z + s * 5.6)
		ch.add_child(w)
		var m := Props.box(w, Vector3(64.0, 1.0, 1.6), Vector3(0, 0.5, 0), SEA)
		m.material_override = Props.mat(SEA, 0.1, 0.0, 0.8)
		w.scale = Vector3(1.0, 0.01, 1.0)
		walls.append(w)
	far = Kit.ground(Vector3(cx + 38.0, 0, shore.z))
	for i in 5:
		var c := Node3D.new()
		c.position = Kit.ground(shore + Vector3(-34.0 - i * 3.0, 0, -8.0 + i * 4.0))
		ch.add_child(c)
		Props.box(c, Vector3(1.4, 0.5, 1.0), Vector3(0, 0.7, 0), Color("c9a24a"))
		Props.box(c, Vector3(0.12, 1.2, 1.4), Vector3(0.6, 0.8, 0), Color("7a5a2a"))
		var d := Kit.person(ch, "nimrod", c.position, 1.0, {"shirt": Color("c9a24a"), "shorts": Color("3a2a2a")})
		d.reparent(c)
		d.position = Vector3(0, 0.45, 0)
		chariots.append(c)
	for i in 12:
		var a := i * 0.8
		var p := Kit.person(ch, ["builder", "cain", "abel", "isaac", "eve"][i % 5], shore + Vector3(-6.0 + cos(a) * 6.0, 0, sin(a) * 6.0), 1.0, {"shirt": Color("c9b27a"), "shorts": Color("6a5a40")})
		p.target = ch.player
		p.follow = true
		p.follow_dist = 3.0 + (i % 5) * 1.5
	miriam = Kit.person(ch, "eve", far + Vector3(6.0, 0, 4.0), 1.0, {"shirt": Color("e8d8a8"), "shorts": Color("c9a96a")})
	miriam.visible = false
	ch.player.global_position = Kit.ground(shore) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(shore, far)
	ch.sky.hour = 5.5
	ch.goal_override = {"pos": Kit.ground(shore + Vector3(4.0, 0, 0)), "kind": "none"}

func _top_h(x: float, z: float) -> float:
	var top := -100.0
	for dx in [-30.0, 0.0, 30.0]:
		top = maxf(top, Kit.ground(Vector3(x + dx, 0, z)).y)
	return top

func map_pins(_ch) -> Array:
	return [{"pos": shore, "col": Color("e6c27a"), "kind": "place", "label": "Shore"},
		{"pos": far, "col": Color("8fb4d8"), "kind": "place", "label": "Far shore"}]

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("Cross"):
			ch.goal_override = {"pos": far, "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("Moses stretched out his hand over the sea") and not _done.has("part"):
		_done["part"] = true
		_part(ch)
	elif t.contains("Egyptians pursued") and not _done.has("chase"):
		_done["chase"] = true
		_chase(ch)
	elif t.contains("the waters may come again") and not _done.has("close"):
		_done["close"] = true
		_close(ch)
	elif t.contains("Miriam the prophetess") and not _done.has("miriam"):
		_done["miriam"] = true
		miriam.visible = true
		miriam.hold("pray")

func _part(ch) -> void:
	Kit.act(ch, "pray", 3.0)
	ch.sky.hour = 6.5
	mid_water.visible = false
	for w in walls:
		var tw: Tween = ch.create_tween()
		tw.tween_property(w, "scale:y", 9.0, 4.0)

func _chase(ch) -> void:
	for i in chariots.size():
		var c: Node3D = chariots[i]
		var tw: Tween = ch.create_tween()
		tw.tween_property(c, "position:x", shore.x + 30.0 + i * 3.0, 14.0)

func _close(ch) -> void:
	mid_water.visible = true
	for w in walls:
		var tw: Tween = ch.create_tween()
		tw.tween_property(w, "scale:y", 0.01, 2.0)
	for c in chariots:
		var cn: Node3D = c
		var tw2: Tween = ch.create_tween()
		tw2.tween_property(cn, "position:y", cn.position.y - 4.0, 3.0)
		tw2.tween_callback(cn.hide)
