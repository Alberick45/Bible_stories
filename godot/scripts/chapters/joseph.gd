extends RefCounted
## Joseph's dreams (Genesis 37). You play Joseph in the coat of many colours. In the dream the brothers' sheaves bow to yours; in the second dream the sun,
## moon and eleven stars bow. You are sent to your brothers at Dothan, stripped of your coat, cast into a pit and sold to passing merchants.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Rig := preload("res://scripts/rig.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

const MEN := ["cain", "builder", "nimrod", "abel", "cain", "builder", "nimrod", "abel", "cain", "builder"]

var camp: Vector3
var field: Vector3
var dothan: Vector3
var pit_pos: Vector3
var jacob: Node3D
var brothers: Array = []
var sheaves: Array = []
var sky_lights: Array = []
var merchants: Array = []
var camels: Array = []
var villages: Array = []
var _coat: Node3D
var _taken: Array = []
var _done := {}
var _centre_sheaf: Node3D

func build(ch) -> void:
	camp = Props.flat(_taken, 0.0, 40.0, 30.0, 24.0)
	Kit.camp(ch, camp, 4, 12.0, [Color("7d6a52"), Color("8a7358"), Color("6f5c46")], 1.1)
	jacob = Kit.person(ch, "elder", camp + Vector3(3, 0, -3))
	field = Props.flat(_taken, -70.0, 10.0, 35.0, 30.0)
	_wheat_field(ch)
	var rng := RandomNumberGenerator.new()
	rng.seed = 37
	for i in 10:
		var a := i * TAU / 10.0
		var b := Kit.person(ch, MEN[i], field + Vector3(cos(a) * 9.5, 0, sin(a) * 9.5))
		World.wander(b, field)
		brothers.append(b)
	dothan = Props.flat(_taken, 105.0, -90.0, 40.0, 26.0)
	pit_pos = Kit.ground(dothan + Vector3(14, 0, 7))
	preload("res://scripts/walls.gd").line_pit(ch, Kit.Terrain.pits[0])          # a real pit (data/pits.json)
	for i in 10:
		var s: Node3D = Fauna.create("sheep" if i % 4 else "goat")
		var p := Kit.ground(dothan + Vector3(rng.randf_range(-14, 14), 0, rng.randf_range(-14, 8)))
		s.position = p
		ch.fauna_root.add_child(s)
		s.home = p
		s.radius = 5.0
		s.discovered = true
	sky_lights = Kit.dream_sky(ch, field, 11)
	ch.goal_override = {"points": _inner_points(), "kind": "none"}
	villages = World.villages(ch, 6, 83, [Vector3.ZERO, camp, field, dothan], ["Hebron", "Shechem", "Dothan", "Bethel", "Salem", "Mamre"], 3, 60.0, 60.0)
	_crowds(ch)

func _inner_points() -> Array:
	var pts: Array = []
	for i in 3:
		var a := i * TAU / 3.0 + 0.5
		pts.append(Kit.ground(field + Vector3(cos(a) * 4.2, 0, sin(a) * 4.2)))
	return pts

## A field of standing grain with a ring of eleven sheaves round one taller sheaf.
func _wheat_field(ch) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = 0.03
	cm.height = 0.9
	cm.radial_segments = 4
	cm.material = Props.mat(Color("d4ae48"), 0.9)
	mm.mesh = cm
	mm.instance_count = 900
	for i in 900:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 22.0
		var p := Kit.ground(field + Vector3(cos(a) * r, 0, sin(a) * r))
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, rng.randf_range(-0.15, 0.15)), p + Vector3(0, 0.45, 0)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	ch.add_child(mi)
	_centre_sheaf = Kit.sheaf(ch, field, 1.5)
	for i in 11:
		var a2 := i * TAU / 11.0
		var s := Kit.sheaf(ch, field + Vector3(cos(a2) * 8.0, 0, sin(a2) * 8.0), 1.0)
		sheaves.append(s)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Jacob's camp"},
		{"pos": field, "col": Color("d4ae48"), "kind": "place", "label": "The field"},
		{"pos": dothan, "col": Color("c9985a"), "kind": "place", "label": "Dothan"}]
	out.append_array(villages)
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("coat of many colours") and not _done.has("coat"):
		_done["coat"] = true
		jacob.gesture("wave")
		Props.bubble(jacob, "My son Joseph", 4.0, 2.4)
	elif t.contains("hated him, and could not speak peaceably") and not _done.has("hate"):
		_done["hate"] = true
		for br in brothers:
			br.gesture("angry")
	elif t.contains("binding sheaves in the field") and not _done.has("sheaf"):
		_done["sheaf"] = true
		_dream_sheaves(ch)
	elif t.contains("Shalt thou indeed reign over us") and not _done.has("reign"):
		_done["reign"] = true
		for br in brothers:
			br.gesture("angry")
		Props.bubble(brothers[0], "Shalt thou reign over us?", 4.0)
	elif t.contains("yet another dream") and not _done.has("sky"):
		_done["sky"] = true
		_dream_sky(ch)
	elif t.contains("his father rebuked him") and not _done.has("rebuke"):
		_done["rebuke"] = true
		_rebuke(ch)
	elif t.contains("went to feed their father's flock in Shechem") and not _done.has("send"):
		_done["send"] = true
		_send(ch)
	elif t.contains("they conspired against him") and not _done.has("plot"):
		_done["plot"] = true
		for br in brothers:
			br.gesture("angry")
		Props.bubble(brothers[2], "Behold, this dreamer cometh!", 4.5)
		ch.set_weather("cloudy")
	elif t.contains("stript Joseph out of his coat") and not _done.has("strip"):
		_done["strip"] = true
		_strip(ch)
	elif t.contains("Midianites merchantmen") and not _done.has("sold"):
		_done["sold"] = true
		_caravan(ch)
	elif t.contains("dipped the coat in the blood") and not _done.has("blood"):
		_done["blood"] = true
		_bloody_coat(ch)
	elif t.contains("evil beast hath devoured him") and not _done.has("jacob"):
		_done["jacob"] = true
		_to_jacob(ch)
	elif t.contains("rent his clothes") and not _done.has("mourn"):
		_done["mourn"] = true
		jacob.hold("pray")
		jacob.gesture("pray")

## The dream: the eleven sheaves bow to Joseph's sheaf.
func _dream_sheaves(ch) -> void:
	ch.player.global_position = Kit.ground(field + Vector3(0, 0, 3.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = PI
	var tw: Tween = ch.create_tween().set_parallel(true)
	for i in sheaves.size():
		var a := i * TAU / 11.0
		var s: Node3D = sheaves[i]
		tw.tween_property(s, "rotation", Vector3(-cos(a) * 1.0, 0, -sin(a) * 1.0).rotated(Vector3.UP, 0.0), 4.0).set_delay(1.5 + i * 0.25)
	tw.tween_property(_centre_sheaf, "scale", Vector3.ONE * 1.35, 3.0)
	Sfx.play_chime(ch)

func _dream_sky(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 22.0
	ch.player.global_position = Kit.ground(field + Vector3(0, 0, 8.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = PI
	ch.player.pitch = -0.4
	ch.hud.fade_in(1.2)
	for i in sky_lights.size():
		var l: MeshInstance3D = sky_lights[i]
		l.visible = true
		l.scale = Vector3.ONE * 0.01
		var tw: Tween = ch.create_tween()
		tw.tween_interval(i * 0.25)
		tw.tween_property(l, "scale", Vector3.ONE, 1.2).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(3.0)
		tw.tween_property(l, "position:y", l.position.y - 16.0, 4.0).set_trans(Tween.TRANS_SINE)   # they bow
	ch.goal_override = {"points": _inner_points(), "kind": "stars"}
	Sfx.play_chime(ch)

func _rebuke(ch) -> void:
	await ch.hud.fade_out(0.7).finished
	if not is_instance_valid(ch):
		return
	for l in sky_lights:
		l.visible = false
	ch.sky.hour = 9.0
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, -9)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	ch.player.pitch = 0.28
	jacob.global_position = Kit.ground(camp + Vector3(0, 0, -3))
	jacob.gesture("angry")
	Props.bubble(jacob, "What is this dream that thou hast dreamed?", 5.0, 2.4)
	ch.hud.fade_in(1.0)

## "Here am I": Joseph is sent after his brothers, who have gone to Dothan with the flocks.
func _send(ch) -> void:
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.set_meta("home", dothan)
		br.global_position = Kit.ground(dothan + Vector3(-8 + (i % 5) * 4.0, 0, -6 + (i / 5) * 4.0))
		br.walk_to(Kit.ground(br.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))), 1.0)
	jacob.gesture("wave")
	ch.goal_override = {"pos": Kit.ground(dothan + Vector3(-8, 0, 12)), "kind": "none"}

func _strip(ch) -> void:
	await ch.hud.fade_out(0.5).finished
	if not is_instance_valid(ch):
		return
	var hole: Dictionary = Kit.Terrain.pits[0]
	var p := Vector3(float(hole["x"]) - float(hole["r"]) - 4.6, float(hole["rim"]) + 0.2, float(hole["z"]))
	ch.player.global_position = p
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(p, pit_pos)
	ch.player.pitch = 0.5
	if ch.player.model:
		Rig.dress(ch.player.model, {"shirt": Color("e6dfc9"), "shorts": Color("8a7a60")})      # the coat is taken from him
	for i in brothers.size():
		(brothers[i] as Node3D).global_position = Kit.ground(pit_pos + Vector3(cos(i * 0.9) * 5.0, 0, sin(i * 0.9) * 5.0 - 3.0))
		(brothers[i] as Node3D).gesture("angry")
	_coat = _make_coat(ch, brothers[0])
	ch.hud.fade_in(0.7)
	for i in brothers.size():          # the brothers stand round the brink
		var a := i * TAU / brothers.size()
		(brothers[i] as Node3D).global_position = Vector3(float(hole["x"]) + cos(a) * (float(hole["r"]) + 2.2), float(hole["rim"]), float(hole["z"]) + sin(a) * (float(hole["r"]) + 2.2))
	await ch.get_tree().create_timer(1.6).timeout          # "and cast him into a pit"
	if not is_instance_valid(ch):
		return
	Props.bubble(brothers[1], "Cast him in!", 2.5, 2.4)
	ch.player.pitch = 1.05
	ch.player.cam_distance = 9.0
	var bottom := Vector3(float(hole["x"]), float(hole["floor"]) + 0.1, float(hole["z"]))
	var fall: Tween = ch.create_tween()
	fall.tween_property(ch.player, "global_position", bottom + Vector3(-1.0, float(hole["depth"]) + 1.5, 0), 0.5)
	fall.tween_property(ch.player, "global_position", bottom, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	Kit.act(ch, "sleep", 12.0)

func _make_coat(ch, holder: Node3D) -> Node3D:
	var c := Node3D.new()
	c.position = Vector3(0.0, 1.5, 0.45)
	holder.add_child(c)
	var cols := [Color("e0822a"), Color("a02a8a"), Color("2a8ab0"), Color("c8362a"), Color("4aa040")]
	for i in 5:
		Props.box(c, Vector3(0.12, 0.8, 0.08), Vector3(-0.24 + i * 0.12, 0, 0), cols[i])
	return c

## The sale (Genesis 37:25-28): a caravan of Ishmaelite merchants comes in sight, Judah proposes selling him, twenty pieces of silver
## change hands, and Joseph is led away behind the camels, bound.
func _caravan(ch) -> void:
	var start := Kit.ground(pit_pos + Vector3(-40, 0, 22))
	var stop := Kit.ground(pit_pos + Vector3(10, 0, 2))
	var far := Kit.ground(dothan + Vector3(95, 0, 60))
	var loads := [Color("c9702a"), Color("7a2f4a"), Color("b8a24a"), Color("4a6a3a")]
	for i in 4:
		var c: Node3D = Fauna.create("camel")
		c.position = start + Vector3(-i * 4.0, 0, i * 1.5)
		ch.fauna_root.add_child(c)
		c.home = stop + Vector3(-3.0 - i * 3.5, 0, i * 1.2)
		c.radius = 1.0
		c.discovered = true
		Props.box(c, Vector3(1.1, 0.7, 1.4), Vector3(0, 2.1, 0), loads[i])          # spices, balm and myrrh, as the text says
		Props.box(c, Vector3(1.2, 0.12, 1.5), Vector3(0, 1.76, 0), Color("5a4630"))
		camels.append(c)
	var MERCH := ["abel", "nimrod", "cain", "builder"]
	var cols := [Color("2f4f7a"), Color("8c3b2a"), Color("b07a2a"), Color("3b5d63")]
	for i in 4:
		var m := Kit.person(ch, MERCH[i], start + Vector3(2.0, 0, -i * 2.0), 1.0, {"shirt": cols[i], "shorts": Color("5a4630")})
		m.walk_to(stop + Vector3(-1.5, 0, -2.0 + i * 1.8), 3.2)
		merchants.append(m)
	# the brothers go out to meet them
	for i in brothers.size():
		var br: Node3D = brothers[i]
		br.walk_to(Kit.ground(stop + Vector3(-5.0 + (i % 5) * 1.3, 0, 3.5 + (i / 5) * 1.6)), 2.4)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(6.0)
	tw.tween_callback(func(): Props.bubble(brothers[3], "Come, and let us sell him to the Ishmeelites", 4.5))
	tw.tween_interval(4.0)
	tw.tween_callback(func(): Props.bubble(merchants[0], "Twenty pieces of silver", 4.0))
	tw.tween_interval(2.0)
	tw.tween_callback(_coins.bind(ch, stop + Vector3(-3.0, 0, 2.0)))
	tw.tween_callback(func(): Sfx.play_chime(ch))
	tw.tween_interval(3.0)
	# Joseph is lifted out of the pit and led away behind the camels
	tw.tween_callback(func() -> void:          # drawn up out of the pit
		ch.player.pitch = 0.35
		ch.player.cam_distance = 6.5)
	tw.tween_property(ch.player, "global_position", ch.player.global_position + Vector3(-2.0, 6.5, 0), 1.2)
	tw.tween_property(ch.player, "global_position", Kit.ground(stop + Vector3(-2.5, 0, -0.5)) + Vector3(0, 0.4, 0), 2.0)
	tw.tween_interval(1.5)
	for m in merchants:
		tw.tween_callback(m.walk_to.bind(far, 2.4))
	for c in camels:
		tw.tween_callback(func(): c.home = far)
	tw.tween_property(ch.player, "global_position", far + Vector3(-3.0, 0.4, 0), 36.0)

func _coins(ch, at: Vector3) -> void:
	for i in 6:
		var coin := Props.box(ch, Vector3(0.22, 0.04, 0.22), Kit.ground(at) + Vector3((i % 3) * 0.26, 0.08 + (i / 3) * 0.05, 0.0), Color("e0b43a"))
		coin.material_override = Props.mat(Color("e0b43a"), 0.3, 0.15)

func _bloody_coat(ch) -> void:
	var p := Kit.ground(pit_pos + Vector3(-6, 0, -2))
	var coat := Props.box(ch, Vector3(0.9, 0.05, 0.7), p + Vector3(0, 0.06, 0), Color("c9702a"))
	var stain := Props.box(coat, Vector3(0.5, 0.02, 0.4), Vector3(0.1, 0.04, 0.0), Color("6a0a0a"))
	stain.material_override = Props.mat(Color("5a0808"), 0.5)
	if _coat:
		_coat.queue_free()

func _to_jacob(ch) -> void:
	await ch.hud.fade_out(0.9).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 17.5
	ch.player.visible = false        # Joseph is gone: we see his father's grief
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, -10)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp)
	ch.player.pitch = 0.3
	jacob.global_position = Kit.ground(camp + Vector3(0, 0, -2))
	jacob.gesture("pray")
	for i in 3:
		var br: Node3D = brothers[i]
		br.global_position = Kit.ground(camp + Vector3(-4 + i * 4.0, 0, 4.0))
		br.gesture("angry")
	Props.box(jacob, Vector3(0.6, 1.0, 0.4), Vector3(0, 0.9, 0.0), Color("4a3f32"))       # the sackcloth
	Props.bubble(jacob, "Joseph is without doubt rent in pieces", 6.0, 2.6)
	ch.hud.fade_in(1.4)

## The people of the land: more than the few who speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 40, 16.0, 4.0, 77)
	Multitude.spawn(ch, dothan, 34, 14.0, 3.0, 78)
