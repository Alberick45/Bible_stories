extends RefCounted
## A wife for Isaac (Genesis 24). You play Abraham's eldest servant, leading ten camels to the city of Nahor. At the well at evening Rebekah
## offers you a drink and waters all your camels; you take her home across the land to Isaac, who walks in the field at eventide.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

var well_pos: Vector3
var town: Vector3
var isaac_pos: Vector3
var tent_pos: Vector3
var abraham: Node3D
var rebekah: Node3D
var laban: Node3D
var isaac: Node3D
var camels: Array = []
var villages: Array = []
var _trail := false
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	well_pos = Props.flat(_taken, 0.0, 50.0, 30.0, 20.0)
	Kit.stone_well(ch, well_pos, false)
	town = Props.flat(_taken, 20.0, 125.0, 35.0, 40.0, false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	World.village(ch, town, rng, 1, true)
	World.village(ch, Kit.ground(town + Vector3(-34, 0, 10)), rng, 2, true)
	isaac_pos = Props.flat(_taken, -105.0, -85.0, 40.0, 20.0)
	tent_pos = Kit.ground(isaac_pos + Vector3(9, 0, 0))
	Props.tent(ch, tent_pos, -PI / 2.0, Color("8a7358"))
	Props.fire(ch, Kit.ground(tent_pos + Vector3(4.5, 0, 3.0)), 0.9, 1.8)
	isaac = Kit.person(ch, "isaac", isaac_pos)
	# the master's ten camels with their burdens of goods
	for i in 10:
		var c: Node3D = Fauna.create("camel")
		var p := Kit.ground(Vector3(-3.0 + (i % 5) * 2.4, 0, -4.0 - (i / 5) * 3.2))
		c.position = p
		ch.fauna_root.add_child(c)
		c.home = p
		c.radius = 2.5
		c.discovered = true
		camels.append(c)
		Props.box(c, Vector3(0.45, 0.28, 0.38), Vector3(0, 2.1, 0.1), Color("9b3b2a").darkened(0.1 * (i % 3)))
	abraham = Kit.person(ch, "elder", Vector3(3.5, 0, 1.5))
	abraham.target = ch.player
	rebekah = Kit.person(ch, "eve", Kit.ground(town + Vector3(-8, 0, -10)), 1.0, {"tint": Color("cfe8c0")})
	# she is already at the well, drawing water for the evening, when the servant arrives
	rebekah.position = Kit.ground(well_pos + Vector3(3.0, 0, 2.5))
	var pitcher := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.1
	cm.bottom_radius = 0.17
	cm.height = 0.42
	pitcher.mesh = cm
	pitcher.position = Vector3(0.3, 1.5, 0.0)
	pitcher.material_override = Props.mat(Color("a8683a"), 0.9)
	rebekah.add_child(pitcher)
	laban =Kit.person(ch, "nimrod", Kit.ground(town + Vector3(6, 0, -6)))
	laban.visible = false
	ch.goal_override = {"pos": well_pos + Vector3(0, 0, -4.0), "kind": "none"}
	villages = [{"pos": town, "col": Color("c9985a"), "kind": "place", "label": "City of Nahor"}]
	villages.append_array(World.villages(ch, 6, 24, [Vector3.ZERO, well_pos, town, isaac_pos], ["Haran", "Padan-aram", "Beer-lahai-roi", "Gerar", "Beersheba", "Hebron"], 3, 60.0, 58.0))
	_crowds(ch)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": well_pos, "col": Color("7fd0ff"), "kind": "place", "label": "The well"},
		{"pos": isaac_pos, "col": Color("e6c27a"), "kind": "place", "label": "Isaac"}]
	out.append_array(villages)
	return out

func process(_ch, _delta: float) -> void:
	if _trail:       # the caravan follows you
		Kit.trail(camels, _ch.player, 2.8)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("eldest servant") and not _done.has("a"):
		_done["a"] = true
		abraham.gesture("talk")
		Props.bubble(abraham, "Go to my country and take a wife for Isaac", 5.0, 2.4)
	elif t.contains("took ten camels") and not _done.has("go"):
		_done["go"] = true
		_trail = true
		abraham.gesture("wave")
		ch.sky.hour = 16.5
	elif t.contains("camels to kneel down") and not _done.has("kneel"):
		_done["kneel"] = true
		_trail = false
		var i := 0
		for c in camels:
			var p := Kit.ground(well_pos + Vector3(-7 + (i % 5) * 3.0, 0, -9.0 - (i / 5) * 3.5))
			c.home = p
			c.radius = 1.5
			i += 1
	elif t.contains("Rebekah came out") and not _done.has("beka"):
		_done["beka"] = true
		# she comes over from the well to the servant, who watches her
		rebekah.walk_to(Kit.ground(ch.player.global_position + Vector3(2.0, 0, 1.0)), 1.8)
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, rebekah.global_position)
	elif t.contains("Drink, my lord") and not _done.has("drink"):
		_done["drink"] = true
		rebekah.gesture("talk")
		Kit.act(ch, "pray", 3.0)
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, rebekah.global_position)
		Props.bubble(rebekah, "Drink, my lord", 4.0)
		for c in camels:       # she waters every one of the ten
			c.home = Kit.ground(well_pos + Vector3(randf_range(-6, 6), 0, randf_range(-9, -4)))
	elif t.contains("golden earring") and not _done.has("gold"):
		_done["gold"] = true
		Props.bubble(ch.player, "A golden earring and two bracelets", 4.5, 2.6)
		Sfx.play_chime(ch)
	elif t.contains("Laban ran out") and not _done.has("laban"):
		_done["laban"] = true
		laban.visible = true
		laban.walk_to(Kit.ground(well_pos + Vector3(-3.5, 0, -2.0)), 3.6)
		Props.bubble(laban, "Come in, thou blessed of the Lord!", 5.0)
	elif t.contains("Wilt thou go with this man") and not _done.has("go2"):
		_done["go2"] = true
		rebekah.gesture("talk")
	elif t.contains("I will go") or t.contains("Hinder me not"):
		if not _done.has("follow"):
			_done["follow"] = true
			rebekah.target = ch.player
			rebekah.follow = true
			rebekah.follow_dist = 3.0
			_trail = true
			ch.goal_override = {"pos": isaac_pos + Vector3(4, 0, 4), "kind": "none"}
			ch.sky.hour = 17.8
	elif t.contains("went out to meditate") and not _done.has("med"):
		_done["med"] = true
		_trail = false
		isaac.gesture("wave")
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, isaac.global_position)
	elif t.contains("lighted off the camel") and not _done.has("light"):
		_done["light"] = true
		rebekah.gesture("wave")
		isaac.walk_to(Kit.ground(rebekah.global_position + Vector3(2.5, 0, 1.0)), 2.2)
		Props.bubble(rebekah, "Who is this man?", 3.5)
	elif t.contains("into his mother Sarah's tent") and not _done.has("tent"):
		_done["tent"] = true
		rebekah.follow = false
		rebekah.walk_to(tent_pos + Vector3(2.8, 0, 0), 1.6)
		isaac.walk_to(tent_pos + Vector3(3.6, 0, 1.0), 1.6)
		Sfx.play_chime(ch)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, town, 70, 30.0, 8.0, 15)
	Multitude.spawn(ch, well_pos, 12, 7.0, 2.0, 16)
