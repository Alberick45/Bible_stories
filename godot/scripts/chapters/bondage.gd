extends RefCounted
## Israel in bondage (Exodus 1-2). You play Moses. Pharaoh sets taskmasters over the Hebrews, the baby is hidden in an ark of bulrushes, Pharaoh's daughter draws
## him out of the Nile, the grown Moses sees his people's burdens, flees, and rests at the well in Midian.

const Terrain := preload("res://scripts/terrain.gd")
const Waters := preload("res://scripts/waters.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")

const WORKERS := ["builder", "cain", "abel", "isaac"]

var river: Vector3
var dir: Vector3
var bank_dir: Vector3
var half := 9.0
var stand: Vector3
var pr_spawn: Vector3
var reeds: Vector3
var yard: Vector3
var midian: Vector3
var basket: Node3D
var baby: Node3D
var princess: Node3D
var maidens: Array = []
var taskmaster: Node3D
var workers: Array = []
var daughters: Array = []
var well: Dictionary
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	var nile: Dictionary = Waters.feature("river")
	half = float(nile["width"]) * 0.5
	var info: Dictionary = Waters.nearest_on_path(nile["pts"], Vector3(-70.0, 0, 40.0))
	river = info["pt"]
	dir = info["dir"]
	var nrm: Vector3 = info["normal"]
	bank_dir = nrm if nrm.x > 0.0 else -nrm          # the near (east) bank, towards the start of the map
	var edge := Waters.dry_from(river, bank_dir, half * 0.5)          # where the bank is really dry
	reeds = edge + bank_dir * 1.0
	stand = edge + bank_dir * 12.0
	pr_spawn = edge + bank_dir * 26.0 + dir * 16.0
	_nile(ch)
	# the brick yard: pits, stacks of mud brick, houses of the Hebrews, workers and a taskmaster
	yard = Props.flat(_taken, -25.0, -75.0, 40.0, 40.0)
	_brick_yard(ch)
	# Midian: a well in open country with a flock and Jethro's daughters
	midian = Props.flat(_taken, 100.0, 60.0, 40.0, 40.0)
	well = Kit.stone_well(ch, midian, false)
	for i in 7:
		var a := i * TAU / 7.0
		var d := Kit.person(ch, "eve", midian + Vector3(cos(a) * 9.0, 0, sin(a) * 9.0), 1.0, {"shirt": Color("9a5a3a").lerp(Color("5a7a9a"), float(i) / 7.0)})
		d.visible = false
		daughters.append(d)
	for i in 5:
		var s: Node3D = Fauna.create("sheep")
		s.position = Kit.ground(midian + Vector3(12.0 + i * 2.0, 0, -6.0 + (i % 3) * 3.0))
		ch.fauna_root.add_child(s)
		s.home = s.position
		s.radius = 5.0
	# Pharaoh's daughter and her maidens wait out of sight until the ark is found
	princess = Kit.person(ch, "eve", pr_spawn, 1.0, {"shirt": Color("f2ead4"), "shorts": Color("d9aa3a")})
	princess.visible = false
	for i in 3:
		var m := Kit.person(ch, "eve", pr_spawn + Vector3(i * 1.6, 0, 2.0), 1.0, {"shirt": Color("e6d8b8"), "shorts": Color("c9a96a")})
		m.visible = false
		maidens.append(m)
	ch.player.global_position = Kit.ground(stand) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, reeds)
	ch.goal_override = {"pos": reeds, "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": river, "col": Color("5aa0c8"), "kind": "place", "label": "The Nile"},
		{"pos": yard, "col": Color("b08a5a"), "kind": "place", "label": "Brick yard"},
		{"pos": midian, "col": Color("e6c27a"), "kind": "place", "label": "Midian"}]

## The Nile is cut into the terrain (data/waters.json); here are its reeds along both banks, and the basket floating in the reed fringe.
func _nile(ch) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	for i in 70:
		var t := rng.randf_range(-40.0, 40.0)
		var side := 1.0 if i % 2 == 0 else -1.0
		var sp := Waters.dry_from(river + dir * t, bank_dir * side, 1.0)
		_reed(ch, sp - bank_dir * side * rng.randf_range(0.0, 2.2), rng)
	for i in 22:         # the reeds where the ark is hidden are denser
		_reed(ch, reeds + dir * rng.randf_range(-3.5, 3.5) - bank_dir * rng.randf_range(0.0, 2.6), rng)
	basket = Node3D.new()
	basket.position = Vector3(reeds.x, Terrain.WATER_LEVEL + 0.06, reeds.z) - bank_dir * 2.4
	ch.add_child(basket)
	Props.box(basket, Vector3(1.0, 0.35, 0.65), Vector3(0, 0.15, 0), Color("8a6a3a"))
	Props.box(basket, Vector3(0.8, 0.12, 0.45), Vector3(0, 0.36, 0), Color("c9a96a"))
	baby = Props.box(basket, Vector3(0.38, 0.2, 0.22), Vector3(0, 0.46, 0), Color("e8c8a0"))
	baby.visible = false
	basket.visible = false
	var bob: Tween = basket.create_tween().set_loops()
	bob.tween_property(basket, "position:y", Terrain.WATER_LEVEL + 0.1, 1.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property(basket, "position:y", Terrain.WATER_LEVEL + 0.03, 1.6).set_trans(Tween.TRANS_SINE)

func _reed(parent: Node3D, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var h := rng.randf_range(1.6, 3.0)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = 0.05
	cm.height = h
	cm.radial_segments = 5
	mi.mesh = cm
	var g := Kit.ground(pos)
	mi.position = g + Vector3(0, h * 0.5, 0)
	mi.rotation = Vector3(rng.randf_range(-0.15, 0.15), 0, rng.randf_range(-0.15, 0.15))
	mi.material_override = Props.mat(Color("6f8a3a").lerp(Color("a8a05a"), rng.randf()), 0.9)
	parent.add_child(mi)
	var tip := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.07
	sm.bottom_radius = 0.07
	sm.height = 0.35
	sm.radial_segments = 5
	tip.mesh = sm
	tip.position = Vector3(0, h * 0.5, 0)
	tip.material_override = Props.mat(Color("5a3a1a"), 0.9)
	mi.add_child(tip)

func _brick_yard(ch) -> void:
	Kit.pit(ch, yard + Vector3(-6.0, 0, 0.0))
	Kit.pit(ch, yard + Vector3(6.0, 0, 4.0))
	for i in 8:
		var a := i * 0.9
		Props.box(ch, Vector3(1.6, 0.9, 0.8), Kit.ground(yard + Vector3(cos(a) * 12.0, 0, sin(a) * 12.0)) + Vector3(0, 0.45, 0), Color("b88a52"), a)
		Props.box(ch, Vector3(1.4, 0.5, 0.7), Kit.ground(yard + Vector3(cos(a) * 12.0, 0, sin(a) * 12.0)) + Vector3(0, 1.1, 0), Color("a67a46"), a + 0.2)
	for i in 5:
		Egypt.mudhouse(ch, Kit.ground(yard + Vector3(-22.0 + i * 11.0, 0, -22.0)), 0.0, i)
	taskmaster = Kit.person(ch, "nimrod", yard + Vector3(2.0, 0, -4.0), 1.05, {"shirt": Color("e8e0cc"), "shorts": Color("6a4a2a")})
	for i in 6:
		var w := Kit.person(ch, WORKERS[i % WORKERS.size()], yard + Vector3(-6.0 + i * 2.2, 0, 6.0 + (i % 2) * 3.0), 1.0, {"shirt": Color("a89878"), "shorts": Color("6a5a40")})
		workers.append(w)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		if String(b["instruction"]).contains("Flee"):
			ch.goal_override = {"pos": Kit.ground(midian + Vector3(4.0, 0, 3.0)), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("set over them taskmasters") and not _done.has("tasks"):
		_done["tasks"] = true
		await Kit.teleport(ch, yard + Vector3(0, 0, 14.0), Kit.yaw_to(yard + Vector3(0, 0, 14.0), yard))
		taskmaster.gesture("angry")
	elif t.contains("took for him an ark of bulrushes") and not _done.has("ark"):
		_done["ark"] = true
		await Kit.teleport(ch, stand, Kit.yaw_to(stand, reeds))
		basket.visible = true
		baby.visible = true
	elif t.contains("daughter of Pharaoh came down") and not _done.has("princess"):
		_done["princess"] = true
		_princess_arrives(ch)
	elif t.contains("And the child grew") and not _done.has("grew"):
		_done["grew"] = true
		Props.bubble(princess, "Moses", 3.0)
	elif t.contains("looked on their burdens") and not _done.has("burdens"):
		_done["burdens"] = true
		_brick_scene(ch)
	elif t.contains("Moses feared") and not _done.has("feared"):
		_done["feared"] = true
		Props.bubble(ch.player, "Surely this thing is known.", 4.0)
	elif t.contains("priest of Midian had seven daughters") and not _done.has("daughters"):
		_done["daughters"] = true
		for d in daughters:
			(d as Node3D).visible = true
			(d as Node3D).target = well["well"]
	elif t.contains("Moses stood up and helped them") and not _done.has("helped"):
		_done["helped"] = true
		Kit.act(ch, "pray", 2.5)
	elif t.contains("Zipporah") and not _done.has("zip"):
		_done["zip"] = true
		(daughters[0] as Node3D).target = ch.player

func _princess_arrives(ch) -> void:
	princess.visible = true
	princess.global_position = Kit.ground(pr_spawn)
	princess.target = basket
	princess.follow = true
	princess.follow_dist = 2.0
	for i in maidens.size():
		var m: Node3D = maidens[i]
		m.visible = true
		m.global_position = Kit.ground(pr_spawn + Vector3(i * 1.6, 0, 2.0))
		m.target = princess
		m.follow = true
		m.follow_dist = 2.5 + i * 0.8

## Moses, grown, goes out among the brick pits; the cruel taskmaster is struck down off-screen and Moses hides the matter.
func _brick_scene(ch) -> void:
	await Kit.teleport(ch, yard + Vector3(0, 0, 16.0), Kit.yaw_to(yard + Vector3(0, 0, 16.0), yard))
	taskmaster.gesture("angry")
	(workers[0] as Node3D).hold("pray")
	var tw: Tween = ch.create_tween()
	tw.tween_interval(9.0)
	tw.tween_callback(func():
		if is_instance_valid(taskmaster):
			taskmaster.visible = false)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, yard, 170, 30.0, 4.0, 33)
