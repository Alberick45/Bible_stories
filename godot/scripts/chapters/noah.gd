extends RefCounted
## Noah (Genesis 6-9). You are Noah. The earth is full of people and violence; you build the Ark, five pairs of animals walk up its ramp,
## the waters rise over the villages and lift the Ark (the map floods too), it comes to rest on the mountains of Ararat, a dove brings an
## olive leaf, you come down to the plain, build an altar, and God sets a rainbow in the cloud.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Npc := preload("res://scripts/npc.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const World := preload("res://scripts/world.gd")

const PAIRS := ["elephant", "giraffe", "lion", "zebra", "horse"]
const SONS := ["abel", "builder", "nimrod", "eve", "eve", "eve"]
const MOUNT_R := 100.0
const MOUNT_H := 130.0
const MOUNT_BASE := -22.0
const ActionPlay := preload("res://scripts/action.gd")
const HAMMER := "Help Noah build: nail the planks of the ark!"

var ark: Node3D
var ramp: Node3D
var site: Vector3
var ramp_base: Vector3
var family: Array = []
var on_ark := false
var resting := false
var mdir := Vector3.FORWARD      # unit vector from the Ark's building site toward Ararat
var mount_c := Vector3.ZERO
var ledge := Vector3.ZERO        # where the Ark comes to rest on the mountain
var landing := Vector3.ZERO      # the plain at the mountain's foot where Noah comes down
var villages: Array = []
var _pairs: Array = []
var _water_tween: Tween
var _done := {}
var _taken: Array = []
var _deck_spot := Vector3(-9.5, 3.75, 0.0)
var _map_level := -99.0      # forces the first map repaint (adds Ararat)
var _dove: Node3D

func build(ch) -> void:
	ch.beats = ch.beats.duplicate()          # the player lends a hand with the building
	for i in ch.beats.size():
		if String(ch.beats[i].get("text", "")).contains("Make thee an ark"):
			ch.beats.insert(i + 1, {"type": "interactive", "action": "", "target": "marker", "count": 1, "instruction": HAMMER})
			break
	ch.set_weather("cloudy")
	site = Props.flat(_taken, 0.0, 38.0, 40.0, 30.0)
	# Ararat: a great snow-capped mountain off to one side of the view
	var f := Vector3(-sin(ch.player.yaw), 0, -cos(ch.player.yaw))
	mdir = f.rotated(Vector3.UP, -0.75).normalized()
	mount_c = Vector3(site.x + mdir.x * 175.0, MOUNT_BASE, site.z + mdir.z * 175.0)
	_build_mountain(ch)
	landing = Props.flat(_taken, site.x + mdir.x * 62.0, site.z + mdir.z * 62.0, 40.0, 10.0)
	_build_ark(ch)
	ramp_base = site + Vector3(0, 0, -10.5)
	ramp_base.y = Terrain.height(ramp_base.x, ramp_base.z)
	ark.scale = Vector3(1, 0.04, 1)   # the Ark is raised from the ground at "Make thee an ark"
	ark.visible = false
	# you are Noah; his three sons and their wives wait by the ramp
	for k in SONS.size():
		var fp := ramp_base + Vector3(2.5 + (k % 3) * 1.8, 0, -3.0 - (k / 3) * 1.8)
		fp.y = Terrain.height(fp.x, fp.z)
		var fm: Node3D = Npc.spawn(ch, "res://assets/characters/%s.fbx" % SONS[k], fp)
		fm.target = ch.player
		family.append(fm)
	# five pairs of animals, scattered where you have to look for them
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in PAIRS.size():
		var ang := i * TAU / PAIRS.size() + 0.5
		var c := Vector3(cos(ang) * rng.randf_range(26.0, 48.0), 0, sin(ang) * rng.randf_range(26.0, 48.0))
		var pair: Array = []
		for k in 2:
			var a := Fauna.create(PAIRS[i])
			var p := c + Vector3((k - 0.5) * 2.6, 0, 0)
			p.y = Terrain.height(p.x, p.z)
			if p.y < Terrain.WATER_LEVEL + 0.8 or Vector2(p.x - mount_c.x, p.z - mount_c.z).length() < MOUNT_R + 8.0:
				p = ch._land_point(20, 40)
			a.position = p
			ch.fauna_root.add_child(a)
			a.home = p
			a.radius = 3.0
			a.set_meta("pair", i)
			pair.append(a)
		_pairs.append(pair)
	# the earth before the flood: full of people and their villages (the water will take them)
	var perp := mdir.rotated(Vector3.UP, 1.5708)
	var avoid: Array = [Vector3.ZERO, site, landing, mount_c, mount_c + perp * 80.0, mount_c - perp * 80.0, mount_c - mdir * 80.0]
	villages = World.villages(ch, 9, 31, avoid, ["Men of the earth", "Violence", "Giants", "Cities of men", "Fields", "Valley", "Hills", "Flocks", "Wells"], 3, 62.0, 58.0)
	_crowds(ch)

func _build_mountain(ch) -> void:
	var segs := 64
	var rings := 30
	var noise := FastNoiseLite.new()
	noise.seed = 9
	noise.frequency = 0.02
	var grid: Array = []
	for r in rings + 1:
		var t := float(r) / rings
		var row: Array = []
		for s in segs:
			var a := s * TAU / segs
			var rad := MOUNT_R * pow(1.0 - t, 0.85)
			rad *= 1.0 + noise.get_noise_2d(cos(a) * 60.0 + t * 30.0, sin(a) * 60.0) * 0.32 * (1.0 - t * 0.6)
			var y := t * MOUNT_H + noise.get_noise_3d(cos(a) * 70.0, t * 90.0, sin(a) * 70.0) * 9.0 * (1.0 - t)
			row.append(Vector3(cos(a) * rad, y, sin(a) * rad))
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for r in rings:
		var t0 := float(r) / rings
		var col := _rock(t0)
		for s in segs:
			var a: Vector3 = grid[r][s]
			var b: Vector3 = grid[r][(s + 1) % segs]
			var c: Vector3 = grid[r + 1][s]
			var d: Vector3 = grid[r + 1][(s + 1) % segs]
			var shade := 0.9 + 0.12 * sin(s * 2.7 + r)
			st.set_color(col * shade)
			st.add_vertex(a)
			st.add_vertex(b)
			st.add_vertex(c)
			st.add_vertex(b)
			st.add_vertex(d)
			st.add_vertex(c)
	st.generate_normals()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	var body := StaticBody3D.new()
	body.position = mount_c
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	cs.shape = mesh.create_trimesh_shape()
	body.add_child(cs)
	ch.add_child(body)
	# the ledge where the Ark will come to rest, a little above the flood's reach
	var ly: float = site.y + 12.0
	var t_l: float = clampf((ly - MOUNT_BASE) / MOUNT_H, 0.12, 0.55)
	var rad_l: float = MOUNT_R * pow(1.0 - t_l, 0.85)
	ledge = Vector3(mount_c.x - mdir.x * (rad_l + 7.0), ly, mount_c.z - mdir.z * (rad_l + 7.0))     # an outcrop standing out from the slope
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 17.0
	cm.bottom_radius = 17.0
	cm.height = 4.0
	cm.radial_segments = 24
	disc.mesh = cm
	disc.material_override = Props.mat(Color("6d665a"), 1.0)
	var db := StaticBody3D.new()
	db.position = Vector3(ledge.x, ly - 2.0, ledge.z)
	db.add_child(disc)
	# a rocky buttress under the outcrop, down to the ground
	var drop: float = ly - 2.0 - MOUNT_BASE
	var bt := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 17.0
	bm.bottom_radius = 30.0
	bm.height = drop
	bm.radial_segments = 14
	bt.mesh = bm
	bt.position.y = -2.0 - drop * 0.5
	bt.material_override = Props.mat(Color("5f594f"), 1.0)
	db.add_child(bt)
	var dcs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 17.0
	cyl.height = 4.0
	dcs.shape = cyl
	db.add_child(dcs)
	ch.add_child(db)

func _rock(t: float) -> Color:
	if t < 0.14:
		return Color(0.33, 0.42, 0.25)
	if t < 0.5:
		return Color(0.44, 0.39, 0.33).lerp(Color(0.52, 0.5, 0.47), clampf((t - 0.14) / 0.36, 0.0, 1.0))
	if t < 0.68:
		return Color(0.55, 0.54, 0.52)
	return Color(0.95, 0.96, 1.0)

func _build_ark(ch) -> void:
	ark = Node3D.new()
	ark.position = site
	ch.add_child(ark)
	var wood := Color("9b7040")
	var hull := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.5
	cm.height = 3.0
	cm.radial_segments = 20
	cm.rings = 8
	hull.mesh = cm
	hull.rotation.z = PI / 2.0
	hull.scale = Vector3(5.0, 9.3, 11.0)
	hull.position.y = 1.6
	hull.material_override = Props.mat(wood.darkened(0.1), 0.9)
	ark.add_child(hull)
	for k in 4:
		Props.box(ark, Vector3(25.5 - k * 2.2, 0.12, 0.1), Vector3(0, 0.5 + k * 0.85, -5.5 + k * 0.5 + (0.6 if k == 3 else 0.0)), wood.darkened(0.45))
	Props.box(ark, Vector3(23.0, 0.3, 7.4), Vector3(0, 3.45, 0), wood.lightened(0.05))
	Props.box(ark, Vector3(15.0, 4.0, 5.0), Vector3(0, 5.6, 0), wood)
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(16.5, 2.2, 6.4)
	roof.mesh = pm
	roof.rotation.y = PI / 2.0
	roof.position = Vector3(0, 8.7, 0)
	roof.material_override = Props.mat(Color("7a5230"))
	ark.add_child(roof)
	Props.box(ark, Vector3(2.2, 2.6, 0.1), Vector3(0, 4.9, -2.55), Color("2a1a0c"))
	for i in 6:
		for s in [-1, 1]:
			Props.box(ark, Vector3(0.9, 0.7, 0.08), Vector3(-6.0 + i * 2.4, 6.4, 2.54 * s), Color("2a1a0c"))
	Props.solid(ark, Vector3(25.0, 3.2, 9.0), Vector3(0, 1.4, 0))
	ramp = Node3D.new()
	ramp.position = Vector3(0, 0, -10.0)
	ark.add_child(ramp)
	var plank := Props.box(ramp, Vector3(2.4, 0.2, 7.9), Vector3(0, 1.75, 3.3), wood.lightened(0.1))
	plank.rotation.x = deg_to_rad(-27.5)

func _fwd(ch) -> Vector3:
	return Vector3(-sin(ch.player.yaw), 0, -cos(ch.player.yaw))

func _act(ch, clip: String, secs: float) -> void:
	ch.player.force_anim(clip, 0.25)
	var tw: Tween = ch.create_tween()
	tw.tween_interval(secs)
	tw.tween_callback(ch.player.release_anim)

func map_peaks() -> Array:
	return [{"x": mount_c.x, "z": mount_c.z, "r": MOUNT_R * 0.8}]

func map_pins(_ch) -> Array:
	var out: Array = [
		{"pos": ark.position, "col": Color("c9985a"), "kind": "place", "label": "The Ark"},
		{"pos": mount_c, "col": Color("f2f4ff"), "kind": "place", "label": "Mount Ararat"},
	]
	out.append_array(villages)
	for f in family:
		if is_instance_valid(f) and f.visible:
			out.append({"pos": (f as Node3D).global_position, "col": Color("7fd0ff"), "kind": "person", "label": ""})
	return out

func _set_water(ch, y: float, secs: float) -> void:
	if _water_tween and _water_tween.is_valid():
		_water_tween.kill()
	_water_tween = ch.create_tween()
	_water_tween.tween_property(ch.water, "position:y", y, secs).set_trans(Tween.TRANS_SINE)

func process(ch, delta: float) -> void:
	if ark == null:
		return
	if not resting:
		var target_y: float = maxf(site.y, ch.water.position.y - 1.3)
		ark.position.y = lerpf(ark.position.y, target_y, clampf(delta * 2.0, 0.0, 1.0))
	if on_ark:
		ch.player.global_position = ark.to_global(_deck_spot)
		ch.player.velocity = Vector3.ZERO
	# the map shows the flood as it rises and falls
	if absf(ch.water.position.y - _map_level) > 1.8:
		_map_level = ch.water.position.y
		ch.refresh_map_water(_map_level)

func on_discovered(ch, a: Node3D) -> void:
	# one animal found = the pair walks up the ramp into the Ark
	var idx: int = a.get_meta("pair", -1)
	for o in ch.fauna_root.get_children():
		if o.get_meta("pair", -2) == idx:
			o.discovered = true
			if o.beacon:
				o.beacon.queue_free()
				o.beacon = null
			o.march(ramp_base)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		if String(b.get("instruction", "")) == HAMMER:
			var stood: Vector3 = ch.player.global_position
			ActionPlay.take_over(ch, "hammer", Vector3(stood.x, Terrain.height(stood.x, stood.z - 2.0), stood.z - 2.0))
		return
	var t: String = b["text"]
	if t.contains("Make thee an ark") and not _done.has("ark"):
		_done["ark"] = true
		ark.visible = true
		Sfx.play_chime(ch)
		ch.create_tween().tween_property(ark, "scale", Vector3.ONE, 9.0).set_trans(Tween.TRANS_SINE)
		_act(ch, "talk", 3.0)
	elif t.contains("Thus did Noah") and not _done.has("did"):
		_done["did"] = true
		_act(ch, "wave", 2.5)
		for f in family:
			f.gesture("wave")
	elif t.contains("Noah went in") and not _done.has("in"):
		_done["in"] = true
		_board(ch)
	elif t.contains("shut him in") and not _done.has("shut"):
		_done["shut"] = true
		ch.create_tween().tween_property(ramp, "scale", Vector3(1, 0.001, 1), 1.5)
	elif t.contains("windows of heaven"):
		ch.set_weather("storm")
		_set_water(ch, site.y + 5.0, 28.0)
	elif t.contains("forty days and forty nights"):
		_set_water(ch, site.y + 11.0, 28.0)
	elif t.contains("bare up the ark"):
		_set_water(ch, site.y + 16.0, 30.0)
	elif t.contains("God remembered Noah"):
		ch.set_weather("rain")
	elif t.contains("rain from heaven was restrained"):
		ch.set_weather("cloudy")
		_set_water(ch, site.y + 9.0, 35.0)
	elif t.contains("Ararat") and not _done.has("rest"):
		_done["rest"] = true
		_rest(ch)
	elif t.contains("sent forth a dove") and not _done.has("dove"):
		_done["dove"] = true
		_dove_out(ch)
	elif t.contains("olive leaf") and not _done.has("leaf"):
		_done["leaf"] = true
		ch.set_weather("clear")
		_dove_back(ch)
	elif t.contains("Noah went forth") and not _done.has("out"):
		_done["out"] = true
		_disembark(ch)
	elif t.contains("builded an altar") and not _done.has("altar"):
		_done["altar"] = true
		_altar(ch)
	elif t.contains("set my bow in the cloud") and not _done.has("bow"):
		_done["bow"] = true
		ch.set_weather("clear")
		_rainbow(ch)

func _board(ch) -> void:
	await ch.hud.fade_out(0.7).finished
	on_ark = true
	ch.player.water = null
	for f in family:      # his family goes up the ramp with him
		f.visible = false
	ch.player.set_zoom(14.0)
	ch.player.pitch = 0.42
	ch.hud.fade_in(0.9)

## "The ark rested upon the mountains of Ararat": the Ark has drifted to the mountain and settles on a ledge above the falling water.
func _rest(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	resting = true
	var tang := Vector3(-mdir.z, 0, mdir.x)
	ark.position = ledge
	ark.rotation = Vector3(0.0, atan2(-tang.z, tang.x), 0.035)
	_set_water(ch, ledge.y - 9.0, 25.0)
	var out_dir := -mdir
	ch.player.yaw = atan2(-out_dir.x, -out_dir.z)
	ch.player.pitch = 0.3
	ch.set_weather("cloudy")
	ch.hud.fade_in(1.0)
	Sfx.play_chime(ch)

## The dove: a big white bird that circles the Ark, then flies out over the drying land until it is a speck.
func _dove_out(ch) -> void:
	_set_water(ch, Terrain.WATER_LEVEL + 1.5, 50.0)
	_dove = Fauna.create("dove")
	_dove.scripted = true
	_dove.scale = Vector3.ONE * 7.0
	ch.add_child(_dove)
	var p0: Vector3 = ark.to_global(_deck_spot + Vector3(2.0, 2.0, 0.0))
	_dove.global_position = p0
	var away := -mdir
	var tang := Vector3(-mdir.z, 0, mdir.x)
	ch.player.yaw = atan2(-away.x, -away.z)
	ch.player.pitch = 0.18
	var c := p0 + away * 14.0
	var pts: Array = [p0, c + tang * 9.0 + Vector3(0, 6, 0), c + away * 9.0 + Vector3(0, 8, 0), c - tang * 9.0 + Vector3(0, 6, 0), c - away * 3.0 + Vector3(0, 5, 0),
		c + tang * 8.0 + Vector3(0, 7, 0), c + away * 50.0 + Vector3(0, 12, 0), c + away * 110.0 + tang * 20.0 + Vector3(0, 10, 0), c + away * 190.0 + Vector3(0, 6, 0)]
	var tw := Props.fly_path(_dove, pts, 26.0)
	tw.tween_callback(func(): _dove.visible = false)

## She comes back to the Ark in the evening with an olive leaf in her mouth.
func _dove_back(ch) -> void:
	if _dove == null:
		return
	_dove.visible = true
	var target: Vector3 = ch.player.global_position + Vector3(0, 2.6, 0) + _fwd(ch).rotated(Vector3.UP, 1.2) * 2.4
	var away := -mdir
	var p0: Vector3 = ark.to_global(_deck_spot) + Vector3(0, 9, 0) + away * 120.0
	_dove.global_position = p0
	var pts: Array = [p0, p0 - away * 50.0 + Vector3(0, 4, 0), target + away * 20.0 + Vector3(0, 2, 0), target]
	var tw := Props.fly_path(_dove, pts, 9.0)
	tw.tween_callback(func():
		_olive(_dove)
		Props.bubble(_dove, "An olive leaf", 5.0, 1.4)
		Sfx.play_chime(ch))
	ch.player.yaw = atan2(-away.x, -away.z)

func _olive(dove: Node3D) -> void:
	var branch := Node3D.new()
	branch.position = Vector3(0, -0.04, 0.55)
	dove.add_child(branch)
	var stem := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.01
	cm.bottom_radius = 0.015
	cm.height = 0.45
	stem.mesh = cm
	stem.rotation.x = PI / 2.0
	stem.material_override = Props.mat(Color("5a4026"))
	branch.add_child(stem)
	for k in 5:
		var leaf := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.06
		sm.height = 0.1
		leaf.mesh = sm
		leaf.scale = Vector3(1.0, 0.3, 2.2)
		leaf.position = Vector3((k % 2 - 0.5) * 0.12, 0.0, 0.2 - k * 0.08)
		leaf.material_override = Props.mat(Color("8fb43a"), 0.5, 0.8)
		branch.add_child(leaf)

func _disembark(ch) -> void:
	await ch.hud.fade_out(0.8).finished
	on_ark = false
	_set_water(ch, Terrain.WATER_LEVEL, 0.1)
	ch.water.position.y = Terrain.WATER_LEVEL
	ch.refresh_map_water(Terrain.WATER_LEVEL)
	_map_level = Terrain.WATER_LEVEL
	ch.player.set_zoom(9.0)
	ch.player.pitch = 0.3
	var to_ark: Vector3 = ledge - landing
	ch.player.yaw = atan2(-to_ark.x, -to_ark.z)      # looking up at the Ark on the mountain
	var p := landing + Vector3(0, 0.6, 0)
	ch.player.global_position = p
	ch.player.velocity = Vector3.ZERO
	ch.player.water = ch.water
	ramp.scale = Vector3.ONE
	for k in family.size():
		var f: Node3D = family[k]
		var fp := landing + Vector3(2.5 + (k % 3) * 1.8, 0, 3.0 + (k / 3) * 1.8)
		fp.y = Terrain.height(fp.x, fp.z)
		f.global_position = fp
		f.visible = true
		f.gesture("wave")
	# the animals come out of the Ark two by two
	for i in _pairs.size():
		for k in 2:
			var a: Node3D = _pairs[i][k]
			var ap := landing + Vector3(cos(i * 1.3) * 10.0 + (k - 0.5) * 2.5, 0, sin(i * 1.3) * 10.0 - 4.0)
			ap.y = Terrain.height(ap.x, ap.z)
			a.marching = false
			a.set_process(true)
			a.visible = true
			a.scale = Vector3.ONE * 0.01
			a.global_position = ap
			a.home = ap
			a.radius = 6.0
			ch.create_tween().tween_property(a, "scale", Vector3.ONE, 1.4).set_trans(Tween.TRANS_BACK)
	ch.hud.fade_in(0.9)
	Sfx.play_chime(ch)

func _altar(ch) -> void:
	var p := landing + Vector3(-9.0, 0, 6.0)
	p.y = Terrain.height(p.x, p.z)
	var altar := Props.stone_altar(ch, p, 0.9)
	altar.scale = Vector3.ONE * 0.01
	ch.create_tween().tween_property(altar, "scale", Vector3.ONE * 0.9, 1.5).set_trans(Tween.TRANS_BACK)
	Props.fire(ch, p + Vector3(0, 1.6, 0), 1.0, 2.5)
	_act(ch, "pray", 4.0)

func _rainbow(ch) -> void:
	var dir := (-mdir).rotated(Vector3.UP, 0.45)       # over the open plain, away from the mountain
	ch.player.yaw = atan2(-dir.x, -dir.z)
	ch.player.pitch = 0.12
	var center: Vector3 = ch.player.global_position + dir * 300.0
	center.y = -10.0
	var rb := Node3D.new()
	rb.position = center
	rb.rotation.y = atan2(dir.x, dir.z)
	ch.add_child(rb)
	var cols := [Color("e8312a"), Color("f28c1c"), Color("f5d92a"), Color("3fb44a"), Color("2a9ae0"), Color("3a4fd0"), Color("8a3fc0")]
	var mats: Array = []
	for i in cols.size():
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		var r := 110.0 - i * 3.6
		tm.inner_radius = r - 1.8
		tm.outer_radius = r + 1.8
		tm.rings = 64
		tm.ring_segments = 4
		ring.mesh = tm
		ring.rotation.x = PI / 2.0
		ring.scale = Vector3(1.0, 0.02, 1.0)
		var m := Props.mat(cols[i], 1.0, 1.4, 0.0)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.disable_fog = true
		ring.material_override = m
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rb.add_child(ring)
		mats.append(m)
	var tw: Tween = ch.create_tween().set_parallel(true)
	for m in mats:
		tw.tween_property(m, "albedo_color:a", 0.6, 6.0)
	Sfx.play_chime(ch)

## The people of the land: more than the few who speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, site, 70, 30.0, 14.0, 73)
