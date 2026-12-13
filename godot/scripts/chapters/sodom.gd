extends RefCounted
## Sodom and Gomorrah (Genesis 18-19). You play Lot. Abraham pleads for the city, two angels come to Sodom at evening, the mob surrounds
## your house and is struck blind, you flee at dawn while fire and brimstone fall, and your wife looks back and becomes a pillar of salt.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const City := preload("res://scripts/city.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

const MOB := ["builder", "cain", "nimrod", "abel", "builder", "cain"]

var town: Vector3
var gate: Vector3
var lot_house: Vector3
var ridge_pt: Vector3
var pillar_pos: Vector3
var abraham: Node3D
var angels: Array = []
var family: Array = []
var wife: Node3D
var mob: Array = []
var houses: Array = []
var villages: Array = []
var _pillar: Node3D
var _taken: Array = []
var _done := {}
var _stage := 0
var _smoke: Array = []

func build(ch) -> void:
	town = Props.flat(_taken, 0.0, 80.0, 30.0, 40.0, false)
	var res: Dictionary = City.build(ch, town, 0.0, Vector3(0, 0, 0))
	houses = res.get("houses", [])
	gate = Kit.ground(town + Vector3(0, 0, -40.0))
	for s in [-1, 1]:        # the city gate: two stone pillars and a lintel
		Props.box(ch, Vector3(2.2, 9.0, 2.2), gate + Vector3(5.5 * s, 4.5, 0), Color("9a8e78"))
		Props.solid(ch, Vector3(2.2, 9.0, 2.2), gate + Vector3(5.5 * s, 4.5, 0))
	Props.box(ch, Vector3(13.0, 1.6, 2.4), gate + Vector3(0, 9.4, 0), Color("8d826c"))
	lot_house = Kit.ground(gate + Vector3(16, 0, 8))
	City.house(ch, lot_house, -1.2, 3)
	ridge_pt = Props.flat(_taken, 0.0, -80.0, 40.0, 20.0)
	pillar_pos = Kit.ground(gate + Vector3(0, 0, -34.0))
	ridge_pt = Kit.ground(gate + Vector3(0, 0, -72.0))
	# Abraham at his lookout, where he stood before the Lord
	abraham = Kit.person(ch, "elder", Vector3(-12, 0, 10))
	abraham.target = ch.player
	ch.goal_override = {"pos": gate + Vector3(0, 0, 6), "kind": "none"}
	# Zoar, the little city
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var zoar := Kit.ground(ridge_pt + Vector3(40, 0, -70))
	World.village(ch, zoar, rng, 2, true)
	villages = [{"pos": zoar, "col": Color("c9985a"), "kind": "place", "label": "Zoar"}]
	villages.append_array(World.villages(ch, 4, 29, [Vector3.ZERO, town, zoar, ridge_pt], ["Gomorrah", "Admah", "Zeboiim", "Bela"], 3, 70.0, 65.0))
	_crowds(ch)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": town, "col": Color("e0884a"), "kind": "place", "label": "Sodom"},
		{"pos": gate, "col": Color("c9985a"), "kind": "place", "label": "Gate"}]
	if _stage >= 2:
		out.append({"pos": pillar_pos, "col": Color("f2efe6"), "kind": "place", "label": "Pillar of salt"})
	out.append_array(villages)
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("cry of Sodom and Gomorrah") and not _done.has("cry"):
		_done["cry"] = true
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, town)
		Props.bubble(abraham, "Wilt thou destroy the righteous with the wicked?", 6.0, 2.4)
	elif t.contains("Abraham drew near") or t.contains("Oh let not the Lord be angry"):
		abraham.gesture("talk")
	elif t.contains("two angels to Sodom at even") and not _done.has("angels"):
		_done["angels"] = true
		_meet_gate(ch)
	elif t.contains("compassed the house round") and not _done.has("mob"):
		_done["mob"] = true
		_mob(ch)
	elif t.contains("smote the men that were at the door") and not _done.has("blind"):
		_done["blind"] = true
		_blind(ch)
	elif t.contains("morning arose") and not _done.has("morning"):
		_done["morning"] = true
		_dawn(ch)
	elif t.contains("brought him forth") and not _done.has("out"):
		_done["out"] = true
		_outside(ch)
	elif t.contains("rained upon Sodom") and not _done.has("rain"):
		_done["rain"] = true
		_stage = 1
		_fire(ch)
		_wife_lags(ch)
	elif t.contains("pillar of salt") and not _done.has("salt"):
		_done["salt"] = true
		_stage = 2
		_salt(ch)
	elif t.contains("smoke of the country") and not _done.has("smoke"):
		_done["smoke"] = true
		Props.bubble(abraham, "The smoke of a furnace...", 5.0, 2.4)
		ch.goal_override = {"pos": pillar_pos + Vector3(3.0, 0, 3.0), "kind": "none"}

func _meet_gate(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.player.global_position = gate + Vector3(0, 0.6, -7.0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(gate, town)
	ch.player.pitch = 0.25
	for k in 2:
		var a: Node3D = Props.angel(ch, Kit.ground(gate + Vector3(-1.8 + k * 3.6, 0, 5.0)))
		a.scale = Vector3.ONE * 1.1
		a.rotation.y = PI
		Props.flap(a)
		angels.append(a)
	abraham.global_position = Kit.ground(Vector3(-40, 0, -30))
	ch.hud.fade_in(1.0)
	Sfx.play_chime(ch)

func _mob(ch) -> void:
	for a in angels:
		a.global_position = Kit.ground(lot_house + Vector3(-1.5 + angels.find(a) * 3.0, 0, 7.5)) + Vector3(0, 0, 0)
	ch.player.global_position = Kit.ground(lot_house + Vector3(0, 0, 11)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, lot_house)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 16:
		var a := i * TAU / 16.0
		var p := lot_house + Vector3(cos(a) * 8.0, 0, sin(a) * 8.0) + Vector3(0, 0, 0)
		var n := Kit.person(ch, MOB[i % MOB.size()], p, rng.randf_range(0.95, 1.05))
		if i % 2 == 0:
			n.hold("angry")
		else:
			n.gesture("punch")
		mob.append(n)
	ch.set_weather("cloudy")

func _blind(ch) -> void:
	var tw: Tween = ch.create_tween()
	for n in mob:
		var dest: Vector3 = Kit.ground(n.global_position + Vector3(randf_range(-12, 12), 0, randf_range(-12, 12)))
		n.walk_to(dest, 0.9)
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.98, 0.9)
	flash.light_energy = 0.0
	flash.omni_range = 40.0
	flash.position = lot_house + Vector3(0, 5, 6)
	ch.add_child(flash)
	tw.tween_property(flash, "light_energy", 8.0, 0.6)
	tw.tween_property(flash, "light_energy", 0.0, 2.0)
	tw.tween_callback(flash.queue_free)
	Sfx.play_chime(ch)
	for n in mob:
		Props.bubble(n, "Where is the door?", 4.0)
		break

func _dawn(ch) -> void:
	var tw: Tween = ch.create_tween()
	tw.tween_property(ch.sky, "hour", 6.2, 5.0)
	ch.set_weather("clear")
	for a in angels:
		a.get_parent().remove_child(a)
		ch.add_child(a)
		a.global_position = Kit.ground(lot_house + Vector3(-1.5 + angels.find(a) * 3.0, 0, 7.0))
	Props.bubble(angels[0], "Arise! Take thy wife!", 5.0, 3.2)

func _outside(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	var p := Kit.ground(gate + Vector3(0, 0, -16.0))
	ch.player.global_position = p + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(p, ridge_pt)
	ch.player.pitch = 0.3
	for k in 3:        # his wife and his two daughters
		var f := Kit.person(ch, "eve", p + Vector3(-2.0 + k * 2.0, 0, 3.0), 0.97, {"tint": [Color("c9d8ff"), Color("ffd0d0"), Color("e0d0ff")][k]})
		family.append(f)
		if k == 0:
			wife = f
		else:
			f.target = ch.player
			f.follow = true
	for a in angels:
		a.global_position = Kit.ground(p + Vector3(-3.5 + angels.find(a) * 7.0, 0, 2.0))
	mob.clear()
	ch.hud.fade_in(1.0)
	Props.bubble(angels[1], "Look not behind thee!", 5.0, 3.2)

func _fire(ch) -> void:
	ch.set_weather("storm")
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, town)       # look back at the city: it is burning
	ch.player.pitch = 0.18
	for h in houses:
		if is_instance_valid(h):
			Props.fire(ch, h.global_position + Vector3(0, 2.0, 0), 1.5, 1.6)
	Kit.fire_rain(ch, town, 42.0, 22.0, 2.0)
	for k in 5:      # towers of smoke
		var col := Node3D.new()
		col.position = town + Vector3(randf_range(-22, 22), 6, randf_range(-22, 22))
		ch.add_child(col)
		for j in 6:
			var sm := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = 4.0 + j * 1.4
			sp.height = sp.radius * 2.0
			sm.mesh = sp
			sm.position.y = j * 9.0
			var mt := Props.mat(Color(0.12, 0.1, 0.1), 1.0, 0.0, 0.55)
			sm.material_override = mt
			sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			col.add_child(sm)
		_smoke.append(col)
	ch.goal_override = {"pos": ridge_pt, "kind": "none"}

func _wife_lags(_ch) -> void:
	# she is slow: she stays behind and watches the city burn
	if wife:
		wife.follow = false
		wife.walk_to(pillar_pos + Vector3(0, 0, 2.0), 2.2)

func _salt(ch) -> void:
	if wife:
		wife.visible = false
	_pillar = Kit.salt_pillar(ch, pillar_pos)
	_pillar.scale = Vector3.ONE * 0.01
	ch.create_tween().tween_property(_pillar, "scale", Vector3.ONE, 1.4).set_trans(Tween.TRANS_BACK)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, pillar_pos)
	ch.player.pitch = 0.25
	Sfx.play_chime(ch)
	ch.goal_override = {"pos": pillar_pos + Vector3(3.0, 0, 3.0), "kind": "none"}

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, town, 120, 40.0, 6.0, 12)
