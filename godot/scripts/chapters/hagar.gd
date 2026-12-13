extends RefCounted
## Hagar and Ishmael (Genesis 16 and 21). You play Hagar, Sarai's Egyptian handmaid. You flee Abram's camp into the wilderness and an angel
## meets you at the fountain on the way to Shur; years later you are sent away with bread and a bottle of water, the water runs out
## in the wilderness of Beersheba, and God opens your eyes to a well.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

var camp: Vector3
var fountain: Vector3
var wild: Vector3
var well_pos: Vector3
var sarah: Node3D
var abraham: Node3D
var ishmael: Node3D
var boy_isaac: Node3D
var villages: Array = []
var _angel: Node3D
var _well: Node3D
var _bottle: Node3D
var _stage := 1
var _taken: Array = []
var _done := {}

func build(ch) -> void:
	camp = Props.flat(_taken, 0.0, 34.0, 30.0, 22.0)
	Kit.camp(ch, camp, 5, 13.0, [Color("7d6a52"), Color("8a7358"), Color("6f5c46")], 1.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 10:       # Abram's flock
		var a: Node3D = Fauna.create("sheep" if i % 3 else "goat")
		var p := Kit.ground(camp + Vector3(rng.randf_range(-20, 20), 0, rng.randf_range(10, 24)))
		a.position = p
		ch.fauna_root.add_child(a)
		a.home = p
		a.radius = 6.0
	sarah = Kit.person(ch, "eve", camp + Vector3(3, 0, 4), 1.0, {"tint": Color("bcd0ff")})
	sarah.target = ch.player
	abraham = Kit.person(ch, "elder", camp + Vector3(-4, 0, 3))
	fountain = Props.flat(_taken, -95.0, 75.0, 40.0, 20.0)
	Kit.stone_well(ch, fountain, false)
	wild = Props.flat(_taken, 95.0, -85.0, 40.0, 20.0)
	well_pos = Kit.ground(wild + Vector3(24, 0, 10))
	_well = Kit.stone_well(ch, well_pos, false)["well"]
	_well.visible = false
	_well.scale = Vector3.ONE * 0.01
	ishmael = Kit.person(ch, "abel", camp + Vector3(6, 0, 7), 0.75)
	ishmael.visible = false
	boy_isaac = Kit.person(ch, "isaac", camp + Vector3(8, 0, 6), 0.5)
	boy_isaac.visible = false
	ch.goal_override = {"pos": fountain, "kind": "none"}
	villages = World.villages(ch, 5, 41, [Vector3.ZERO, camp, fountain, wild], ["Shur", "Kadesh", "Bered", "Beersheba", "Paran"], 2, 60.0, 60.0)
	_crowds(ch)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Abram's camp"},
		{"pos": fountain, "col": Color("7fd0ff"), "kind": "place", "label": "Fountain (way to Shur)"}]
	if _well.visible:
		out.append({"pos": well_pos, "col": Color("7fd0ff"), "kind": "place", "label": "The well"})
	out.append_array(villages)
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("restrained me from bearing") and not _done.has("a"):
		_done["a"] = true
		sarah.gesture("talk")
		Props.bubble(sarah, "Go in unto my maid...", 4.0)
	elif t.contains("dealt hardly") and not _done.has("b"):
		_done["b"] = true
		sarah.gesture("angry")
		Props.bubble(sarah, "!", 3.0)
		abraham.gesture("talk")
	elif t.contains("found her by a fountain") and not _done.has("angel"):
		_done["angel"] = true
		_angel = Props.angel(ch, Kit.ground(fountain + Vector3(2.5, 0, -2.0)))
		_angel.scale = Vector3.ONE * 1.3
		Props.flap(_angel)
		_angel.rotation.y = atan2(-2.5, 2.0)
		Sfx.play_chime(ch)
		Props.bubble(_angel, "Hagar, whence camest thou?", 5.0, 3.4)
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, _angel.global_position)
	elif t.contains("Return to thy mistress"):
		Props.bubble(_angel, "Thou shalt bear a son...", 5.0, 3.4)
	elif t.contains("Thou God seest me") and not _done.has("see"):
		_done["see"] = true
		Kit.act(ch, "pray", 4.0)
		var tw: Tween = ch.create_tween()
		tw.tween_interval(4.5)
		tw.tween_property(_angel, "scale", Vector3.ONE * 0.01, 1.5)
		tw.tween_callback(_angel.queue_free)
	elif t.contains("bare Abraham a son in his old age") and not _done.has("son"):
		_done["son"] = true
		_stage = 2
		_back_to_camp(ch)
	elif t.contains("mocking") and not _done.has("mock"):
		_done["mock"] = true
		ishmael.gesture("talk")
		boy_isaac.gesture("wave")
		Props.bubble(ishmael, "Ha ha!", 3.5)
	elif t.contains("Cast out this bondwoman") and not _done.has("cast"):
		_done["cast"] = true
		sarah.gesture("angry")
		Props.bubble(sarah, "Cast out this bondwoman!", 4.0)
	elif t.contains("took bread, and a bottle of water") and not _done.has("bread"):
		_done["bread"] = true
		abraham.gesture("talk")
		_to_wilderness(ch)
	elif t.contains("cast the child under one of the shrubs") and not _done.has("shrub"):
		_done["shrub"] = true
		_shrub(ch)
	elif t.contains("a good way off") and not _done.has("far"):
		_done["far"] = true
		_apart(ch)
	elif t.contains("angel of God called to Hagar") and not _done.has("call"):
		_done["call"] = true
		_angel_calls(ch)
	elif t.contains("God opened her eyes") and not _done.has("eyes"):
		_done["eyes"] = true
		_open_eyes(ch)
	elif t.contains("became an archer") and not _done.has("bow"):
		_done["bow"] = true
		_give_bow(ch)

func _back_to_camp(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 9.5
	ishmael.visible = true
	boy_isaac.visible = true
	ishmael.global_position = Kit.ground(camp + Vector3(6, 0, 7))
	ch.player.global_position = Kit.ground(camp + Vector3(-1, 0, -9)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	ch.player.pitch = 0.28
	ch.hud.fade_in(1.0)
	Props.bubble(boy_isaac, "Isaac", 4.0, 1.6)

func _to_wilderness(ch) -> void:
	await ch.hud.fade_out(1.0).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 12.5
	ch.player.global_position = Kit.ground(wild) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(wild, well_pos) + 0.8
	ch.player.pitch = 0.3
	ishmael.global_position = Kit.ground(wild + Vector3(2.5, 0, 1.5))
	ishmael.target = ch.player
	ishmael.follow = true
	# the bottle of water on Hagar's shoulder
	_bottle = Node3D.new()
	_bottle.position = Vector3(0.34, 0.55, -0.05)
	ch.player.pivot.add_child(_bottle)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.08
	cm.bottom_radius = 0.14
	cm.height = 0.4
	mi.mesh = cm
	mi.material_override = Props.mat(Color("7a5a38"), 0.9)
	_bottle.add_child(mi)
	ch.hud.fade_in(1.2)

func _shrub(ch) -> void:
	var sp := Kit.ground(wild + Vector3(7, 0, 3))
	for i in 6:
		var bush := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.9
		sm.height = 1.3
		bush.mesh = sm
		bush.position = sp + Vector3(cos(i * 1.1) * 1.3, 0.6 + (i % 2) * 0.3, sin(i * 1.1) * 1.3)
		bush.material_override = Props.mat(Color("6a7a3a").darkened(0.12 * (i % 3)))
		ch.add_child(bush)
	ishmael.follow = false
	ishmael.global_position = sp + Vector3(0, 0, 2.0)
	ishmael.hold("sleep")
	if _bottle:
		_bottle.queue_free()

func _apart(ch) -> void:
	await ch.hud.fade_out(0.6).finished
	if not is_instance_valid(ch):
		return
	var p := Kit.ground(wild + Vector3(-12, 0, -9))
	ch.player.global_position = p + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(p, ishmael.global_position)
	ch.player.pitch = 0.2
	ch.hud.fade_in(0.8)
	Kit.act(ch, "pray", 7.0)
	Props.bubble(ch.player, "Let me not see the death of the child", 5.0, 2.6)

func _angel_calls(ch) -> void:
	_angel = Props.angel(ch, ch.player.global_position + Vector3(0, 40, -4))
	_angel.scale = Vector3.ONE * 1.5
	Props.flap(_angel)
	var tw: Tween = ch.create_tween()
	tw.tween_property(_angel, "position", ch.player.global_position + Vector3(0, 7, -4), 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(6.0)
	tw.tween_property(_angel, "position", ch.player.global_position + Vector3(0, 60, -4), 3.0)
	tw.tween_callback(_angel.queue_free)
	Props.bubble(_angel, "What aileth thee, Hagar?", 5.0, 3.6)

func _open_eyes(ch) -> void:
	_well.visible = true
	ch.create_tween().tween_property(_well, "scale", Vector3.ONE, 1.8).set_trans(Tween.TRANS_BACK)
	Sfx.play_chime(ch)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, well_pos)
	ch.goal_override = {"pos": well_pos, "kind": "none"}
	var wl := OmniLight3D.new()
	wl.light_color = Color(0.7, 0.9, 1.0)
	wl.light_energy = 2.5
	wl.omni_range = 18.0
	wl.position = well_pos + Vector3(0, 3, 0)
	ch.add_child(wl)

func on_marker(ch, _idx: int) -> void:
	if _stage == 2:      # you reach the well: fill the bottle and give the lad drink
		ishmael.release()
		ishmael.walk_to(well_pos + Vector3(2.5, 0, 1.5), 2.0)
		Kit.act(ch, "talk", 3.0)
		Props.bubble(ishmael, "Water!", 3.0)

func _give_bow(ch) -> void:
	var bow := Node3D.new()
	bow.position = Vector3(0.32, 1.0, 0.15)
	ishmael.add_child(bow)
	var arc := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.34
	tm.outer_radius = 0.38
	arc.mesh = tm
	arc.rotation = Vector3(0, PI / 2.0, 0)
	arc.scale = Vector3(1.0, 1.0, 0.2)
	arc.material_override = Props.mat(Color("5a3f26"))
	bow.add_child(arc)
	Props.box(bow, Vector3(0.01, 0.7, 0.01), Vector3(0, 0, 0.0), Color("d8d0c0"))
	ishmael.gesture("wave")

## The people of the land: more than the few who speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 36, 16.0, 4.0, 74)
