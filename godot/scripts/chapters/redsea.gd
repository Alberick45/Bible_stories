extends RefCounted
## The Red Sea (Exodus 14-15). The sea is cut into the terrain (data/waters.json) and is deep, with fish below and birds above. You play Moses at the shore:
## Pharaoh's chariots behind, the sea ahead. Stretch out the rod, a dry road rises through the middle with walls of water on both sides, the people cross,
## the sea returns over the Egyptians, and Miriam sings.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Exodus := preload("res://scripts/exodus.gd")

const ROAD_X0 := 34.0
const ROAD_X1 := 122.0
const ROAD_HALF := 6.0
const ROAD_TOP := -2.2
const ActionPlay := preload("res://scripts/action.gd")

var shore: Vector3
var far: Vector3
var road: Node3D
var walls: Array = []
var chariots: Array = []
var miriam: Node3D
var _done := {}

func build(ch) -> void:
	shore = Kit.ground(Vector3(10.0, 0, 0.0))
	far = Kit.ground(Vector3(134.0, 0, 0.0))
	# the dry road: a block of sand that rises out of the deep (hidden below the sea until the sea is parted)
	road = Node3D.new()
	road.position = Vector3((ROAD_X0 + ROAD_X1) * 0.5, ROAD_TOP - 7.0 - 16.0, 0)
	ch.add_child(road)
	var sand := Props.box(road, Vector3(ROAD_X1 - ROAD_X0, 14.0, ROAD_HALF * 2.0), Vector3.ZERO, Color("c9b27a"))
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sand.mesh.get_aabb().size
	cs.shape = bs
	body.add_child(cs)
	road.add_child(body)
	# the walls of water either side (the sea's own water, standing up)
	for s in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3((ROAD_X0 + ROAD_X1) * 0.5, Terrain.WATER_LEVEL - 0.2, s * (ROAD_HALF + 0.9))
		ch.add_child(w)
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(ROAD_X1 - ROAD_X0, 1.0, 1.8)
		m.mesh = bm
		m.position.y = 0.5
		m.material_override = Props.mat(Color(0.2, 0.45, 0.72), 0.1, 0.25, 0.7)
		w.add_child(m)
		w.scale = Vector3(1.0, 0.01, 1.0)
		walls.append(w)
	for i in 5:
		var c := Node3D.new()
		c.position = Kit.ground(shore + Vector3(-24.0 - i * 3.0, 0, -8.0 + i * 4.0))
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
	miriam = Kit.person(ch, "eve", far + Vector3(6.0, 0, 4.0), 1.0, {"tint": Color("ffe3a0")})
	miriam.visible = false
	ch.player.global_position = shore + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(shore, far)
	ch.sky.hour = 5.5
	ch.goal_override = {"pos": Kit.ground(shore + Vector3(8.0, 0, 0)), "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": shore, "col": Color("e6c27a"), "kind": "place", "label": "Shore"},
		{"pos": far, "col": Color("8fb4d8"), "kind": "place", "label": "Far shore"}]

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("rod over the sea"):
			var seaward := Vector3(far.x - shore.x, 0, far.z - shore.z).normalized()
			ActionPlay.take_over(ch, "raise", shore + seaward * 16.0, 12.0)          # out in front of the people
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
	ch.set_weather("cloudy")
	Terrain.platforms.append({"x0": ROAD_X0, "x1": ROAD_X1, "z0": -ROAD_HALF, "z1": ROAD_HALF, "y": ROAD_TOP})
	var up: Tween = ch.create_tween()
	up.tween_property(road, "position:y", ROAD_TOP - 7.0, 5.0).set_trans(Tween.TRANS_SINE)
	up.tween_callback(_cross.bind(ch))
	for w in walls:
		var tw: Tween = ch.create_tween()
		tw.tween_property(w, "scale:y", 10.0, 5.0).set_trans(Tween.TRANS_SINE)

## The whole people go over on dry ground, a long column down the middle of the road.
func _cross(ch) -> void:
	for k in 7:
		var c: Node3D = Multitude.spawn(ch, Vector3(ROAD_X0 + 3.0 + k * 9.0, 0, 0), 65, 4.6, 0.0, 60 + k)
		c.call("go_to", Vector3(ROAD_X1 + 14.0 + (k % 3) * 5.0, 0, (k - 3) * 3.0), 1.9)

func _chase(ch) -> void:
	for i in chariots.size():
		var c: Node3D = chariots[i]
		var tw: Tween = ch.create_tween()
		tw.tween_property(c, "position:x", ROAD_X0 + 50.0 + i * 3.0, 14.0)

func _close(ch) -> void:
	Terrain.platforms.clear()
	var down: Tween = ch.create_tween()
	down.tween_property(road, "position:y", ROAD_TOP - 7.0 - 16.0, 3.0)
	for w in walls:
		var tw: Tween = ch.create_tween()
		tw.tween_property(w, "scale:y", 0.01, 2.0)
	for c in chariots:
		var cn: Node3D = c
		var tw2: Tween = ch.create_tween()
		tw2.tween_property(cn, "position:y", cn.position.y - 6.0, 3.0)
		tw2.tween_callback(cn.hide)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, shore + Vector3(-18.0, 0, 0), 420, 42.0, 5.0, 37)
