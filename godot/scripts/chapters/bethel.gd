extends RefCounted
## Bethel (Genesis 28): Jacob sleeps on a stone for a pillow, and dreams of a ladder to heaven with angels going up and down.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Npc := preload("res://scripts/npc.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

const TOP := 34.0

var spot: Vector3
var jacob: Node3D
var _stone: MeshInstance3D
var _ladder: Node3D
var _light: OmniLight3D
var _glow: MeshInstance3D
var _angels: Array = []
var _taken: Array = []
var villages: Array = []
var _done := {}

func build(ch) -> void:
	spot = Props.flat(_taken, 0.0, 16.0, 30.0, 10.0)
	jacob = ch.player     # you are Jacob
	# his stone pillow
	_stone = Props.box(ch, Vector3(0.8, 0.5, 0.6), spot + Vector3(-2.9, 0.25, 0.0), Color("85807a"), 0.3)
	Props.fire(ch, spot + Vector3(3.5, 0, -2.0), 0.8, 1.6)     # his small campfire
	_build_ladder(ch)
	ch.goal_override = {"pos": spot + Vector3(5.0, 0, 5.5), "kind": "none"}
	villages = World.villages(ch, 10, 99, [Vector3.ZERO, spot], ["Luz", "Beersheba", "Haran", "Gerar", "Shechem", "Dothan", "Hebron", "Salem", "Bethlehem", "Jericho"], 4, 60.0, 55.0)   # the ladder's foot

func _build_ladder(ch) -> void:
	_ladder = Node3D.new()
	_ladder.position = spot + Vector3(5.0, 0, 5.5)
	ch.add_child(_ladder)
	var gold := Color(1.0, 0.93, 0.7)
	for s in [-1, 1]:
		var rail := Props.box(_ladder, Vector3(0.14, TOP, 0.14), Vector3(0.9 * s, TOP * 0.5, 0), gold)
		rail.material_override = Props.mat(gold, 0.5, 3.5)
	for i in 28:
		var rung := Props.box(_ladder, Vector3(1.9, 0.09, 0.09), Vector3(0, 1.0 + i * 1.2, 0), gold)
		rung.material_override = Props.mat(gold, 0.5, 3.5)
	_light = OmniLight3D.new()
	_light.position = Vector3(0, TOP + 4.0, 0)
	_light.light_color = Color(1.0, 0.95, 0.8)
	_light.light_energy = 0.0
	_light.omni_range = 60.0
	_ladder.add_child(_light)
	# the glory at the top: "the LORD stood above it"
	_glow = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 3.0
	sm.height = 6.0
	_glow.mesh = sm
	_glow.position = Vector3(0, TOP + 4.0, 0)
	var gm := Props.mat(Color(1.0, 0.97, 0.85), 1.0, 5.0, 0.55)
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow.material_override = gm
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.scale = Vector3.ONE * 0.001
	_ladder.add_child(_glow)
	# angels climbing up and coming down, forever
	for i in 5:
		var a := Props.angel(_ladder, Vector3((i % 2) * 1.2 - 0.6, 1.0, (i % 3 - 1) * 0.5))
		a.scale = Vector3.ONE * 1.1
		Props.flap(a)
		a.visible = false
		_angels.append(a)
		var up := i % 2 == 0
		var tw := a.create_tween().set_loops()
		var y0 := 1.0 + i * 5.5 if up else TOP - 2.0 - i * 4.0
		a.position.y = y0
		tw.tween_property(a, "position:y", TOP - 1.0 if up else 1.0, 14.0 * (1.0 - (y0 / TOP) * 0.0)).set_trans(Tween.TRANS_LINEAR)
		tw.tween_property(a, "position:y", 1.0 if up else TOP - 1.0, 0.01)
	_ladder.visible = false

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": spot, "col": Color("e6c27a"), "kind": "place", "label": "Bethel"}]
	out.append_array(villages)
	return out

## Jacob lies down with his head on the stone and falls asleep (you). The camera stays with you; the dream plays out above.
func _lie_down(ch) -> void:
	await ch.hud.fade_out(0.6).finished
	var p := spot + Vector3(-2.0, 0.3, 0.3)
	ch.player.global_position = p
	ch.player.velocity = Vector3.ZERO
	ch.player.yaw = PI * 0.5
	ch.player.movement_enabled = false
	ch.player.force_anim("sleep", 1.2)
	ch.hud.fade_in(0.9)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("lighted upon a certain place") and not _done.has("sleep"):
		_done["sleep"] = true
		_lie_down(ch)
	elif t.contains("he dreamed") and not _done.has("dream"):
		_done["dream"] = true
		var d: Vector3 = _ladder.global_position - ch.player.global_position
		ch.player.yaw = atan2(-d.x, -d.z)      # turn to face the ladder
		ch.player.pitch = 0.1
		_ladder.visible = true
		_ladder.scale = Vector3(1, 0.01, 1)
		ch.create_tween().tween_property(_ladder, "scale", Vector3.ONE, 5.0).set_trans(Tween.TRANS_SINE)
		for a in _angels:
			a.visible = true
		Sfx.play_chime(ch)
	elif t.contains("the Lord stood above it") and not _done.has("lord"):
		_done["lord"] = true
		ch.create_tween().tween_property(_light, "light_energy", 5.0, 3.0)
		ch.create_tween().tween_property(_glow, "scale", Vector3.ONE, 3.0).set_trans(Tween.TRANS_SINE)
		Sfx.play_chime(ch)
	elif t.contains("awaked out of his sleep") and not _done.has("wake"):
		_done["wake"] = true
		ch.player.force_anim("standup", 0.6)
		var tw: Tween = ch.create_tween()
		tw.tween_interval(3.5)
		tw.tween_callback(func():
			ch.player.force_anim("pray", 0.4)
			ch.create_tween().tween_callback(ch.player.release_anim).set_delay(4.0)
			# he sets the stone upright as a pillar
			_stone.rotation = Vector3.ZERO
			_stone.scale = Vector3(1, 3.2, 1)
			_stone.position.y = 0.4)
