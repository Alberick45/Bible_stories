extends RefCounted
## Eden: the deep sleep and the creation of Eve (Genesis 2:21-23), then the LORD walking "in the cool of the day".

const Terrain := preload("res://scripts/terrain.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Npc := preload("res://scripts/npc.gd")
const Kit := preload("res://scripts/kit.gd")
const Models := preload("res://scripts/models.gd")
const Trees := preload("res://scripts/trees.gd")
const Props := preload("res://scripts/props.gd")

var eve: Node3D
var _done := {}

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("deep sleep") and not _done.has("sleep"):
		_done["sleep"] = true
		_sleep(ch)
	elif t.contains("took one of his ribs") and not _done.has("rib"):
		_done["rib"] = true
		_rib(ch)
	elif t.contains("made he a woman") and not _done.has("eve"):
		_done["eve"] = true
		_form_eve(ch)
	elif t.contains("bone of my bones") and not _done.has("bone"):
		_done["bone"] = true
		ch.player.do_action("talk")
		if eve:
			eve.gesture("wave")
	elif t.contains("serpent was more subtil") and not _done.has("serpent"):
		_done["serpent"] = true
		if _tree_pos == Vector3.ZERO:
			_tree_pos = ch.player.global_position + Vector3(6, 0, -6)
		_serpent_appear(ch)
	elif b.get("character", "") == "Serpent":
		_hiss(ch)
		if eve and is_instance_valid(eve) and _serpent:
			eve.target = _serpent
	elif t.contains("saw that the tree was good"):
		if eve and is_instance_valid(eve):
			eve.target = null
			eve.walk_to(_ground(_tree_pos + Vector3(1.0, 0, 1.2)), 2.2)
	elif t.contains("she took of the fruit"):
		_eve_eats(ch)
	elif t.contains("gave also unto her husband"):
		_eve_gives(ch)
	elif t.contains("eyes of them both were opened"):
		_eyes_opened(ch)
	elif t.contains("heard the voice of the Lord God"):
		ch.set_time_mode(3)
		ch.set_weather("clear")
		_god_arrive(ch)
	elif t.contains("hid themselves"):
		_hide(ch)
	elif t.contains("Where art thou"):
		_god_calls(ch)
	elif t.contains("cursed above all cattle"):
		_curse_serpent(ch)
	elif t.contains("sent him forth from the garden") or t.contains("sent forth him from"):
		ch.set_weather("mist")
		_expel(ch)
	elif t.contains("drove out the man"):
		_cherubim(ch)
	elif t.contains("cool of the day"):
		ch.set_time_mode(3)        # Evening
		ch.set_weather("clear")

func map_pins(_ch) -> Array:
	if eve and is_instance_valid(eve):
		return [{"pos": (eve as Node3D).global_position, "col": Color("7fd0ff"), "kind": "person", "label": "Eve"}]
	return []

func _sleep(ch) -> void:
	ch.hud.set_veil(0.55, 3.5)                 # the world dims as Adam sinks into the deep sleep
	ch.set_time_mode(4)                         # night falls while he sleeps
	ch.player.force_anim("sleep", 1.2)

## The rib: a small light lifts from Adam's side.
func _rib(ch) -> void:
	var p: Vector3 = ch.player.global_position
	var rib := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.05
	cm.height = 0.34
	rib.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.95, 0.8)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.92, 0.7)
	mat.emission_energy_multiplier = 4.0
	rib.material_override = mat
	rib.position = p + Vector3(0, 0.35, 0.2)
	ch.add_child(rib)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.9, 0.65)
	light.light_energy = 3.0
	light.omni_range = 8.0
	rib.add_child(light)
	var spot := p + _eve_offset(ch)
	var tw: Tween = ch.create_tween()
	tw.tween_property(rib, "position", p + Vector3(0, 2.4, 0.2), 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(rib, "position", spot + Vector3(0, 1.0, 0), 2.5).set_trans(Tween.TRANS_SINE)
	rib.set_meta("tw", tw)
	_done["rib_node"] = rib
	Sfx.play_chime(ch)

func _eve_offset(ch) -> Vector3:
	# Beside Adam, on the left of the screen from the default camera.
	return Vector3(-1.7, 0, 0.5)

func _form_eve(ch) -> void:
	var p: Vector3 = ch.player.global_position + _eve_offset(ch)
	p.y = Terrain.height(p.x, p.z)
	eve = Npc.spawn(ch, "res://assets/characters/eve.fbx", p)
	eve.target = ch.player
	var m: Node3D = eve.model
	var full: Vector3 = m.scale
	m.scale = full * 0.02
	# a soft column of light, like Adam's
	var beam := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.9
	cyl.bottom_radius = 0.9
	cyl.height = 40.0
	beam.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.92, 0.7, 0.3)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.material_override = mat
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.position = p + Vector3(0, 20, 0)
	ch.add_child(beam)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.88, 0.7)
	light.light_energy = 5.0
	light.omni_range = 14.0
	light.position = p + Vector3(0, 1.5, 0)
	ch.add_child(light)
	var tw: Tween = ch.create_tween().set_parallel(true)
	tw.tween_property(m, "scale", full, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 4.5)
	tw.tween_property(light, "light_energy", 0.0, 4.5)
	tw.chain().tween_callback(func():
		beam.queue_free()
		light.queue_free())
	if _done.has("rib_node") and is_instance_valid(_done["rib_node"]):
		_done["rib_node"].queue_free()
	Sfx.play_chime(ch)
	# Adam wakes: the dream lifts, day returns, he stands up.
	ch.hud.set_veil(0.0, 4.0)
	ch.set_time_mode(1)                         # morning
	ch.player.force_anim("standup", 0.6)
	var stand_len: float = ch.player.anim.get_animation("standup").length if ch.player.anim.has_animation("standup") else 3.0
	var wake: Tween = ch.create_tween()  # owned by the chapter, so it dies with it
	wake.tween_interval(minf(stand_len, 4.5))
	wake.tween_callback(func():
		ch.player.release_anim()
		if eve:
			eve.follow = true)

# ------------------------------------------------------------------ the Fall (Genesis 3)

var _tree_pos := Vector3.ZERO
var _serpent: Node3D
var _god: Node3D
var _god_light: OmniLight3D
var _hide_pos := Vector3.ZERO
var _gate := Vector3.ZERO
var _t := 0.0
var _cursed := false

## The player reached the Tree of Knowledge: Eve comes to stand beside it.
func on_marker(ch, _idx: int) -> void:
	_tree_pos = ch.last_marker_pos
	if eve and is_instance_valid(eve):
		eve.follow = false
		eve.target = ch.player
		eve.walk_to(_ground(_tree_pos + Vector3(1.8, 0, 2.0)), 3.0)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, _tree_pos)

func process(_ch, delta: float) -> void:
	_t += delta
	if _serpent and is_instance_valid(_serpent) and not _cursed:
		_serpent.rotation.z = sin(_t * 1.6) * 0.06      # a slow weave
		_serpent.scale = Vector3.ONE * (1.0 + sin(_t * 2.4) * 0.025)
	if _god and is_instance_valid(_god):
		_god_light.light_energy = 6.0 + sin(_t * 3.0) * 1.2
		_god.position.y = Terrain.height(_god.position.x, _god.position.z) + 0.0

func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, Terrain.height(p.x, p.z), p.z)

## A dry spot `dist` metres from `origin`, searching around the compass from `ang`.
func _dry_point(origin: Vector3, ang: float, dist: float) -> Vector3:
	for k in 16:
		var a := ang + k * 0.4 * (1 if k % 2 == 0 else -1)
		var p := origin + Vector3(cos(a), 0, sin(a)) * dist
		if Terrain.height(p.x, p.z) > Terrain.WATER_LEVEL + 0.8:
			return _ground(p)
	return _ground(origin + Vector3(dist, 0, 0))

func _serpent_appear(ch) -> void:
	var toward: Vector3 = (ch.player.global_position - _tree_pos)
	toward.y = 0
	var p := _ground(_tree_pos + toward.normalized().rotated(Vector3.UP, 0.5) * 1.5)
	_serpent = Models.spawn(ch, "Snake", p, 1.8)
	if _serpent == null:
		return
	_serpent.rotation.y = Kit.yaw_to(p, ch.player.global_position) + PI
	_serpent.scale = Vector3.ONE * 0.05
	create_tween_on(ch, _serpent, "scale", Vector3.ONE, 1.2)
	ch.player.yaw = Kit.yaw_to(ch.player.global_position, p)

func create_tween_on(ch, node: Node, prop: String, to, secs: float) -> void:
	var tw: Tween = ch.create_tween()
	tw.tween_property(node, prop, to, secs).set_trans(Tween.TRANS_SINE)

func _hiss(_ch) -> void:
	if _serpent and is_instance_valid(_serpent):
		var tw: Tween = _serpent.create_tween()
		tw.tween_property(_serpent, "position:y", _serpent.position.y + 0.18, 0.25)
		tw.tween_property(_serpent, "position:y", Terrain.height(_serpent.position.x, _serpent.position.z), 0.4)

func _fruit_orb(ch, from: Vector3, to: Node3D, secs: float) -> void:
	var o := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	o.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("e04b2f")
	mat.emission_enabled = true
	mat.emission = Color("ff6a3a")
	mat.emission_energy_multiplier = 2.5
	o.material_override = mat
	o.position = from
	ch.add_child(o)
	var tw: Tween = ch.create_tween()
	tw.tween_method(_orb_step.bind(o, from, to), 0.0, 1.0, secs)
	tw.tween_callback(o.queue_free)

func _orb_step(v: float, o: Node3D, from: Vector3, to: Node3D) -> void:
	if is_instance_valid(o) and is_instance_valid(to):
		var p := from.lerp(to.global_position + Vector3(0, 1.1, 0), v)
		p.y += sin(v * PI) * 0.6
		o.global_position = p

func _eve_eats(ch) -> void:
	if eve and is_instance_valid(eve):
		eve.walk_to(_ground(_tree_pos + Vector3(1.0, 0, 1.2)), 2.5)
		_fruit_orb(ch, _tree_pos + Vector3(0, 2.6, 0), eve, 2.2)
		var tw: Tween = ch.create_tween()
		tw.tween_interval(2.4)
		tw.tween_callback(func():
			if is_instance_valid(eve):
				eve.gesture("talk"))

func _eve_gives(ch) -> void:
	if eve and is_instance_valid(eve):
		var p: Vector3 = ch.player.global_position
		eve.target = ch.player
		eve.walk_to(p + Vector3(-1.3, 0, 0.8), 2.4)
		_fruit_orb(ch, eve.global_position + Vector3(0, 1.2, 0), ch.player, 1.8)
		var tw: Tween = ch.create_tween()
		tw.tween_interval(2.0)
		tw.tween_callback(func():
			ch.player.do_action("talk"))

## Their eyes are opened: the colour drains for a moment and they shrink from each other.
func _eyes_opened(ch) -> void:
	ch.hud.set_veil(0.5, 1.2)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(2.4)
	tw.tween_callback(func(): ch.hud.set_veil(0.0, 2.0))
	if eve and is_instance_valid(eve):
		eve.gesture("angry")

func _god_arrive(ch) -> void:
	_god = Node3D.new()
	var from := _dry_point(_tree_pos, 0.6, 42.0)
	_god.position = from
	ch.add_child(_god)
	var col := Color(1.0, 0.9, 0.55)
	var core := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.55
	cm.height = 2.6
	core.mesh = cm
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.albedo_color = Color(1.0, 0.95, 0.75, 0.55)
	cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core.material_override = cmat
	core.position.y = 1.5
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_god.add_child(core)
	var halo := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.9
	cy.bottom_radius = 1.4
	cy.height = 30.0
	halo.mesh = cy
	var hmat := StandardMaterial3D.new()
	hmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hmat.albedo_color = Color(1.0, 0.92, 0.65, 0.14)
	hmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo.material_override = hmat
	halo.position.y = 15.0
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_god.add_child(halo)
	_god_light = OmniLight3D.new()
	_god_light.light_color = col
	_god_light.light_energy = 6.0
	_god_light.omni_range = 22.0
	_god_light.position.y = 2.0
	_god.add_child(_god_light)
	var dust := CPUParticles3D.new()
	dust.amount = 40
	dust.lifetime = 3.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	dust.emission_sphere_radius = 1.0
	dust.gravity = Vector3(0, 0.4, 0)
	dust.scale_amount_min = 0.05
	dust.scale_amount_max = 0.1
	var dm := SphereMesh.new()
	dm.radius = 0.5
	dm.height = 1.0
	dust.mesh = dm
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.albedo_color = Color(1.0, 0.9, 0.55)
	dust.material_override = dmat
	dust.position.y = 1.5
	_god.add_child(dust)
	var near := _ground(_tree_pos + (from - _tree_pos).normalized() * 13.0)
	var tw: Tween = ch.create_tween()
	tw.tween_property(_god, "position", near, 11.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	Sfx.play_chime(ch)

## "...hid themselves from the presence of the Lord God amongst the trees": both run for cover.
func _hide(ch) -> void:
	var away: Vector3 = (_tree_pos - (_god.global_position if _god else _tree_pos + Vector3(30, 0, 0)))
	var ang := atan2(away.z, away.x)
	_hide_pos = _dry_point(_tree_pos, ang, 11.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for k in 3:                         # a small grove to hide in
		var a := TAU * k / 3.0 + 0.4
		var t := Trees.make("oak" if k != 1 else "cedar", 1.0, rng)
		t.position = _ground(_hide_pos + Vector3(cos(a), 0, sin(a)) * 3.4)
		ch.add_child(t)
	if eve and is_instance_valid(eve):
		eve.target = null
		eve.walk_to(_ground(_hide_pos + Vector3(1.6, 0, -1.0)), 4.2)
	_walk_player(ch, _ground(_hide_pos + Vector3(-1.4, 0, 0.6)), 5.0, "run")

## Move Adam on his own for a few seconds (story-driven), then hand control back.
func _walk_player(ch, dest: Vector3, secs: float, clip := "walk", give_back := true) -> void:
	var pl: Variant = ch.player
	var start: Vector3 = pl.global_position
	pl.movement_enabled = false
	pl.drift = false
	pl.yaw = Kit.yaw_to(start, dest)
	pl.force_anim(clip, 0.2)
	var d := dest - start
	pl.pivot.rotation.y = atan2(d.x, d.z)
	var tw: Tween = ch.create_tween()
	tw.tween_method(_walk_step.bind(pl, start, dest), 0.0, 1.0, secs)
	tw.tween_callback(_walk_end.bind(pl, give_back))

func _walk_step(v: float, pl: Node3D, start: Vector3, dest: Vector3) -> void:
	if not is_instance_valid(pl):
		return
	var p := start.lerp(dest, v)
	pl.velocity = Vector3.ZERO
	pl.global_position = Vector3(p.x, Terrain.height(p.x, p.z) + 0.05, p.z)

func _walk_end(pl: Node3D, give_back: bool) -> void:
	if not is_instance_valid(pl):
		return
	pl.release_anim()
	pl.drift = true
	if give_back:
		pl.movement_enabled = true

func _god_calls(ch) -> void:
	if _god and is_instance_valid(_god):
		var to := _ground(_hide_pos + (_god.global_position - _hide_pos).normalized() * 6.0)
		var tw: Tween = ch.create_tween()
		tw.tween_property(_god, "position", to, 5.0).set_trans(Tween.TRANS_SINE)
		ch.player.yaw = Kit.yaw_to(ch.player.global_position, _god.global_position)
		ch.hud.set_veil(0.0, 0.5)

func _curse_serpent(ch) -> void:
	if _serpent == null or not is_instance_valid(_serpent):
		return
	_cursed = true
	_serpent.rotation.z = 0.0
	# it falls flat to the dust and crawls away
	var tw: Tween = ch.create_tween()
	var far := _dry_point(_serpent.global_position, 1.0, 16.0)
	tw.tween_property(_serpent, "rotation:x", deg_to_rad(-80), 0.6)
	tw.tween_property(_serpent, "position", Vector3(far.x, far.y + 0.15, far.z), 9.0)
	tw.tween_callback(func(): _serpent.queue_free())
	_serpent.rotation.y = atan2(far.x - _serpent.position.x, far.z - _serpent.position.z)
	Sfx.play_chime(ch)

## The gate of Eden: two cherubim with a flaming sword; Adam and Eve are led out through it.
func _expel(ch) -> void:
	_gate = _dry_point(_tree_pos, 0.0, 30.0)             # east of the tree
	ch.hud.set_veil(0.25, 2.0)
	if eve and is_instance_valid(eve):
		eve.target = null
		eve.walk_to(_ground(_gate + Vector3(5.5, 0, 1.5)), 2.1)
	_walk_player(ch, _ground(_gate + Vector3(6.5, 0, -1.0)), 12.0, "walk", false)

func _cherubim(ch) -> void:
	if _gate == Vector3.ZERO:
		_gate = _dry_point(_tree_pos, 0.0, 30.0)
	for s in [-1, 1]:
		var a: Node3D = Props.angel(ch, _ground(_gate + Vector3(0, 0, 2.6 * s)))
		a.rotation.y = -PI / 2.0
		a.scale = Vector3.ONE * 1.5
		var sword := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.08, 2.2, 0.25)
		sword.mesh = sb
		var smat := StandardMaterial3D.new()
		smat.albedo_color = Color(1.0, 0.6, 0.2)
		smat.emission_enabled = true
		smat.emission = Color(1.0, 0.5, 0.1)
		smat.emission_energy_multiplier = 4.0
		sword.material_override = smat
		sword.position = Vector3(0.0, 1.4, 0.6)
		a.add_child(sword)
		var fl := OmniLight3D.new()
		fl.light_color = Color(1.0, 0.55, 0.2)
		fl.light_energy = 3.0
		fl.omni_range = 10.0
		fl.position = Vector3(0, 1.6, 0.6)
		a.add_child(fl)
		var spin: Tween = sword.create_tween().set_loops()
		spin.tween_property(sword, "rotation:y", TAU, 2.0).from(0.0)
	ch.hud.set_veil(0.55, 5.0)
