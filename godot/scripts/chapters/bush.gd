extends RefCounted
## The burning bush (Exodus 3-4). You play Moses, keeping Jethro's flock; you lead it to Horeb, turn aside to the bush that burns and is not consumed,
## hear the call, see the rod become a serpent, and meet Aaron in the mount of God.

const Props := preload("res://scripts/props.gd")
const Kit := preload("res://scripts/kit.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Exodus := preload("res://scripts/exodus.gd")

var bush_pos: Vector3
var bush: Node3D
var aaron: Node3D
var flock: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	var start := Props.flat(_taken, -20.0, 20.0, 30.0, 30.0)
	bush_pos = Props.flat(_taken, 70.0, -60.0, 40.0, 40.0)
	bush = Exodus.bush(ch, bush_pos)
	bush.visible = false           # it is seen only when Moses draws near
	for i in 7:
		var s: Node3D = Fauna.create("sheep" if i % 3 != 2 else "goat")
		s.position = Kit.ground(start + Vector3(-4.0 + i * 1.5, 0, 6.0 + (i % 2) * 2.0))
		ch.fauna_root.add_child(s)
		s.home = s.position
		s.discovered = true
		s.follow_target = ch.player
		s.follow_dist = 3.5 + i * 0.9
		flock.append(s)
	aaron = Kit.person(ch, "elder", bush_pos + Vector3(40.0, 0, 40.0), 1.0, {"shirt": Color("e8e0cc"), "shorts": Color("c9a96a")})
	aaron.visible = false
	ch.player.global_position = Kit.ground(start) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(start, bush_pos)
	ch.goal_override = {"pos": Kit.ground(bush_pos + Vector3(4.5, 0, 0)), "kind": "none"}

func map_pins(_ch) -> Array:
	return [{"pos": bush_pos, "col": Color("ff9a3a"), "kind": "place", "label": "Horeb"}]

func process(ch, _delta: float) -> void:
	if not bush.visible and ch.player.global_position.distance_to(bush_pos) < 55.0:
		bush.visible = true
	for s in flock:
		var sn: Node3D = s
		if sn.global_position.distance_to(ch.player.global_position) > 45.0:
			sn.global_position = Kit.ground(ch.player.global_position + Vector3(-3.0, 0, 5.0))

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		if String(b["instruction"]).contains("Aaron"):
			aaron.visible = true
			aaron.target = ch.player
			ch.goal_override = {"pos": Kit.ground(aaron.global_position), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("I will now turn aside") and not _done.has("aside"):
		_done["aside"] = true
		bush.visible = true
		Kit.act(ch, "pray", 3.0)
	elif t.contains("serpent") and not _done.has("serpent"):
		_done["serpent"] = true
		var sn := Exodus.snake(ch, Kit.ground(ch.player.global_position + Vector3(0, 0, -2.5)))
		sn.create_tween().tween_callback(sn.queue_free).set_delay(5.0)
	elif t.contains("leprous") and not _done.has("leper"):
		_done["leper"] = true
		Props.bubble(ch.player, "Leprous as snow", 3.5)
	elif t.contains("Go into the wilderness to meet Moses") and not _done.has("aaron"):
		_done["aaron"] = true
		aaron.visible = true
	elif t.contains("gathered together all the elders") and not _done.has("elders"):
		_done["elders"] = true
		aaron.target = ch.player
		aaron.follow = true
		aaron.follow_dist = 2.5
		for i in 3:
			var e := Kit.person(ch, "elder", ch.player.global_position + Vector3(-6.0 + i * 3.0, 0, 8.0))
			e.target = ch.player
			e.follow = true
			e.follow_dist = 4.0 + i * 1.2
