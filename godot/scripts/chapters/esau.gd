extends RefCounted
## Jacob and Esau (Genesis 25 and 27). You play Jacob, the quiet man who dwells in tents. You stir the red pottage for hungry Esau,
## who sells his birthright; later, in goatskins and Esau's raiment, you carry savoury meat to blind old Isaac and win the blessing.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Rig := preload("res://scripts/rig.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

var camp: Vector3
var pot_pos: Vector3
var tent_pos: Vector3
var field: Vector3
var isaac: Node3D
var rebekah: Node3D
var esau: Node3D
var villages: Array = []
var _taken: Array = []
var _done := {}
var _aura: OmniLight3D

func build(ch) -> void:
	camp = Props.flat(_taken, 0.0, 36.0, 30.0, 24.0)
	Kit.camp(ch, camp, 4, 14.0, [Color("7d6a52"), Color("8a7358"), Color("6f5c46")], 1.0)
	# the cooking fire with the pot of red pottage
	pot_pos = Kit.ground(camp + Vector3(6, 0, 3))
	Props.fire(ch, pot_pos, 1.0, 2.2)
	var pot := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.55
	cm.bottom_radius = 0.4
	cm.height = 0.6
	pot.mesh = cm
	pot.position = pot_pos + Vector3(0, 1.0, 0)
	pot.material_override = Props.mat(Color("2c2622"), 0.7)
	ch.add_child(pot)
	var stew := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.5
	dm.bottom_radius = 0.5
	dm.height = 0.03
	stew.mesh = dm
	stew.position = pot_pos + Vector3(0, 1.28, 0)
	stew.material_override = Props.mat(Color("a8321c"), 0.4, 0.6)
	ch.add_child(stew)
	# Isaac's great tent
	tent_pos = Kit.ground(camp + Vector3(-12, 0, -4))
	var big := Props.tent(ch, tent_pos, PI / 2.0, Color("9a8460"))
	big.scale = Vector3.ONE * 1.5
	isaac = Kit.person(ch, "isaac", tent_pos + Vector3(4.5, 0, 0))
	rebekah = Kit.person(ch, "eve", camp + Vector3(3, 0, 6), 1.0, {"tint": Color("cfe8c0")})
	field = Kit.ground(Vector3(75, 0, -50))
	esau = Kit.person(ch, "nimrod", field)
	var rng := RandomNumberGenerator.new()
	rng.seed = 25
	for i in 8:       # the flock beside the tents
		var a: Node3D = Fauna.create("goat" if i % 2 == 0 else "sheep")
		var p := Kit.ground(camp + Vector3(rng.randf_range(-22, 22), 0, rng.randf_range(14, 26)))
		a.position = p
		ch.fauna_root.add_child(a)
		a.home = p
		a.radius = 5.0
	ch.goal_override = {"pos": pot_pos + Vector3(0, 0, 3.0), "kind": "none"}
	villages = World.villages(ch, 5, 37, [Vector3.ZERO, camp, field], ["Beer-lahai-roi", "Gerar", "Beersheba", "Hebron", "Rehoboth"], 3, 60.0, 62.0)
	_crowds(ch)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": camp, "col": Color("e6c27a"), "kind": "place", "label": "Isaac's camp"},
		{"pos": pot_pos, "col": Color("c9654a"), "kind": "place", "label": "The pottage"}]
	if esau and is_instance_valid(esau):
		out.append({"pos": esau.global_position, "col": Color("7fd0ff"), "kind": "person", "label": "Esau"})
	out.append_array(villages)
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("Two nations are in thy womb") and not _done.has("womb"):
		_done["womb"] = true
		rebekah.gesture("pray")
	elif t.contains("the boys grew") or t.contains("And the boys grew"):
		esau.walk_to(Kit.ground(field + Vector3(-20, 0, 0)), 1.6)
		Props.bubble(esau, "A cunning hunter", 3.5)
	elif t.contains("Jacob sod pottage") and not _done.has("sod"):
		_done["sod"] = true
		esau.walk_to(Kit.ground(pot_pos + Vector3(30, 0, 0)), 2.4)
	elif t.contains("Feed me, I pray thee") and not _done.has("feed"):
		_done["feed"] = true
		esau.walk_to(Kit.ground(pot_pos + Vector3(2.2, 0, 1.2)), 3.0)
		esau.gesture("angry")
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, pot_pos + Vector3(2.2, 0, 1.2))
	elif t.contains("Sell me this day thy birthright"):
		Kit.act(ch, "talk", 3.0)
	elif t.contains("at the point to die"):
		esau.gesture("talk")
	elif t.contains("pottage of lentiles") and not _done.has("ate"):
		_done["ate"] = true
		esau.gesture("wave")
		esau.walk_to(Kit.ground(field), 2.0)
		Props.bubble(esau, "What profit is a birthright?", 4.0)
	elif t.contains("his eyes were dim") and not _done.has("old"):
		_done["old"] = true
		_old_isaac(ch)
	elif t.contains("Rebekah spake unto Jacob") and not _done.has("reb"):
		_done["reb"] = true
		rebekah.gesture("talk")
		Props.bubble(rebekah, "Obey my voice", 3.5)
		esau.walk_to(Kit.ground(field + Vector3(40, 0, 20)), 3.0)      # Esau is away hunting venison
	elif t.contains("skins of the kids of the goats") and not _done.has("skins"):
		_done["skins"] = true
		_goatskins(ch)
	elif t.contains("Come near, I pray thee") and not _done.has("feel"):
		_done["feel"] = true
		isaac.gesture("talk")
		Kit.act(ch, "talk", 3.0)
	elif t.contains("dew of heaven") and not _done.has("bless"):
		_done["bless"] = true
		_bless(ch)
	elif t.contains("Esau his brother came in from his hunting") and not _done.has("in"):
		_done["in"] = true
		esau.global_position = Kit.ground(tent_pos + Vector3(14, 0, 8))
		esau.walk_to(Kit.ground(tent_pos + Vector3(6, 0, 3)), 3.4)
	elif t.contains("exceeding bitter cry") and not _done.has("cry"):
		_done["cry"] = true
		esau.gesture("angry")
		Props.bubble(esau, "Bless me, even me also!", 4.5)
	elif t.contains("Esau hated Jacob") and not _done.has("hate"):
		_done["hate"] = true
		esau.gesture("punch")
		ch.set_weather("cloudy")
	elif t.contains("flee thou to Laban") and not _done.has("flee"):
		_done["flee"] = true
		rebekah.gesture("talk")
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, camp + Vector3(-100, 0, -80))

## Years later: the blind old man in his tent.
func _old_isaac(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	if not is_instance_valid(ch):
		return
	ch.sky.hour = 12.5
	isaac.global_position = Kit.ground(tent_pos + Vector3(4.0, 0, 0))
	isaac.gesture("talk")
	ch.player.global_position = Kit.ground(camp + Vector3(0, 0, 8)) + Vector3(0, 0.4, 0)
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, tent_pos)
	ch.hud.fade_in(1.0)
	Props.bubble(isaac, "Bring me savoury meat, Esau", 5.0)

## Goatskins on his hands and neck, and the dish of savoury meat in his hands.
func _goatskins(ch) -> void:
	for s in [-1, 1]:
		var fur := Props.box(ch.player.pivot, Vector3(0.16, 0.5, 0.16), Vector3(0.42 * s, 0.55, 0.05), Color("6b4a2c"))
		fur.rotation.z = 0.15 * s
	Props.box(ch.player.pivot, Vector3(0.5, 0.1, 0.2), Vector3(0, 1.05, -0.05), Color("6b4a2c"))
	var plate := Props.box(ch.player.pivot, Vector3(0.5, 0.05, 0.5), Vector3(0, 0.65, 0.5), Color("8a7a60"))
	var meat := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.2
	sm.height = 0.3
	meat.mesh = sm
	meat.position = Vector3(0, 0.1, 0)
	meat.material_override = Props.mat(Color("7a3a1a"), 0.7)
	plate.add_child(meat)
	ch.goal_override = {"pos": isaac.global_position + Vector3(0, 0, 3.0), "kind": "none"}
	Props.bubble(ch.player, "Goatskins on my hands...", 4.0, 2.6)

func _bless(ch) -> void:
	_aura = OmniLight3D.new()
	_aura.light_color = Color(1.0, 0.88, 0.55)
	_aura.light_energy = 0.0
	_aura.omni_range = 16.0
	_aura.position = isaac.global_position + Vector3(0, 2.0, 1.0)
	ch.add_child(_aura)
	var tw: Tween = ch.create_tween()
	tw.tween_property(_aura, "light_energy", 4.0, 1.5)
	tw.tween_interval(5.0)
	tw.tween_property(_aura, "light_energy", 0.0, 2.0)
	tw.tween_callback(_aura.queue_free)
	isaac.gesture("pray")
	Sfx.play_chime(ch)

## The people of the land: more than the few who speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, camp, 40, 16.0, 4.0, 75)
	Multitude.spawn(ch, field, 22, 12.0, 2.0, 76)
