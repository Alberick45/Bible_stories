extends RefCounted
## Babel (Genesis 11): the builders of Shinar raise a city and a brick tower; the Lord confounds their language and scatters them.
## The tower has a real ramp you can walk up. After the scattering its top three tiers collapse and the rest stands as ruins you can explore.

const Terrain := preload("res://scripts/terrain.gd")
const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Npc := preload("res://scripts/npc.gd")
const Sfx := preload("res://scripts/sfx.gd")
const City := preload("res://scripts/city.gd")
const World := preload("res://scripts/world.gd")

const MODELS := ["builder", "abel", "cain", "builder", "abel", "cain"]
const TONGUES := ["Δόξα τῷ Θεῷ!", "Quid agis?", "Baga bo pi do!", "Ka-ra mi sho!", "Hodie... gar na?", "Ulu bem tak!"]
const TIERS := 7
const TIER_H := 6.0
const BASE_W := 34.0
const SHRINK := 4.4

var tower: Vector3
var nimrod: Node3D
var builders: Array = []
var scatter_spots: Array = []
var tiers: Array = []
var villages: Array = []
var _taken: Array = []
var _done := {}
var _ruined := false

func build(ch) -> void:
	tower = Props.flat(_taken, 0.0, 62.0, 40.0, 40.0, false)
	_build_tower(ch)
	_build_town(ch)
	# builders work around the foot of the tower
	for i in MODELS.size():
		var p := tower + Vector3((i - 2.5) * 6.0, 0, -52.0 + (i % 2) * 5.0)
		p.y = Terrain.height(p.x, p.z)
		var n := Npc.spawn(ch, "res://assets/characters/%s.fbx" % MODELS[i], p)
		n.target = ch.player
		builders.append(n)
	nimrod = Npc.spawn(ch, "res://assets/characters/nimrod.fbx", tower + Vector3(0, 0, -58.0))
	nimrod.position.y = Terrain.height(nimrod.position.x, nimrod.position.z)
	nimrod.target = ch.player
	# where three of the builders end up after the scattering: the goal ("approach 3 builders")
	var pts: Array = []
	for i in 3:
		var p := tower + Vector3(cos(i * 2.3 + 0.4) * 24.0, 0, -sin(i * 2.3 + 0.4) * 10.0 - 50.0 - i * 4.0)
		p.y = Terrain.height(p.x, p.z)
		pts.append(p)
	scatter_spots = pts
	ch.goal_override = {"points": pts, "kind": "none"}
	# far villages of the same plain: the earth is already full of people
	var avoid: Array = [Vector3.ZERO, tower]
	villages = World.villages(ch, 8, 11, avoid, ["Erech", "Accad", "Calneh", "Nineveh", "Rehoboth", "Calah", "Resen", "Ur"], 2, 75.0, 60.0)
	_crowds(ch)

func _build_tower(ch) -> void:
	var root := Node3D.new()
	root.position = tower
	ch.add_child(root)
	var brick := Color("b5744a")
	var w := BASE_W
	var y := 0.0
	for i in TIERS:
		var tier := Node3D.new()
		root.add_child(tier)
		var c := brick.darkened(i * 0.04).lerp(Color("c98a5a"), 0.15 * (i % 2))
		Props.box(tier, Vector3(w, TIER_H, w), Vector3(0, y + TIER_H * 0.5, 0), c)
		Props.solid(tier, Vector3(w, TIER_H, w), Vector3(0, y + TIER_H * 0.5, 0))
		for k in 2:
			Props.box(tier, Vector3(w + 0.1, 0.14, w + 0.1), Vector3(0, y + 1.8 + k * 2.2, 0), c.darkened(0.3))
		tiers.append(tier)
		y += TIER_H
		w -= SHRINK
	# the ramp: up the front face to the top of the fourth tier (24 m), gentle enough to walk
	var top_y := TIER_H * 4.0
	var face_z := -(BASE_W - SHRINK * 3.0) * 0.5
	var ang := deg_to_rad(33.0)
	var length := top_y / sin(ang)
	var z_start := face_z - top_y / tan(ang)
	var centre_z := (z_start + face_z) * 0.5
	var thick := 0.7
	var n_up := Vector3(0, cos(ang), -sin(ang))
	var c0 := Vector3(0, top_y * 0.5, centre_z) - n_up * (thick * 0.5)
	var ramp_root := Node3D.new()
	ramp_root.position = c0
	ramp_root.rotation.x = -ang
	root.add_child(ramp_root)
	Props.box(ramp_root, Vector3(5.2, thick, length), Vector3.ZERO, Color("9a6a42"))
	Props.solid(ramp_root, Vector3(5.2, thick, length), Vector3.ZERO)
	for s in [-1, 1]:      # rails
		Props.box(ramp_root, Vector3(0.14, 1.0, length), Vector3(2.5 * s, 0.85, 0), Color("6b5238"))
	# trestles holding the ramp up
	var s := 6.0
	while s < length:
		var ty := s * sin(ang)
		var tz := z_start + s * cos(ang)
		for x in [-2.3, 2.3]:
			Props.box(root, Vector3(0.45, ty - 0.2, 0.45), Vector3(x, (ty - 0.2) * 0.5, tz), Color("6b5238"))
		s += 6.5
	# scaffolding and a crane at the unfinished top
	Props.box(root, Vector3(0.5, 9.0, 0.5), Vector3(0, 46.5, 0), Color("6b5238"))
	Props.box(root, Vector3(9.0, 0.4, 0.4), Vector3(3.0, 51.0, 0), Color("6b5238"))
	# stacks of unused bricks
	for st in 5:
		var bx := tower.x - 14.0 + st * 7.0
		for k in 12:
			Props.box(ch, Vector3(1.2, 0.5, 0.6), Vector3(bx + (k % 4) * 1.3 - 2.0, Terrain.height(bx, tower.z - 60.0) + 0.25 + (k / 4) * 0.5, tower.z - 60.0 + (k % 2) * 0.7), brick.darkened(0.1 + (k % 3) * 0.05), k * 0.2)

## The city of Shinar round the tower: streets of mud-brick houses, a plaza with a well, market stalls.
func _build_town(ch) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in 14:
		var a := k * TAU / 14.0 + 0.2
		var r := 52.0 + (k % 3) * 9.0
		var p := tower + Vector3(cos(a) * r, 0, sin(a) * r)
		if Vector2(p.x - tower.x, p.z - (tower.z - 55.0)).length() < 22.0:
			continue      # keep the builders' yard in front of the tower open
		p.y = Terrain.height(p.x, p.z)
		City.house(ch, p, atan2(-cos(a), -sin(a)), k)
	var wall := Node3D.new()          # "let us build us a city and a tower": the city has its wall
	wall.position = Vector3(tower.x, 0, tower.z)
	ch.add_child(wall)
	preload("res://scripts/walls.gd").ring(wall, Vector3.ZERO, 76.0, 6.0, Color("b07a52"), 4, true, [[Vector3.ZERO, 9.0], [tower + Vector3(0, 0, -55.0), 24.0]])
	preload("res://scripts/walls.gd").ring(wall, Vector3.ZERO, 86.0, 3.8, Color("9a6844"), 4, true, [[Vector3.ZERO, 9.0], [tower + Vector3(0, 0, -55.0), 24.0]])
	for i in 3:
		var a2 := 0.9 + i * 2.1
		var sp := tower + Vector3(cos(a2) * 44.0, 0, sin(a2) * 44.0)
		if Vector2(sp.x - tower.x, sp.z - (tower.z - 55.0)).length() < 18.0:
			continue
		City.stall(ch, sp, -a2 + PI * 0.5, [Color("b8402e"), Color("2e6ab8"), Color("d6a52a")][i])

func map_pins(_ch) -> Array:
	var out: Array = [{"pos": tower, "col": Color("c9854f"), "kind": "place", "label": "Ruins of Babel" if _ruined else "Tower of Babel"}]
	out.append_array(villages)
	for b in builders:
		if is_instance_valid(b):
			out.append({"pos": (b as Node3D).global_position, "col": Color("7fd0ff"), "kind": "person", "label": ""})
	return out

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	var t: String = b["text"]
	if t.contains("one language"):
		for k in builders.size():
			var n: Node3D = builders[k]
			n.gesture("talk")
		Props.bubble(nimrod, "One tongue, one purpose!", 4.0, 2.4)
	elif t.contains("Go to, let us build") and not _done.has("go"):
		_done["go"] = true
		nimrod.gesture("talk")
	elif t.contains("brick for stone"):
		builders[0].gesture("wave")
	elif t.contains("Lord came down") and not _done.has("down"):
		_done["down"] = true
		_presence(ch)
	elif t.contains("let us go down, and there confound") and not _done.has("cf"):
		_done["cf"] = true
		ch.set_weather("storm")
	elif b.get("character", "") == "Worker":
		# a builder suddenly speaks a language none of the others understand
		var k: int = int(_done.get("w", 0))
		_done["w"] = k + 1
		var who: Node3D = builders[k % builders.size()]
		Props.bubble(who, t, 4.5)
		who.gesture("talk")
		var other: Node3D = builders[(k + 1) % builders.size()]
		Props.bubble(other, "?", 3.0)
		other.gesture("angry")
	elif t.contains("did confound the language") and not _done.has("babble"):
		_done["babble"] = true
		for k in builders.size():
			Props.bubble(builders[k], TONGUES[k % TONGUES.size()], 3.5)
			builders[k].gesture("angry")
	elif t.contains("scattered them abroad") and not _done.has("scatter"):
		_done["scatter"] = true
		_scatter(ch)
		_ruin(ch)

func _presence(ch) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.92, 0.75)
	l.light_energy = 0.0
	l.omni_range = 70.0
	l.position = tower + Vector3(0, 70, -10)
	ch.add_child(l)
	var tw: Tween = ch.create_tween()
	tw.tween_property(l, "light_energy", 6.0, 3.0)
	tw.tween_interval(4.0)
	tw.tween_property(l, "light_energy", 0.0, 3.0)
	tw.tween_callback(l.queue_free)
	Sfx.play_chime(ch)

func _scatter(ch) -> void:
	ch.set_weather("cloudy")
	for k in builders.size():
		var n: Node3D = builders[k]
		var dest: Vector3
		if k < 3:
			dest = scatter_spots[k]            # these three stay close: they are the goal
		else:
			var a := k * 1.9 + 0.6
			dest = tower + Vector3(cos(a) * 110.0, 0, sin(a) * 90.0 - 40.0)
			dest.y = Terrain.height(dest.x, dest.z)
		n.walk_to(dest, 2.6)
		n.target = null
	nimrod.walk_to(tower + Vector3(60, 0, -90), 2.4)

## "They left off to build the city": the top of the tower falls in and the rest is left as ruins (still climbable by the ramp).
func _ruin(ch) -> void:
	_ruined = true
	for i in range(4, TIERS):
		var tier: Node3D = tiers[i]
		var tw: Tween = ch.create_tween().set_parallel(true)
		tw.tween_property(tier, "position:y", -(i - 3) * 2.0 - 6.0, 3.0 + i * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(tier, "rotation:z", (0.18 if i % 2 == 0 else -0.14), 3.0 + i * 0.4)
		var gone: Tween = ch.create_tween()
		gone.tween_interval(4.0 + i * 0.4)
		gone.tween_callback(tier.queue_free)
	# rubble: fallen brick and broken wall on the ground and on the surviving platform
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var shade := [Color("b5744a"), Color("a4653f"), Color("c98a5a"), Color("8f5a38")]
	var plat_y := TIER_H * 4.0
	var plat_half := (BASE_W - SHRINK * 3.0) * 0.5 - 1.0
	for k in 90:
		var on_top := k < 36
		var size := Vector3(rng.randf_range(0.8, 3.2), rng.randf_range(0.5, 2.0), rng.randf_range(0.8, 3.0))
		var pos: Vector3
		if on_top:
			pos = tower + Vector3(rng.randf_range(-plat_half, plat_half), plat_y + size.y * 0.5, rng.randf_range(-plat_half, plat_half))
		else:
			var a := rng.randf() * TAU
			var r := rng.randf_range(18.0, 46.0)
			pos = tower + Vector3(cos(a) * r, 0, sin(a) * r)
			pos.y = Terrain.height(pos.x, pos.z) + size.y * 0.35
		var piece := Props.box(ch, size, pos, shade[k % shade.size()], rng.randf() * TAU)
		piece.scale = Vector3.ONE * 0.01
		var pop: Tween = ch.create_tween()
		pop.tween_interval(3.0 + rng.randf() * 3.0)
		pop.tween_callback(piece.set_scale.bind(Vector3.ONE))
		if size.x > 1.8 and size.z > 1.6:
			Props.solid(ch, size, pos)
	var sign := Label3D.new()
	sign.text = "Babel\n(confusion)"
	sign.font_size = 64
	sign.pixel_size = 0.012
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.position = tower + Vector3(0, plat_y + 8.0, -plat_half)
	sign.modulate = Color(1.0, 0.88, 0.7)
	sign.outline_modulate = Color(0.2, 0.1, 0.0)
	sign.outline_size = 12
	ch.add_child(sign)

## One of the three builders you were sent to meet: they speak in a tongue nobody understands.
func on_marker(ch, idx: int) -> void:
	if idx < builders.size():
		var who: Node3D = builders[idx]
		who.target = ch.player
		Props.bubble(who, TONGUES[(idx + 2) % TONGUES.size()], 4.5)
		who.gesture("talk")

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, tower, 230, 58.0, 16.0, 11)
