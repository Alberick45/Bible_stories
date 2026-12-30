extends RefCounted
## Moriah (Genesis 22): Abraham and Isaac climb the mountain to an altar of stones; the angel of the LORD calls from heaven,
## and a ram is caught in a thicket.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Npc := preload("res://scripts/npc.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")
const Kit := preload("res://scripts/kit.gd")

var peak: Vector3
var abraham: Node3D
var isaac: Node3D
var _altar: Node3D
var _wood: Node3D
var _ram: Node3D
var _bundle: Node3D
var _brand: Node3D
var _angel: Node3D
var villages: Array = []
var _done := {}

func build(ch) -> void:
	peak = Props.summit(110.0)
	_altar = Props.stone_altar(ch, peak, 1.1)
	_wood = Node3D.new()
	_wood.position = peak + Vector3(0, 1.55, 0)
	_wood.visible = false      # the wood is carried up by Isaac, then laid in order
	ch.add_child(_wood)
	for i in 8:   # the wood for the burnt offering
		var lg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.1
		cm.bottom_radius = 0.1
		cm.height = 1.8
		lg.mesh = cm
		lg.position = Vector3(cos(i) * 0.3, 0.12 * (i % 3), sin(i) * 0.3)
		lg.rotation = Vector3(deg_to_rad(80), i * 0.8, 0)
		lg.material_override = Props.mat(Color("5a3f26"))
		_wood.add_child(lg)
	# Abraham and Isaac begin at the foot of the mountain and walk up
	var start := Vector3(0, 0, 0)
	start.y = Terrain.height(0, 0)
	abraham = ch.player      # you are Abraham; Isaac follows you up the mountain
	isaac = Npc.spawn(ch, "res://assets/characters/isaac.fbx", start + Vector3(-1.0, 0, 3.5))
	isaac.target = ch.player
	isaac.follow = true
	# the ram's thicket, up near the altar
	var th := peak + Vector3(-9, 0, 6)
	th.y = Terrain.height(th.x, th.z)
	for i in 6:
		var bush := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 1.5
		bush.mesh = sm
		bush.position = th + Vector3(cos(i * 1.1) * 1.4, 0.7 + (i % 2) * 0.3, sin(i * 1.1) * 1.4)
		bush.material_override = Props.mat(Color("4d6a2e").darkened(0.15 * (i % 3)))
		ch.add_child(bush)
	_ram = Fauna.create("goat")
	_ram.set_process(false)
	_ram.position = th + Vector3(0, 0, 0.4)
	_ram.scale = Vector3.ONE * 1.25
	_ram.visible = false
	ch.add_child(_ram)
	ch.goal_override = {"pos": peak, "kind": "none"}
	# the cities of the land: Abraham is a stranger among many peoples
	villages = World.villages(ch, 8, 55, [Vector3.ZERO, peak, peak + Vector3(60, 0, 0), peak - Vector3(60, 0, 0), peak + Vector3(0, 0, 60), peak - Vector3(0, 0, 60)], ["Salem", "Gerar", "Beersheba", "Hebron", "Sodom", "Zoar", "Mamre", "Kadesh"], 3, 70.0, 58.0)

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": peak, "col": Color("e6c27a"), "kind": "place", "label": "Altar on Moriah"}]
	out.append_array(villages)
	if isaac and is_instance_valid(isaac):
		out.append({"pos": (isaac as Node3D).global_position, "col": Color("7fd0ff"), "kind": "person", "label": "Isaac"})
	return out

func _climb(to: Vector3, speed: float) -> void:
	pass   # Isaac simply follows you up the slope

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		if String(b["instruction"]).contains("Climb"):
			ch.goal_override = {"pos": Kit.ground(peak + Vector3(0, 0, -6.0)), "kind": "none"}
		else:
			ch.goal_override = {"pos": peak, "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("Take now thy son"):
		_act(ch, "pray", 3.5)
	elif t.contains("rose up early") and not _done.has("up"):
		_done["up"] = true
		_climb(peak + Vector3(0, 0, -25.0), 2.2)             # the long walk begins
	elif t.contains("lifted up his eyes, and saw the place afar") and not _done.has("far"):
		_done["far"] = true
		_climb(peak + Vector3(0, 0, -14.0), 2.2)
	elif t.contains("took the wood of the burnt offering") and not _done.has("carry"):
		_done["carry"] = true
		_carry(ch)
	elif t.contains("stretched forth his hand") and not _done.has("knife"):
		_done["knife"] = true
		_knife(ch)
	elif t.contains("where is the lamb"):
		isaac.gesture("talk")
	elif t.contains("God will provide himself a lamb") and not _done.has("prov"):
		_done["prov"] = true
		_act(ch, "talk", 3.0)
		_climb(peak + Vector3(0, 0, -5.0), 1.8)
	elif t.contains("built an altar there") and not _done.has("alt"):
		_done["alt"] = true
		Props.fire(ch, peak + Vector3(0, 1.9, 0), 1.0, 2.0)
		_wood.visible = true
		if _bundle:
			_bundle.queue_free()
		if _brand:
			_brand.queue_free()
		_to_summit(ch)
	elif t.contains("angel of the Lord called") and not _done.has("angel"):
		_done["angel"] = true
		isaac.release()
		isaac.global_position = peak + Vector3(-2.2, 0, -2.6)
		_angel_descends(ch)
	elif t.contains("a ram caught in a thicket") and not _done.has("ram"):
		_done["ram"] = true
		_ram.visible = true
		_ram.scale = Vector3.ONE * 0.01
		ch.create_tween().tween_property(_ram, "scale", Vector3.ONE * 1.25, 1.2).set_trans(Tween.TRANS_BACK)
		Sfx.play_chime(ch)

## The climb takes a while: bring the player (and the two men) to the summit so the offering and the angel are seen.
func _act(ch, clip: String, secs: float) -> void:
	ch.player.force_anim(clip, 0.25)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(secs)
	tw.tween_callback(ch.player.release_anim)

func _to_summit(ch) -> void:
	await ch.hud.fade_out(0.6).finished
	var p := peak + Vector3(0, 0, -9.0)
	p.y = Terrain.height(p.x, p.z) + 0.3
	ch.player.global_position = p
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = PI
	ch.player.pitch = 0.25
	var pi := peak + Vector3(-2.2, 0, -2.6)
	pi.y = Terrain.height(pi.x, pi.z)
	isaac.global_position = pi
	isaac.follow = false
	isaac.global_position = peak + Vector3(0, 1.75, 0)      # bound upon the altar, on the wood
	isaac.hold("sleep")
	ch.hud.fade_in(0.8)
	Sfx.play_chime(ch)

## Isaac carries the wood on his back; Abraham carries the fire in his hand.
func _carry(ch) -> void:
	_bundle = Node3D.new()
	_bundle.position = Vector3(0, 1.45, -0.28)
	isaac.add_child(_bundle)
	for i in 7:
		var lg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.07
		cm.bottom_radius = 0.07
		cm.height = 1.3
		lg.mesh = cm
		lg.position = Vector3((i - 3) * 0.08, 0.06 * (i % 3), 0)
		lg.rotation = Vector3(0, 0, deg_to_rad(80 + i * 3))
		lg.material_override = Props.mat(Color("5a3f26"))
		_bundle.add_child(lg)
	_brand = Node3D.new()
	_brand.position = Vector3(0.38, 0.95, 0.22)
	ch.player.pivot.add_child(_brand)
	var stick := MeshInstance3D.new()
	var sc := CylinderMesh.new()
	sc.top_radius = 0.03
	sc.bottom_radius = 0.04
	sc.height = 0.6
	stick.mesh = sc
	stick.material_override = Props.mat(Color("3a2616"))
	_brand.add_child(stick)
	Props.fire(_brand, Vector3(0, 0.35, 0), 0.35, 1.4)
	Sfx.play_chime(ch)

## Abraham stretches out his hand and takes the knife: a blade glints over the altar.
func _knife(ch) -> void:
	var k := Props.box(ch, Vector3(0.06, 0.5, 0.02), peak + Vector3(0.3, 3.4, -2.0), Color(0.9, 0.92, 0.96), 0.0)
	k.material_override = Props.mat(Color(0.9, 0.92, 1.0), 0.2, 1.5)
	k.rotation = Vector3(0.4, 0, 0.3)
	var tw: Tween = ch.create_tween()
	tw.tween_property(k, "position:y", peak.y + 3.9, 1.8)
	tw.tween_interval(3.0)
	tw.tween_callback(k.queue_free)
	Kit.act(ch, "pray", 3.5)

func _angel_descends(ch) -> void:
	_angel = Props.angel(ch, peak + Vector3(-5, 40, 4))
	_angel.scale = Vector3.ONE * 1.6
	Props.flap(_angel)
	var tw: Tween = ch.create_tween()
	tw.tween_property(_angel, "position", peak + Vector3(-5, 7, 4), 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(9.0)
	tw.tween_property(_angel, "position", peak + Vector3(-5, 60, 4), 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(_angel.queue_free)
	Props.bubble(_angel, "Abraham, Abraham!", 5.0, 3.6)
