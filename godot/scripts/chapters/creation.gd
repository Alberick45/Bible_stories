extends RefCounted
## Genesis 1: starts in darkness over the waters; each day of creation transforms the world as the narration reaches it.

const Terrain := preload("res://scripts/terrain.gd")
const Sfx := preload("res://scripts/sfx.gd")

var _target_theme: Dictionary
var _started := {}
var _adam_scale := Vector3.ONE

func _black() -> Dictionary:
	return {
		"top": Color("000000"), "horizon": Color("010103"), "brightness": 1.0,
		"amb_col": Color("2a3550"), "amb_e": 0.05, "sun_e": 0.0, "sun_col": Color("fff0d2"),
		"fog_col": Color("000000"), "fog_d": 0.004, "stars": 0.0, "moon": 0.0, "clouds": 0.0, "sun_vis": 0.0,
	}

func build(ch) -> void:
	_target_theme = ch.atmo.duplicate()
	ch.sky.enabled = false  # the day/night + weather system switches on at Day Four
	ch.apply_atmo(_black())
	# Genesis 1: no human exists until Day Six. Adam is "formed" later; until then the camera just watches the waters.
	_adam_scale = ch.player.model.scale
	ch.player.model.visible = false
	ch.lake.visible = false
	ch.player.water = null  # nothing to swim in until the waters are gathered (Day Three)
	ch.ground_mi.visible = false
	ch.water.position.y = 1.3
	ch.trees_root.visible = false
	ch.fauna_root.visible = false
	_air(ch, false)          # no dust and no butterflies before there is anything alive
	if ch.grass_mi:
		ch.grass_mi.visible = false
		ch.grass_mat.set_shader_parameter("grow", 0.0)
	if ch.flowers_mi:
		ch.flowers_mi.visible = false
	for t in ch.trees_root.get_children():
		t.scale = Vector3.ONE * 0.001
	for a in ch.fauna_root.get_children():
		a.scale = Vector3.ONE * 0.001

func _air(ch: Node, on: bool) -> void:
	for c: Node in ch.player.get_children():
		if c.is_in_group("air_life"):
			(c as Node3D).visible = on

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"].to_lower()
	if t.contains("let there be light") and not _started.has("d1"):
		_started["d1"] = true
		ch.hud.show_day("DAY ONE", "Let there be light")
		ch.tween_atmo({"top": Color("22304a"), "horizon": Color("3a4c68"), "amb_e": 0.5, "amb_col": Color("7d93b8"),
			"sun_e": 0.35, "fog_col": Color("3a4c68"), "fog_d": 0.0045, "sun_vis": 0.2}, 5.0)
	elif t.contains("divided the light") and not _started.has("d1b"):
		_started["d1b"] = true
		ch.tween_atmo({"sun_e": 0.6, "amb_e": 0.55}, 4.0)
	elif t.contains("firmament") and not _started.has("d2"):
		_started["d2"] = true
		ch.hud.show_day("DAY TWO", "The firmament divides the waters")
		ch.tween_atmo({"top": Color("446c9a"), "horizon": Color("86a6c0"), "amb_e": 0.65, "sun_e": 0.8,
			"fog_col": Color("86a6c0"), "fog_d": 0.0035, "clouds": 0.35, "sun_vis": 0.6}, 5.0)
	elif t.contains("gathered together unto one place") and not _started.has("d3"):
		_started["d3"] = true
		ch.hud.show_day("DAY THREE", "Dry land, grass and trees")
		ch.ground_mi.visible = true
		var wt: Tween = ch.create_tween()
		wt.tween_property(ch.water, "position:y", Terrain.WATER_LEVEL, 9.0).set_trans(Tween.TRANS_SINE)
		ch.tween_atmo({"top": Color("4777b4"), "horizon": Color("a1bdd4"), "amb_e": 0.7, "sun_e": 1.1, "fog_col": Color("a1bdd4"),
			"clouds": 0.5, "sun_vis": 0.9}, 8.0)
		_grow_land(ch)
	elif t.contains("two great lights") and not _started.has("d4"):
		_started["d4"] = true
		ch.hud.show_day("DAY FOUR", "The sun, the moon and the stars")
		ch.hud.set_time_text("Auto")
		ch.player.water = ch.water
		ch.tween_atmo(ch.sky.compute(), 6.0)  # glide to the live morning sky, then hand over to the cycle
		var hand: Tween = ch.create_tween()
		hand.tween_interval(6.2)
		hand.tween_callback(func(): ch.sky.enabled = true)
	elif t.contains("moving creature") and not _started.has("d5"):
		_started["d5"] = true
		ch.hud.show_day("DAY FIVE", "Fish of the sea, and birds of the air")
		ch.lake.visible = true
		ch.fauna_root.visible = true
		_air(ch, true)
		for a in ch.fauna_root.get_children():
			a.visible = a.is_bird
		_grow(ch, ch.fauna_root.get_children().filter(func(a): return a.is_bird), 3.0)
	elif t.contains("beast of the earth") and not _started.has("d6"):
		_started["d6"] = true
		ch.hud.show_day("DAY SIX", "Beasts of the earth, and man")
		_grow(ch, ch.fauna_root.get_children().filter(func(a): return not a.is_bird), 3.5)
	elif t.contains("formed man") and not _started.has("man"):
		_started["man"] = true
		_form_adam(ch)
	elif t.contains("seventh day") and not _started.has("d7"):
		_started["d7"] = true
		ch.hud.show_day("DAY SEVEN", "God rested")

## "The LORD God formed man of the dust of the ground": a pillar of light and Adam rises into being.
func _form_adam(ch) -> void:
	var m: Node3D = ch.player.model
	m.visible = true
	m.scale = _adam_scale * 0.02
	var beam := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.1
	cyl.bottom_radius = 1.1
	cyl.height = 60.0
	beam.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.92, 0.65, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.material_override = mat
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.position = ch.player.global_position + Vector3(0, 30, 0)
	ch.add_child(beam)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.9, 0.6)
	light.light_energy = 6.0
	light.omni_range = 18.0
	light.position = ch.player.global_position + Vector3(0, 1.5, 0)
	ch.add_child(light)
	var tw: Tween = ch.create_tween().set_parallel(true)
	tw.tween_property(m, "scale", _adam_scale, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 5.0)
	tw.tween_property(light, "light_energy", 0.0, 5.0)
	tw.chain().tween_callback(func():
		beam.queue_free()
		light.queue_free())
	Sfx.play_chime(ch)

func _grow_land(ch) -> void:
	ch.trees_root.visible = true
	_grow(ch, ch.trees_root.get_children(), 8.0)
	if ch.grass_mi:
		ch.grass_mi.visible = true
		var gt: Tween = ch.create_tween()
		gt.tween_method(func(v: float): ch.grass_mat.set_shader_parameter("grow", v), 0.0, 1.0, 9.0).set_trans(Tween.TRANS_SINE)
	if ch.flowers_mi:
		ch.flowers_mi.visible = true

func _grow(ch, nodes: Array, secs: float) -> void:
	for n in nodes:
		n.visible = true
	var tw: Tween = ch.create_tween()
	tw.tween_method(func(v: float):
		for n in nodes:
			if is_instance_valid(n):
				n.scale = Vector3.ONE * max(0.001, v), 0.0, 1.0, secs).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

