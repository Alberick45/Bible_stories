extends RefCounted
## The return and Peniel (Genesis 31-33). You play Jacob, now old, coming home with wives, children and great flocks. Angels meet you at Mahanaim,
## you cross the Jabbok by night, wrestle with a man until dawn and are renamed Israel, then limp on to meet Esau and his four hundred.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")
const ActionPlay := preload("res://scripts/action.gd")
const HOLD := "Hold on to him! Do not let him go."

const MEN := ["nimrod", "builder", "cain", "abel", "nimrod", "builder"]

var ford: Vector3
var far_bank: Vector3
var esau_pos: Vector3
var family: Array = []
var flock: Array = []
var host: Array = []
var wrestler: Node3D
var _wrestling := false
var esau: Node3D
var army: Array = []
var villages: Array = []
var _aura: OmniLight3D
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	ford = Props.flat(_taken, 0.0, 70.0, 30.0, 30.0)
	far_bank = Kit.ground(ford + Vector3(0, 0, 16.0))
	esau_pos = Kit.ground(ford + Vector3(0, 0, 120.0))
	_river(ch)
	ch.beats = ch.beats.duplicate()          # the wrestle is the player's own: a task of its own in the middle of the story
	for i in ch.beats.size():
		if String(ch.beats[i].get("text", "")).contains("wrestled a man"):
			ch.beats.insert(i + 1, {"type": "interactive", "action": "", "target": "marker", "count": 1, "instruction": HOLD})
			break
	# the household: two wives, children, servants, flocks, camels
	var cast := ["eve", "eve", "isaac", "abel", "isaac", "abel", "cain", "builder"]
	for i in cast.size():
		var f := Kit.person(ch, cast[i], Vector3(-4.0 + (i % 4) * 2.0, 0, -5.0 - (i / 4) * 2.5), 0.5 if 2 <= i and i < 6 else 1.0)
		f.target = ch.player
		f.follow = true
		f.follow_dist = 3.0 + i * 0.5
		family.append(f)
	for i in 14:
		var a: Node3D = Fauna.create(["sheep", "sheep", "goat", "camel", "cow"][i % 5])
		var p := Kit.ground(Vector3(rng_f(-14, 14, i), 0, -12.0 - rng_f(0, 10, i + 5)))
		a.position = p
		ch.fauna_root.add_child(a)
		a.home = p
		a.radius = 4.0
		a.discovered = true
		flock.append(a)
	wrestler = Kit.person(ch, "nimrod", far_bank + Vector3(4, 0, 6), 1.1)
	wrestler.visible = false
	esau = Kit.person(ch, "nimrod", esau_pos, 1.05)
	esau.visible = false
	ch.goal_override = {"pos": far_bank + Vector3(0, 0, 4.0), "kind": "none"}
	villages = World.villages(ch, 5, 71, [Vector3.ZERO, ford, esau_pos], ["Mahanaim", "Succoth", "Shechem", "Penuel", "Seir"], 3, 60.0, 62.0)
	_crowds(ch)

static func rng_f(a: float, b: float, seed_i: int) -> float:
	return lerpf(a, b, fposmod(sin(seed_i * 12.9898) * 43758.5453, 1.0))

func _river(ch) -> void:
	var r := Node3D.new()
	r.position = ford
	ch.add_child(r)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(160.0, 0.12, 9.0)
	mi.mesh = bm
	mi.position.y = 0.0
	var m := Props.mat(Color(0.18, 0.36, 0.5), 0.1, 0.25, 0.8)
	m.metallic = 0.4
	mi.material_override = m
	r.add_child(mi)
	var lbl := Label3D.new()
	lbl.text = "Jabbok"
	lbl.font_size = 60
	lbl.pixel_size = 0.014
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0, 4.0, 0)
	lbl.modulate = Color(0.8, 0.92, 1.0)
	lbl.outline_size = 10
	r.add_child(lbl)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": ford, "col": Color("7fd0ff"), "kind": "place", "label": "Ford of Jabbok"}]
	if esau and esau.visible:
		out.append({"pos": esau.global_position, "col": Color("c9654a"), "kind": "place", "label": "Esau"})
	out.append_array(villages)
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		if String(b.get("instruction", "")) == HOLD:
			_wrestling = false          # the player takes over
			ch.goal_override = {"points": [Vector3(far_bank.x, -80.0, far_bank.z)], "kind": "none"}
			_take_hold(ch)
		return
	var t: String = b["text"]
	if t.contains("angels of God met him") and not _done.has("angels"):
		_done["angels"] = true
		_host(ch)
	elif t.contains("Esau cometh to meet thee") and not _done.has("msg"):
		_done["msg"] = true
		_messengers(ch)
	elif t.contains("greatly afraid and distressed") and not _done.has("afraid"):
		_done["afraid"] = true
		ch.set_weather("cloudy")
		Kit.act(ch, "pray", 3.0)
	elif t.contains("O God of my father Abraham") and not _done.has("pray"):
		_done["pray"] = true
		Kit.act(ch, "pray", 5.0)
	elif t.contains("left alone") and not _done.has("alone"):
		_done["alone"] = true
		_alone(ch)
	elif t.contains("hollow of his thigh") and not _done.has("thigh"):
		_done["thigh"] = true
		wrestler.gesture("punch")
		Kit.act(ch, "punch", 2.0)
	elif t.contains("Let me go, for the day breaketh") and not _done.has("day"):
		_done["day"] = true
		var tw: Tween = ch.create_tween()
		tw.tween_property(ch.sky, "hour", 5.7, 14.0)
	elif t.contains("no more Jacob, but Israel") and not _done.has("israel"):
		_done["israel"] = true
		_bless(ch)
	elif t.contains("sun rose upon him") and not _done.has("sun"):
		_done["sun"] = true
		_dawn(ch)
	elif t.contains("Esau came, and with him four hundred men") and not _done.has("esau"):
		_done["esau"] = true
		Kit.act(ch, "pray", 4.0)
		esau.walk_to(Kit.ground(ch.player.global_position + Vector3(0, 0, 22.0)), 1.4)
		for a in army:
			a.walk_to(Kit.ground(a.global_position + Vector3(0, 0, -30.0)), 1.2)
	elif t.contains("Esau ran to meet him") and not _done.has("embrace"):
		_done["embrace"] = true
		esau.walk_to(Kit.ground(ch.player.global_position + Vector3(0, 0, 1.8)), 5.0)
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, esau.global_position)
		var tw2: Tween = ch.create_tween()
		tw2.tween_interval(2.2)
		tw2.tween_callback(func():
			if is_instance_valid(esau):
				esau.gesture("wave")
				Kit.act(ch, "wave", 3.0)
				Props.bubble(esau, "My brother!", 4.0, 2.4)
				Sfx.play_chime(ch))

func _host(ch) -> void:
	for i in 6:
		var a: Node3D = Props.angel(ch, Kit.ground(ch.player.global_position + Vector3(-14.0 + i * 5.6, 0, 18.0 + (i % 2) * 5.0)))
		a.scale = Vector3.ONE * 1.3
		Props.flap(a)
		host.append(a)
	Props.bubble(ch.player, "This is God's host!", 4.5, 2.6)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(11.0)
	for a in host:
		tw.tween_property(a, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(func():
		for a in host:
			if is_instance_valid(a):
				a.queue_free())
	Sfx.play_chime(ch)

func _messengers(ch) -> void:
	var m := Kit.person(ch, "cain", ch.player.global_position + Vector3(0, 0, 45.0))
	m.walk_to(Kit.ground(ch.player.global_position + Vector3(3.0, 0, 5.0)), 4.5)
	Props.bubble(m, "Esau cometh, with four hundred men!", 5.0, 2.4)
	ch.player.yaw = PI

func _alone(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	for f in family:
		f.visible = false
		f.follow = false
	for a in flock:
		a.visible = false
	ch.sky.hour = 1.5
	ch.set_weather("clear")
	var p := Kit.ground(far_bank + Vector3(0, 0, 5.0))
	ch.player.global_position = p + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.pitch = 0.3
	wrestler.visible = true
	wrestler.global_position = Kit.ground(p + Vector3(0.0, 0, 1.3))
	wrestler.target = ch.player
	wrestler.follow = false
	wrestler.rotation.y = atan2(p.x - wrestler.global_position.x, p.z - wrestler.global_position.z)
	ch.player.yaw = Kit.yaw_to(p, wrestler.global_position)
	_wrestling = true
	_grapple(ch)
	_aura = OmniLight3D.new()
	_aura.light_color = Color(0.9, 0.95, 1.0)
	_aura.light_energy = 1.0
	_aura.omni_range = 12.0
	_aura.position = Vector3(0, 2.2, 0)
	wrestler.add_child(_aura)
	ch.hud.fade_in(1.0)

func _take_hold(ch: Node) -> void:
	for i in 6:
		await ch.get_tree().process_frame
		if not is_instance_valid(ch):
			return
		if not ch.goal_markers.is_empty():
			wrestler.visible = true
			ActionPlay.open(ch, "wrestle", wrestler, ch.goal_markers[0])
			return

## The two grapple face to face until the day breaks: a blow, a pause, another.
func _grapple(ch) -> void:
	if not _wrestling or not is_instance_valid(ch):
		return
	wrestler.gesture("punch")
	Kit.act(ch, "punch", 2.0)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(2.6)
	tw.tween_callback(func(): _grapple(ch))

func _bless(ch) -> void:
	_wrestling = false
	if _aura:
		var tw: Tween = ch.create_tween()
		tw.tween_property(_aura, "light_energy", 6.0, 1.4)
		tw.tween_property(_aura, "light_energy", 1.0, 3.0)
	Props.bubble(ch.player, "Israel", 5.0, 2.8)
	Sfx.play_chime(ch)

func _dawn(ch) -> void:
	var tw: Tween = ch.create_tween()
	tw.tween_property(ch.sky, "hour", 6.5, 6.0)
	if wrestler:
		wrestler.visible = false
	for f in family:
		f.visible = true
		f.global_position = Kit.ground(ch.player.global_position + Vector3(randf_range(-5, 5), 0, randf_range(-8, -4)))
		f.follow = true
	for a in flock:
		a.visible = true
		a.home = Kit.ground(ch.player.global_position + Vector3(randf_range(-10, 10), 0, randf_range(-14, -6)))
	# Esau and his four hundred, far off on the road ahead
	esau.visible = true
	esau.global_position = esau_pos
	for i in 14:
		var m := Kit.person(ch, MEN[i % MEN.size()], esau_pos + Vector3(-12 + (i % 7) * 4.0, 0, 7.0 + (i / 7) * 5.0))
		army.append(m)
	esau.walk_to(Kit.ground(ford + Vector3(0, 0, 70.0)), 1.3)
	for a in army:
		a.walk_to(Kit.ground(a.global_position + Vector3(0, 0, -50.0)), 1.2)
	ch.goal_override = {"pos": Kit.ground(far_bank + Vector3(0, 0, 40.0)), "kind": "none"}
	Props.bubble(ch.player, "Peniel", 4.5, 2.8)

## The people of the land: more than the few who speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, esau_pos, 160, 20.0, 3.0, 71)
	Multitude.spawn(ch, ford + Vector3(-34.0, 0, 6.0), 60, 14.0, 3.0, 72)
