extends RefCounted
## Jacob and Laban, Leah and Rachel (Genesis 29-30). You play Jacob. At the well in Haran you roll away the great stone for Rachel's flock,
## serve seven years, are given Leah by night, serve seven more for Rachel, and your flocks and family grow.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const City := preload("res://scripts/city.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

var well_pos: Vector3
var stone: Node3D
var town: Vector3
var feast_pos: Vector3
var home: Vector3
var rachel: Node3D
var leah: Node3D
var laban: Node3D
var shepherds: Array = []
var kids: Array = []
var villages: Array = []
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	well_pos = Props.flat(_taken, 0.0, 44.0, 30.0, 24.0)
	var w: Dictionary = Kit.stone_well(ch, well_pos, true)
	stone = w["stone"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 29
	# three flocks lying by the well, with their shepherds
	for f in 3:
		var fc := Kit.ground(well_pos + Vector3(-12 + f * 12.0, 0, -9.0 - (f % 2) * 4.0))
		for i in 4:
			var a: Node3D = Fauna.create("sheep")
			var p := Kit.ground(fc + Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-3, 3)))
			a.position = p
			ch.fauna_root.add_child(a)
			a.home = p
			a.radius = 2.5
		var sh := Kit.person(ch, "cain", fc + Vector3(2.5, 0, 2.0))
		sh.target = ch.player
		shepherds.append(sh)
	town = Props.flat(_taken, 70.0, 110.0, 35.0, 40.0, false)
	World.village(ch, town, rng, 1, true)
	World.village(ch, Kit.ground(town + Vector3(-36, 0, -14)), rng, 3, true)
	feast_pos = Kit.ground(town + Vector3(6, 0, -20))
	City.feast(ch, feast_pos, 0.0)
	home = Props.flat(_taken, -80.0, 50.0, 35.0, 30.0)
	Kit.camp(ch, home, 3, 9.0, [Color("7d6a52"), Color("6f5c46")], 1.0)
	# Rachel is already tending her father's sheep close to the well when Jacob arrives
	rachel = Kit.person(ch, "eve", Kit.ground(well_pos + Vector3(9.0, 0, -7.0)), 1.0, {"tint": Color("ffc9c9")})
	for i in 5:
		var rs: Node3D = Fauna.create("sheep")
		var rp := Kit.ground(well_pos + Vector3(10 + i * 1.6, 0, -9 + (i % 2) * 2.0))
		rs.position = rp
		ch.fauna_root.add_child(rs)
		rs.home = rp
		rs.radius = 2.0
		rs.discovered = true
	laban = Kit.person(ch, "nimrod", town + Vector3(-4, 0, -6))
	laban.visible = false
	leah = Kit.person(ch, "eve", feast_pos + Vector3(2, 0, 3), 1.0, {"tint": Color("d9c6ff")})
	leah.visible = false
	ch.goal_override = {"pos": well_pos + Vector3(0, 0, -3.5), "kind": "none"}
	villages = [{"pos": town, "col": Color("c9985a"), "kind": "place", "label": "Haran"}]
	villages.append_array(World.villages(ch, 5, 61, [Vector3.ZERO, well_pos, town, home], ["Nahor", "Padan-aram", "Harran", "Gilead", "Mizpah"], 3, 60.0, 60.0))
	_crowds(ch)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": well_pos, "col": Color("7fd0ff"), "kind": "place", "label": "The well"},
		{"pos": home, "col": Color("e6c27a"), "kind": "place", "label": "Jacob's tents"}]
	out.append_array(villages)
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("whence be ye") and not _done.has("whence"):
		_done["whence"] = true
		shepherds[0].gesture("talk")
		Props.bubble(shepherds[0], "Of Haran are we", 3.5)
	elif t.contains("Rachel came with her father") and not _done.has("rachel"):
		_done["rachel"] = true
		rachel.walk_to(Kit.ground(well_pos + Vector3(4.5, 0, -2.5)), 1.5)
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, rachel.global_position)
	elif t.contains("rolled the stone") and not _done.has("rolled"):
		_done["rolled"] = true
		_roll_stone(ch)
	elif t.contains("kissed Rachel") and not _done.has("kiss"):
		_done["kiss"] = true
		rachel.walk_to(Kit.ground(ch.player.global_position + Vector3(1.8, 0, 0.5)), 1.5)
		Kit.act(ch, "pray", 3.0)
		Props.bubble(ch.player, "...", 3.0)
	elif t.contains("shouldest thou therefore serve me for nought") and not _done.has("laban"):
		_done["laban"] = true
		laban.visible = true
		laban.walk_to(Kit.ground(well_pos + Vector3(-4, 0, 2.0)), 3.2)
		Props.bubble(laban, "What shall thy wages be?", 4.5)
	elif t.contains("seven years for Rachel thy younger") and not _done.has("seven"):
		_done["seven"] = true
		Kit.act(ch, "talk", 3.0)
	elif t.contains("served seven years") and not _done.has("served"):
		_done["served"] = true
		_pass_time(ch, "Seven years pass", 12.0)
	elif t.contains("in the evening, that he took Leah") and not _done.has("eve"):
		_done["eve"] = true
		_wedding(ch)
	elif t.contains("in the morning, behold, it was Leah") and not _done.has("morn"):
		_done["morn"] = true
		leah.visible = true
		ch.sky.hour = 6.5
		Kit.act(ch, "angry", 3.5)
		laban.global_position = Kit.ground(feast_pos + Vector3(-6, 0, 4))
		laban.visible = true
		Props.bubble(ch.player, "Wherefore hast thou beguiled me?", 4.5, 2.6)
	elif t.contains("It must not be so done in our country") and not _done.has("must"):
		_done["must"] = true
		laban.gesture("talk")
		Props.bubble(laban, "The younger before the firstborn?", 4.5)
	elif t.contains("gave him Rachel his daughter") and not _done.has("rach2"):
		_done["rach2"] = true
		rachel.global_position = Kit.ground(feast_pos + Vector3(3, 0, 6))
		rachel.visible = true
		rachel.gesture("wave")
		_pass_time(ch, "Seven more years", 9.0)
	elif t.contains("called his name Reuben") and not _done.has("reu"):
		_done["reu"] = true
		_family(ch, 4)
		leah.gesture("wave")
	elif t.contains("called his name Joseph") and not _done.has("jo"):
		_done["jo"] = true
		_family(ch, 6)
		rachel.gesture("wave")
		Props.bubble(rachel, "Joseph", 4.0)
	elif t.contains("increased exceedingly") and not _done.has("rich"):
		_done["rich"] = true
		_multiply(ch)

func _roll_stone(ch) -> void:
	if stone == null:
		return
	var tw: Tween = ch.create_tween().set_parallel(true)
	tw.tween_property(stone, "position:x", 3.6, 2.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(stone, "position:y", 0.3, 2.4)
	tw.tween_property(stone, "rotation:z", -2.2, 2.4)
	Kit.act(ch, "punch", 2.0)
	Sfx.play_chime(ch)

func _pass_time(ch, label: String, hour: float) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.hud.show_day(label, "")
	ch.sky.hour = hour
	ch.player.global_position = Kit.ground(home + Vector3(0, 0, 9)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, home)
	ch.hud.fade_in(1.4)

func _wedding(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 21.0
	ch.player.global_position = Kit.ground(feast_pos + Vector3(0, 0, -6)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(feast_pos + Vector3(0, 0, -6), feast_pos)
	ch.player.pitch = 0.3
	leah.visible = true
	leah.global_position = Kit.ground(feast_pos + Vector3(2, 0, -3))
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	Kit.crowd(ch, feast_pos, ["cain", "builder", "abel", "eve", "eve"], 9, 9.0, rng, true)
	ch.hud.fade_in(1.2)

func _family(ch, n: int) -> void:
	while kids.size() < n:
		var i := kids.size()
		var k := Kit.person(ch, "isaac" if i % 2 == 0 else "abel", home + Vector3(2.0 + i * 1.3, 0, 3.0 + (i % 2) * 1.5), 0.45)
		World.wander(k, home)
		kids.append(k)
	Sfx.play_chime(ch)

func _multiply(ch) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 18:       # his flocks increase
		var a: Node3D = Fauna.create(["sheep", "sheep", "goat", "camel", "cow"][i % 5])
		var p := Kit.ground(home + Vector3(rng.randf_range(-30, 30), 0, rng.randf_range(10, 40)))
		a.position = p
		ch.fauna_root.add_child(a)
		a.home = p
		a.radius = 5.0
		a.discovered = true
	for i in 4:
		var s := Kit.person(ch, ["cain", "builder"][i % 2], home + Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(12, 22)))
		World.wander(s, home)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, home + Vector3(0, 0, 25))

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, town, 80, 32.0, 8.0, 17)
	Multitude.spawn(ch, home, 22, 16.0, 4.0, 18)
