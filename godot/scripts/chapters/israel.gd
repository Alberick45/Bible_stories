extends RefCounted
## "I am Joseph" and the end of Genesis (Genesis 45-50). You play Joseph, governor of Egypt. You reveal yourself to your brothers, send for Jacob, meet him in
## Goshen, gather at his bedside as he blesses his sons and dies, carry him to the cave of Machpelah, forgive your brothers, and at last die in Egypt with the promise.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Rig := preload("res://scripts/rig.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")

const BROS := ["builder", "nimrod", "cain", "abel", "isaac", "builder", "cain", "nimrod", "abel"]
const ROBE := [Color("8a4a3a"), Color("5a6a8a"), Color("7a6a3a"), Color("4a7a5a"), Color("8a5a7a"), Color("6a5a48"), Color("a06a3a"), Color("4a5a6a"), Color("7a4a4a")]

var city: Dictionary
var camp: Vector3
var beersheba: Vector3
var goshen: Vector3
var cave: Vector3
var jacob: Node3D
var benjamin: Node3D
var courtiers: Array = []
var brothers: Array = []
var procession: Array = []
var bed: Node3D
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	city = Egypt.city(ch, _taken, 40.0, -90.0, 23)
	var hall: Vector3 = city["palace"]["hall"]
	for i in 4:
		var c := Kit.person(ch, ["builder", "isaac", "abel", "cain"][i], hall + Vector3(-7.0 + i * 4.6, 0, 6.5), 1.0, {"shirt": Color("eee6d2"), "shorts": Color("2f6fa8")})
		courtiers.append(c)
	for i in BROS.size():
		var b := Kit.person(ch, BROS[i], hall + Vector3(-7.0 + i * 1.75, 0, 2.5 + (i % 2) * 1.4), 1.0, {"shirt": ROBE[i], "shorts": ROBE[i].darkened(0.35)})
		b.hold("pray")
		brothers.append(b)
	benjamin = Kit.person(ch, "youth", hall + Vector3(0.0, 0, 5.0), 0.95, {"shirt": Color("5a8aa8"), "shorts": Color("3a4a5a"), "sneakers": Color("3a2a1a")})
	benjamin.hold("pray")
	camp = Props.flat(_taken, 20.0, 110.0, 40.0, 40.0)
	Kit.camp(ch, camp, 4, 12.0, [Color("7d6a52"), Color("8a7358"), Color("6f5c46")], 1.1)
	jacob = Kit.person(ch, "elder", camp + Vector3(3, 0, -3))
	jacob.visible = false
	beersheba = Props.flat(_taken, -110.0, 90.0, 40.0, 40.0)
	Props.stone_altar(ch, beersheba, 1.0)
	goshen = Props.flat(_taken, 120.0, -10.0, 40.0, 40.0)
	Props.tent(ch, goshen + Vector3(16, 0, 4), 0.4, Color("8a7358"))
	bed = Node3D.new()
	bed.position = Kit.ground(goshen + Vector3(16, 0, 4))
	ch.add_child(bed)
	Props.box(bed, Vector3(1.0, 0.35, 2.0), Vector3(0, 0.2, 0), Color("6a4a2a"))
	cave = Props.flat(_taken, 90.0, 140.0, 50.0, 40.0)
	_cave(ch)
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, -3.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, hall + Vector3(0, 0, 8.0))
	ch.sky.hour = 10.0
	ch.goal_override = {"points": _brother_points(), "kind": "none"}
	_crowds(ch)

func _cave(ch) -> void:
	var rock := Color("8a8070")
	Props.box(ch, Vector3(14.0, 5.0, 9.0), Kit.ground(cave) + Vector3(0, 2.0, -2.0), rock)
	Props.box(ch, Vector3(10.0, 3.0, 6.0), Kit.ground(cave) + Vector3(0, 5.2, -2.0), rock.darkened(0.08))
	Props.box(ch, Vector3(2.4, 3.0, 0.3), Kit.ground(cave) + Vector3(0, 1.4, 2.55), Color("120e0a"))
	Props.solid(ch, Vector3(14.0, 5.0, 9.0), Kit.ground(cave) + Vector3(0, 2.0, -2.0))

func _brother_points() -> Array:
	var hall: Vector3 = city["palace"]["hall"]
	var pts: Array = []
	for i in [0, 4, 8]:
		pts.append(Kit.ground(hall + Vector3(-7.0 + i * 1.75, 0, 5.0)))
	return pts

func map_pins(_ch) -> Array:
	return [{"pos": city["centre"], "col": Color("e0b43a"), "kind": "place", "label": "Egypt"},
		{"pos": goshen, "col": Color("e6c27a"), "kind": "place", "label": "Goshen"},
		{"pos": cave, "col": Color("9a9a9a"), "kind": "place", "label": "Machpelah"}]

func on_marker(ch, _idx: int) -> void:
	Sfx.play_chime(ch)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins: String = b["instruction"]
		if ins.contains("Ride out"):
			_to_gate(ch)
			ch.goal_override = {"pos": goshen, "kind": "none"}
		elif ins.contains("bedside"):
			ch.goal_override = {"points": _bed_points(), "kind": "none"}
		elif ins.contains("Machpelah"):
			ch.goal_override = {"pos": Kit.ground(cave + Vector3(0, 0, 6.0)), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("Cause every man to go out") and not _done.has("out"):
		_done["out"] = true
		for c in courtiers:
			c.walk_to(Kit.ground(city["palace"]["door"] + Vector3(randf_range(-4, 4), 0, 6.0)), 2.6)
		ch.player.do_action("talk")
	elif t.contains("And he wept aloud") and not _done.has("wept"):
		_done["wept"] = true
		Props.bubble(ch.player, "I am Joseph!", 4.0)
		Sfx.play_chime(ch)
		for br in brothers:
			(br as Node3D).release()
			(br as Node3D).target = ch.player
	elif t.contains("I am Joseph your brother, whom ye sold") and not _done.has("sold"):
		_done["sold"] = true
		ch.player.do_action("wave")
	elif t.contains("Haste ye, and go up to my father") and not _done.has("haste"):
		_done["haste"] = true
		_send_brothers(ch)
	elif t.contains("came into the land of Canaan unto Jacob") and not _done.has("canaan"):
		_done["canaan"] = true
		_canaan(ch)
	elif t.contains("It is enough") and not _done.has("enough"):
		_done["enough"] = true
		jacob.gesture("wave")
	elif t.contains("came to Beersheba") and not _done.has("beersheba"):
		_done["beersheba"] = true
		_beersheba(ch)
	elif t.contains("fell on his neck, and wept on his neck a good while") and not _done.has("meet"):
		_done["meet"] = true
		_meeting(ch)
	elif t.contains("Bury me not") and not _done.has("bury"):
		_done["bury"] = true
		_bedside(ch)
	elif t.contains("Judah, thou art he whom") and not _done.has("judah"):
		_done["judah"] = true
		Props.bubble(brothers[1], "Judah", 3.0)
	elif t.contains("yielded up the ghost") and not _done.has("died"):
		_done["died"] = true
		_jacob_dies(ch)
	elif t.contains("Egyptians mourned for him") and not _done.has("mourn"):
		_done["mourn"] = true
		Kit.act(ch, "pray", 5.0)
	elif t.contains("went up to bury his father") and not _done.has("funeral"):
		_done["funeral"] = true
		_funeral(ch)
	elif t.contains("Joseph will peradventure hate us") and not _done.has("fear"):
		_done["fear"] = true
		_cave_scene(ch)
	elif t.contains("Fear not: for am I in the place of God") and not _done.has("forgive"):
		_done["forgive"] = true
		ch.player.do_action("talk")
	elif t.contains("lived an hundred and ten years") and not _done.has("old"):
		_done["old"] = true
		ch.sky.hour = 17.0
	elif t.contains("I die: and God will surely visit you") and not _done.has("die"):
		_done["die"] = true
		_deathbed(ch)
	elif t.contains("So Joseph died") and not _done.has("end"):
		_done["end"] = true
		_end(ch)

func _send_brothers(ch) -> void:
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.target = null
		br.walk_to(Kit.ground(city["gate"] + Vector3(randf_range(-30, 30), 0, 60.0)), 2.6)
	benjamin.walk_to(Kit.ground(city["gate"] + Vector3(0, 0, 55.0)), 2.6)
	Sfx.play_chime(ch)

func _canaan(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 16.5
	jacob.visible = true
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 9.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	jacob.global_position = Kit.ground(camp + Vector3(1.0, 0, 2.0))
	jacob.target = ch.player
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.global_position = Kit.ground(camp + Vector3(-6.0 + i * 1.5, 0, 6.5))
		br.target = jacob
	benjamin.global_position = Kit.ground(camp + Vector3(-9.0, 0, 6.0))
	jacob.hold("sleep")
	ch.hud.fade_in(1.2)

func _beersheba(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 23.0
	jacob.release()
	Props.fire(ch, beersheba + Vector3(0, 0, -3.0), 0.9, 2.0)
	jacob.global_position = Kit.ground(beersheba + Vector3(0, 0, 4.0))
	jacob.target = null
	jacob.hold("pray")
	ch.player.global_position = Kit.ground(beersheba + Vector3(5.0, 0, 8.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, beersheba)
	var beam := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.2
	cm.bottom_radius = 1.2
	cm.height = 40.0
	beam.mesh = cm
	beam.material_override = Props.mat(Color(1.0, 0.92, 0.7, 0.18), 1.0, 1.5, 0.18)
	beam.position = Kit.ground(beersheba + Vector3(0, 0, 4.0)) + Vector3(0, 20.0, 0)
	ch.add_child(beam)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.9, 0.65)
	light.light_energy = 3.0
	light.omni_range = 16.0
	light.position = Vector3(0, 2.0, 0)
	beam.add_child(light)
	Sfx.play_chime(ch)
	ch.hud.fade_in(1.4)

func _to_gate(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	for n in ch.get_children():
		if n is MeshInstance3D and (n as MeshInstance3D).mesh is CylinderMesh and ((n as MeshInstance3D).mesh as CylinderMesh).height == 40.0:
			n.queue_free()
	ch.sky.hour = 10.0
	var g: Vector3 = city["gate"]
	ch.player.global_position = Kit.ground(g + Vector3(0, 0, 4.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, goshen)
	# Israel's caravan arrives at Goshen: Jacob, his sons and their flocks.
	jacob.release()
	jacob.global_position = Kit.ground(goshen + Vector3(-60, 0, 30))
	jacob.walk_to(Kit.ground(goshen + Vector3(-6, 0, 2)), 2.2)
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.release()
		br.global_position = Kit.ground(goshen + Vector3(-64 - i * 1.5, 0, 31 + (i % 2) * 2))
		br.walk_to(Kit.ground(goshen + Vector3(-10 - i * 1.2, 0, 6 + (i % 3))), 2.2)
	for i in 3:
		var c: Node3D = Fauna.create("camel")
		c.position = Kit.ground(goshen + Vector3(-66 - i * 3, 0, 24))
		ch.fauna_root.add_child(c)
		c.home = Kit.ground(goshen + Vector3(-14 - i * 3, 0, -4))
		c.radius = 3.0
		c.discovered = true
	ch.hud.fade_in(1.0)

func _meeting(ch) -> void:
	Props.bubble(jacob, "Now let me die, since I have seen thy face", 5.0, 2.6)
	Sfx.play_chime(ch)

func _bed_points() -> Array:
	var pts: Array = []
	for i in 3:
		var a := i * TAU / 3.0 + 1.0
		pts.append(Kit.ground(bed.global_position + Vector3(cos(a) * 3.2, 0, sin(a) * 3.2)))
	return pts

func _bedside(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 18.5
	jacob.release()
	jacob.global_position = bed.global_position + Vector3(0, 0.25, 0)
	jacob.rotation.y = 0.0
	jacob.hold("sleep")
	ch.player.global_position = Kit.ground(bed.global_position + Vector3(2.5, 0, 2.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, bed.global_position)
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.release()
		var a := i * TAU / brothers.size()
		br.global_position = Kit.ground(bed.global_position + Vector3(cos(a) * 4.5, 0, sin(a) * 4.5))
		br.target = jacob
	ch.hud.fade_in(1.2)

func _jacob_dies(ch) -> void:
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.25
	sm.height = 0.5
	orb.mesh = sm
	orb.material_override = Props.mat(Color(1.0, 0.95, 0.8), 0.3, 4.0)
	orb.position = bed.global_position + Vector3(0, 1.4, 0)
	ch.add_child(orb)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.9, 0.7)
	light.light_energy = 3.0
	light.omni_range = 12.0
	orb.add_child(light)
	var tw: Tween = ch.create_tween()
	tw.tween_property(orb, "position:y", orb.position.y + 22.0, 7.0).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(orb.queue_free)
	ch.hud.set_veil(0.4, 3.0)
	Sfx.play_chime(ch)

## Jacob's body is carried out of Egypt by a very great company.
func _funeral(ch) -> void:
	await ch.hud.fade_out(1.0).finished
	if not is_instance_valid(ch):
		return
	ch.hud.set_veil(0.0, 0.5)
	ch.sky.hour = 8.0
	jacob.visible = false
	var start: Vector3 = Kit.ground(goshen + Vector3(0, 0, 40.0))
	ch.player.global_position = start + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(start, cave)
	var bier := Node3D.new()
	bier.position = start + Vector3(0, 0, -6.0)
	ch.add_child(bier)
	Props.box(bier, Vector3(0.9, 0.6, 2.2), Vector3(0, 1.2, 0), Egypt.GOLD)
	Props.box(bier, Vector3(1.2, 0.2, 2.6), Vector3(0, 0.8, 0), Color("6a4a2a"))
	var carriers: Array = []
	for i in 4:
		var n := Kit.person(ch, ["builder", "isaac", "abel", "cain"][i], start + Vector3(-1.0 + (i % 2) * 2.0, 0, -4.5 - (i / 2) * 3.0), 1.0, {"shirt": Color("eee6d2"), "shorts": Color("eee6d2")})
		carriers.append(n)
	for i in 10:
		var m := Kit.person(ch, ["nimrod", "builder", "eve", "cain", "abel"][i % 5], start + Vector3(-5.0 + (i % 5) * 2.4, 0, -12.0 - (i / 5) * 3.0), 1.0, {"shirt": [Color("eee6d2"), Color("2f6fa8"), Color("a8402e")][i % 3], "shorts": Color("3a3028")})
		carriers.append(m)
	procession = carriers
	var dest: Vector3 = Kit.ground(cave + Vector3(0, 0, 8.0))
	for n in carriers:
		(n as Node3D).walk_to(dest + Vector3(randf_range(-3, 3), 0, randf_range(-1, 5)), 1.5)
	var carry: Tween = ch.create_tween()
	carry.tween_property(bier, "position", dest + Vector3(0, 0, 0), (dest - start).length() / 1.5)
	ch.hud.fade_in(1.2)

func _cave_scene(ch) -> void:
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.release()
		br.global_position = Kit.ground(cave + Vector3(-9.0 + i * 2.0, 0, 11.0 + (i % 2) * 2.0))
		br.target = ch.player
	Props.bubble(brothers[0], "Joseph will hate us...", 4.0)

func _deathbed(ch) -> void:
	await ch.hud.fade_out(1.0).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 19.0
	var hall: Vector3 = city["palace"]["hall"]
	ch.player.global_position = Kit.ground(hall + Vector3(0, 0, 0.0)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = PI
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.global_position = Kit.ground(hall + Vector3(-6.0 + i * 1.5, 0, 3.0 + (i % 2) * 1.5))
		br.target = ch.player
		br.hold("pray")
	ch.hud.fade_in(1.4)

func _end(ch) -> void:
	ch.hud.set_veil(0.7, 6.0)
	ch.player.force_anim("sleep", 1.0)
	var coffin := Node3D.new()
	coffin.position = ch.player.global_position + Vector3(0, 0.0, 0.0)
	ch.add_child(coffin)
	Props.box(coffin, Vector3(0.9, 0.5, 2.2), Vector3(0, 0.3, 0), Color("6a4a2a"))
	Props.box(coffin, Vector3(0.7, 0.1, 1.9), Vector3(0, 0.6, 0), Egypt.GOLD)
	Sfx.play_chime(ch)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, city["centre"], 90, 46.0, 24.0, 30)
	Multitude.spawn(ch, camp, 70, 20.0, 5.0, 31)
	Multitude.spawn(ch, goshen, 50, 24.0, 4.0, 32)
