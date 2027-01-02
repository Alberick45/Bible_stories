extends RefCounted
## The shared scene toolkit for the later books. A chapter file describes its set in a dictionary and forwards its hooks here:
##   places: {key: [kind, x, z, {opts}]}      set pieces (see _piece)
##   cast:   {key: [place, model, "hex", {opts}]}   people; opts: off [x,z], size, name, crown, spear, hidden, follow
##   beasts: {key: [species, place, {opts}]}
##   crowds: [[place, how_many, radius, hole]]
##   start:  [place, x, z]                    where the player begins (offset from the place)
##   goals:  one entry for each interactive beat, in order: {"to": place} | {"who": cast} | {"visit": [places]} |
##           {"get": [place, n, item, radius]} | {"ring": [place, n, radius]}; with "off": [x,z], "do": [actions], "each": [actions]
##   cues:   {"<verse ref of the beat>": [actions]}; an action is [verb, args...] (see _act)

const Props := preload("res://scripts/props.gd")
const GreatFish := preload("res://scripts/great_fish.gd")
const Kit := preload("res://scripts/kit.gd")
const City := preload("res://scripts/city.gd")
const Egypt := preload("res://scripts/egypt.gd")
const Exodus := preload("res://scripts/exodus.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Paradise := preload("res://scripts/paradise.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Sfx := preload("res://scripts/sfx.gd")
const ActionPlay := preload("res://scripts/action.gd")
const Walls := preload("res://scripts/walls.gd")
const Roads := preload("res://scripts/roads.gd")
const Bake := preload("res://scripts/bake.gd")
const Royal := preload("res://scripts/royal.gd")

var spec: Dictionary = {}
var places: Dictionary = {}          # key -> Node3D (its position is the place)
var cast: Dictionary = {}            # key -> person or beast
var _taken: Array = []
var _goal := -1
var _items: Array = []               # things to gather, by marker index
var _left := 0
var _ch: Node
var _crowds: Array = []          # the multitudes in this scene
var _march: Tween = null          # the escort, while it is walking the player somewhere

func build(ch: Node, scene: Dictionary) -> void:
	_ch = ch
	spec = scene
	var all: Dictionary = spec.get("places", {})
	for key: String in all:
		var p: Array = all[key]
		var opts: Dictionary = p[3] if p.size() > 3 else {}
		var at := Props.flat(_taken, float(p[1]), float(p[2]), 30.0, float(opts.get("gap", 14.0)))
		if String(p[0]) == "den":          # it must sit exactly over the hole in the ground (data/pits.json)
			at = Kit.ground(Vector3(float(p[1]), 0, float(p[2])))
		if String(p[0]) == "ship" or String(p[0]) == "fish" or String(p[0]) == "sea" or String(p[0]) == "calm":          # afloat, exactly where the scene says
			at = Vector3(float(p[1]), Kit.Terrain.WATER_LEVEL, float(p[2]))
		if String(p[0]) == "belly":          # the fish is in the sea: its floor rides just above the water
			at = Vector3(float(p[1]), Kit.Terrain.WATER_LEVEL + 0.8, float(p[2]))
		if String(p[0]) == "mark" or String(p[0]) == "seal" or String(p[0]) == "star" or String(p[0]) == "stable" or String(p[0]) == "goldstreet" or String(p[0]) == "newcity":          # exactly where the scene says, on the ground
			at = Kit.ground(Vector3(float(p[1]), 0, float(p[2])))
		var node := Node3D.new()
		node.position = at
		ch.add_child(node)
		_piece(node, String(p[0]), opts)
		node.visible = not bool(opts.get("hidden", false))
		places[key] = node
	var people: Dictionary = spec.get("cast", {})
	for key: String in people:
		cast[key] = _person(people[key])
	var beasts: Dictionary = spec.get("beasts", {})
	for key: String in beasts:
		cast[key] = _beast(beasts[key])
	for c: Array in spec.get("crowds", []):
		_crowds.append(Multitude.spawn(ch, at_place(String(c[0])), int(c[1]), float(c[2]), float(c[3]) if c.size() > 3 else 0.0, 7 + int(c[1])))
	var s: Array = spec.get("start", [])
	if not s.is_empty():
		var from := at_place(String(s[0])) + Vector3(float(s[1]), 0, float(s[2]))
		ch.player.global_position = Kit.ground(from) + Vector3(0, 0.4, 0)
		ch.player.yaw = Kit.yaw_to(from, at_place(String(s[0])))
		_air(not _enclosed(String(s[0])))
	_clear_trees()
	_wall_in()
	_roads()
	_plant_heaven()

## Walls round the towns, villages and royal houses, opening wherever they would run over anything else in the scene.
const WALLED := {"village": [23.0, 2.4, false], "town": [25.0, 5.5, true], "hall": [13.0, 4.0, false], "temple": [16.0, 4.0, false]}

func _wall_in() -> void:
	if bool(_ch.theme.get("heaven", false)):
		return
	var all: Dictionary = spec.get("places", {})
	for key: String in all:
		var kind := String(all[key][0])
		if not WALLED.has(kind) or not (places[key] as Node3D).visible:
			continue
		var w: Array = WALLED[kind]
		var skip: Array = [[(_ch.player as Node3D).global_position, 6.0]]
		for other: String in all:
			if other != key:
				skip.append([at_place(other), 8.0])
		for who: Node3D in cast.values():
			skip.append([who.global_position, 2.5])
		var toward := at_place(key).direction_to(Vector3.ZERO)          # one gate faces the middle of the scene
		Walls.ring(places[key], Vector3.ZERO, float(w[0]), float(w[1]), Color("b39a6e"), 4, bool(w[2]), skip, atan2(toward.z, toward.x))
		if kind == "town" or kind == "hall":          # great cities and royal houses had a second wall outside the first
			Walls.ring(places[key], Vector3.ZERO, float(w[0]) + 7.5, float(w[1]) * 0.7, Color("9c865f"), 4, bool(w[2]), skip, atan2(toward.z, toward.x))

## Roads run from every settlement to the middle of the land.
const ROADED := ["village", "town", "hall", "temple", "palace", "gate", "camp", "market", "wall"]

func _roads() -> void:
	if bool(_ch.theme.get("heaven", false)):
		return
	var all: Dictionary = spec.get("places", {})
	var spots: Array = []
	for key: String in all:
		spots.append(at_place(key))
	var n := 0
	for key: String in all:
		var kind := String(all[key][0])
		if not ROADED.has(kind) or not (places[key] as Node3D).visible:
			continue
		var at := at_place(key)
		var toward := Vector3(-at.x, 0, -at.z)
		if toward.length() < 20.0:
			continue
		var reach := 30.0 if kind == "town" or kind == "wall" else (26.0 if kind == "village" else 11.0)
		n += 1
		Roads.lay(_ch, at + toward.normalized() * reach, Vector3.ZERO, 3.4, spots, 11 + n)

## "Either side of the river was there the tree of life" (Revelation 22:2): gardens fill the land of heaven, leaving the
## street, the buildings and the ways between them open.
func _plant_heaven() -> void:
	if not bool(_ch.theme.get("heaven", false)):
		return
	var all: Dictionary = spec.get("places", {})
	var stand := Vector2(_ch.player.global_position.x, _ch.player.global_position.z)
	var keep: Array = [[stand, stand, 8.0]]
	for key: String in all:
		var kind := String(all[key][0])
		var at3 := at_place(key)
		var at := Vector2(at3.x, at3.z)
		var opts: Dictionary = all[key][3] if (all[key] as Array).size() > 3 else {}
		if kind == "goldstreet":
			var half := Vector2(0, float(opts.get("long", 60.0)) * 0.5)
			keep.append([at - half, at + half, 9.0])
		else:
			keep.append([at, at, float(CLEARED.get(kind, 6.0))])
		keep.append([stand, at, 4.0])          # the way there, and a clear view of it
	Paradise.heaven(_ch, keep, hash(_ch.theme_id))

## Great buildings are cleared of trees that would grow up through their floors and roofs.
const CLEARED := {"hall": 12.0, "palace": 16.0, "temple": 14.0, "newcity": 24.0, "goldstreet": 12.0, "throne": 12.0, "prison": 6.0, "gate": 8.0, "market": 8.0}

func _clear_trees() -> void:
	var all: Dictionary = spec.get("places", {})
	var grove: Node3D = _ch.trees_root
	if grove == null:
		return
	for key: String in all:
		var kind := String(all[key][0])
		if not CLEARED.has(kind):
			continue
		var at := at_place(key)
		for tree: Node in grove.get_children():
			var p: Vector3 = (tree as Node3D).position
			if Vector2(p.x - at.x, p.z - at.z).length() < float(CLEARED[kind]):
				tree.queue_free()

func at_place(key: String) -> Vector3:
	if key == "peak" and not Kit.Terrain.mountain.is_empty():
		return Kit.Terrain.peak()
	return (places[key] as Node3D).position if places.has(key) else Vector3.ZERO

func map_pins() -> Array:
	var out: Array = []
	var all: Dictionary = spec.get("places", {})
	for key: String in all:
		var p: Array = all[key]
		var opts: Dictionary = p[3] if p.size() > 3 else {}
		if opts.has("label"):
			out.append({"pos": at_place(key), "col": Color("e6c27a"), "kind": "place", "label": String(opts["label"])})
	return out

# ------------------------------------------------------------------ story hooks

func on_beat(ch: Node, _i: int, b: Dictionary) -> void:
	_ch = ch
	if b["type"] == "interactive":
		_goal += 1
		var goals: Array = spec.get("goals", [])
		if _goal < goals.size():
			_set_goal(goals[_goal])
		return
	var cues: Dictionary = spec.get("cues", {})
	_run(cues.get(String(b.get("ref", "")), []))

func on_marker(ch: Node, idx: int) -> void:
	_ch = ch
	var goals: Array = spec.get("goals", [])
	if _goal < 0 or _goal >= goals.size():
		return
	var g: Dictionary = goals[_goal]
	if idx < _items.size() and is_instance_valid(_items[idx]):
		(_items[idx] as Node3D).queue_free()
	_run(g.get("each", []))
	_left -= 1
	if _left == 0:
		_run(g.get("do", []))

func _set_goal(g: Dictionary) -> void:
	_items = []
	var off := _vec(g.get("off", [0, 0]))
	var spots: Array = []
	if g.has("to"):
		spots.append(Kit.ground(at_place(String(g["to"])) + off))
	elif g.has("who"):
		spots.append(Kit.ground((cast[g["who"]] as Node3D).global_position + off))
	elif g.has("visit"):
		for key: String in g["visit"]:
			spots.append(Kit.ground(at_place(key) + off))
	elif g.has("get"):
		var a: Array = g["get"]
		var centre := at_place(String(a[0])) + off
		var n := int(a[1])
		for i in n:
			var ang := TAU * i / n + 0.7
			var sp := Kit.ground(centre + Vector3(cos(ang), 0, sin(ang)) * float(a[3]) * (0.7 + 0.3 * (i % 2)))
			spots.append(sp)
			_items.append(_item(String(a[2]), sp))
	elif g.has("ring"):
		var a: Array = g["ring"]
		var n := int(a[1])
		for i in n:
			var ang := TAU * i / n + 1.6
			spots.append(Kit.ground(at_place(String(a[0])) + Vector3(cos(ang), 0, sin(ang)) * float(a[2])))
	elif g.has("act"):          # the player does it themselves (action.gd); the marker is hidden far below
		var a: Array = g["act"]
		var at: Vector3 = _spot(String(a[1]))
		spots.append(Vector3(at.x, -80.0, at.z))
		_start_action(String(a[0]), String(a[1]), float(a[2]) if a.size() > 2 else 0.0)
	_left = spots.size()
	_ch.goal_override = {"points": spots, "kind": "none"}

## Opens the action once the chapter has made the goal's marker.
func _start_action(how: String, key: String, stand: float) -> void:
	var tree: SceneTree = _ch.get_tree()
	for i in 4:
		await tree.process_frame
		if not is_instance_valid(_ch):
			return
		if not _ch.goal_markers.is_empty():
			break
	if _ch.goal_markers.is_empty():
		return
	var at: Node3D = cast[key] if cast.has(key) else places[key]
	at.visible = true
	if at.get("species") != null:
		at.set_process(false)          # a beast stands its ground meanwhile
	ActionPlay.open(_ch, how, at, _ch.goal_markers[0], stand)

# ------------------------------------------------------------------ actions

func _run(actions: Array) -> void:
	for a: Array in actions:
		_act(a)

func _who(key: String) -> Array:
	if key == "all":
		return cast.values()
	return [cast[key]] if cast.has(key) else []

func _spot(key: String) -> Vector3:
	if key == "player":
		return (_ch.player as Node3D).global_position
	if cast.has(key):
		return (cast[key] as Node3D).global_position
	return at_place(key)

func _act(a: Array) -> void:
	var verb := String(a[0])
	match verb:
		"dove":          # [dove, who] - a white dove comes down out of heaven and rests just above them
			var over := _spot(String(a[1])) + Vector3(0, 2.6, 0)
			var bird := Fauna.create("dove")
			bird.set_process(false)
			_ch.add_child(bird)
			_darken(bird, Color("ffffff"), 1.6)
			bird.scale = Vector3.ONE * 1.8
			bird.global_position = over + Vector3(-3, 14, -3)
			var down := bird.create_tween()
			down.tween_property(bird, "global_position", over, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			for i in 30:          # it hovers, gently beating
				down.tween_property(bird, "global_position", over + Vector3(0, 0.18 if i % 2 == 0 else 0.0, 0), 0.5)
		"climb":          # [climb, place] - up into the tree, on to a branch that will bear you
			var foot := at_place(String(a[1]))
			var bough := Node3D.new()
			bough.position = Kit.ground(foot) + Vector3(1.6, 3.4, 1.2)
			_ch.add_child(bough)
			Props.box(bough, Vector3(3.0, 0.22, 0.5), Vector3(-0.8, -0.11, -0.4), Color("5b4028")).rotation.y = -0.6
			Props.solid(bough, Vector3(1.8, 0.2, 1.8), Vector3(0, -0.12, 0))
			(_ch.player as Node3D).global_position = bough.position + Vector3(0, 0.2, 0)
			_ch.player.velocity = Vector3.ZERO
			_ch.player.movement_enabled = false
		"climbdown":          # [climbdown, place]
			var by := at_place(String(a[1])) + Vector3(1.6, 0, 3.4)
			(_ch.player as Node3D).global_position = Kit.ground(by) + Vector3(0, 0.3, 0)
			_ch.player.velocity = Vector3.ZERO
		"cast":          # [cast, place, [guards], [companions]] - marched there at spear point, and thrown in if it is a pit
			_cast_in(String(a[1]), a[2], a[3] if a.size() > 3 else [])
		"haul":          # [haul, place] - lifted out of the pit on to its rim
			_haul_out(String(a[1]))
		"lower":          # [lower, who, place] - let down into a pit
			_move_in_pit(String(a[1]), String(a[2]), true)
		"raise":          # [raise, who, place] - drawn up out of it
			_move_in_pit(String(a[1]), String(a[2]), false)
		"bow":          # [bow, place, [those who stay standing]] - the people fall on their faces toward it
			_bow(_spot(String(a[1])), a[2] if a.size() > 2 else [], true)
		"stand":          # [stand] - they rise again
			_bow(Vector3.ZERO, [], false)
		"go":          # [go, place, [those who come too]] - the story moves on: fade, and you are there
			_go(String(a[1]), a[2] if a.size() > 2 else [])
		"toss":          # [toss, place] - thrown over the side into the sea
			_toss(at_place(String(a[1])))
		"swallow":          # [swallow, fish, belly] - the great fish rises, takes the player in its mouth and dives
			_swallow(String(a[1]), String(a[2]))
		"spit":          # [spit, fish, land] - it comes to the shore and sets the player on dry land
			_spit(String(a[1]), String(a[2]))
		"say":          # [say, who, text]
			var key := String(a[1])
			var speakers := _who(key)
			if key == "player":
				speakers = [_ch.player]
			elif speakers.is_empty() and places.has(key):
				speakers = [places[key]]          # a voice with nobody to be seen
			for n: Node3D in speakers:
				Props.bubble(n, String(a[2]), 5.0, 2.9)
		"show", "hide":
			var key := String(a[1])
			var node: Node3D = places.get(key, cast.get(key))
			if node != null:
				node.visible = verb == "show"
		"walk":          # [walk, who, place, dx, dz]
			var to := at_place(String(a[2])) + (Vector3(float(a[3]), 0, float(a[4])) if a.size() > 4 else Vector3.ZERO)
			for n: Node3D in _who(String(a[1])):
				if n.has_method("walk_to"):
					n.walk_to(Kit.ground(to))
				else:
					n.home = Kit.ground(to)
		"follow":
			for n: Node3D in _who(String(a[1])):
				if n.has_method("walk_to"):
					n.target = _ch.player
					n.follow = true
				else:
					n.follow_target = _ch.player
		"do":          # [do, who|player, clip]
			if String(a[1]) == "player":
				Kit.act(_ch, String(a[2]), 4.0)
			else:
				for n: Node3D in _who(String(a[1])):
					if n.has_method("gesture"):
						n.gesture(String(a[2]))
		"lie":          # [lie, who]
			for n: Node3D in _who(String(a[1])):
				var tw := n.create_tween()
				tw.tween_property(n, "rotation:x", -PI * 0.47, 0.8).set_trans(Tween.TRANS_BOUNCE)
		"rise":          # [rise, who] - stands up again
			for n: Node3D in _who(String(a[1])):
				n.create_tween().tween_property(n, "rotation:x", 0.0, 1.2)
		"angel":          # [angel, place|who, height]
			var high := float(a[2]) if a.size() > 2 else 0.0
			var at := _spot(String(a[1])) + Vector3(2.5, high, -2.0)
			var angel := Props.angel(_ch, at + Vector3(0, 14, 0))
			angel.scale = Vector3.ONE * 1.4
			Props.flap(angel)
			var to_player: Vector3 = (_ch.player as Node3D).global_position - at
			angel.rotation.y = atan2(to_player.x, to_player.z)
			angel.create_tween().tween_property(angel, "position", at, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			cast["angel"] = angel
			Sfx.play_chime(_ch)
		"fire":          # [fire, place, size]
			Props.fire(_ch, Kit.ground(_spot(String(a[1]))) + Vector3(0, float(a[3]) if a.size() > 3 else 0.0, 0), float(a[2]) if a.size() > 2 else 1.0, 3.0)
		"firefall":          # [firefall, place, secs]
			Kit.fire_rain(_ch, _spot(String(a[1])), 3.0, float(a[2]) if a.size() > 2 else 2.0, 5.0)
		"pillar":          # [pillar, place, fiery]
			var at := _spot(String(a[1]))
			var me: Vector3 = (_ch.player as Node3D).global_position
			var away := Vector3(at.x - me.x, 0, at.z - me.z)
			if away.length() < 7.0:          # never swallow the player
				at = me + (away.normalized() if away.length() > 0.5 else Vector3(0, 0, -1)) * 7.0
			var column := Exodus.pillar(_ch, at, bool(a[2]))
			var tw := column.create_tween()
			tw.tween_interval(7.0)
			tw.tween_property(column, "scale", Vector3(0.01, 1.0, 0.01), 2.0)
			tw.tween_callback(column.queue_free)
		"fall":          # walls and pillars come down
			var node: Node3D = places.get(String(a[1]))
			if node != null:
				var rng := RandomNumberGenerator.new()
				rng.seed = 5
				for part: Node in node.get_children():
					var m := part as Node3D
					if m == null or not m.has_meta("falls"):
						continue
					var tw := m.create_tween().set_parallel()
					var wait := rng.randf() * 0.9
					tw.tween_property(m, "position:y", 0.3, 1.1).set_delay(wait).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					tw.tween_property(m, "rotation", Vector3(rng.randf_range(-1.4, 1.4), m.rotation.y, rng.randf_range(-1.4, 1.4)), 1.1).set_delay(wait)
				Sfx.play_thunder(_ch)
				_shake()
		"quake":
			Sfx.play_thunder(_ch)
			_shake()
		"thunder":
			Sfx.play_thunder(_ch)
		"chime":
			Sfx.play_chime(_ch)
		"weather":
			_ch.set_weather(String(a[1]))
		"hour":
			_ch.sky.hour = float(a[1])
		"snow":          # [snow, seconds] - a gentle fall of snow round the player
			_snow(float(a[1]) if a.size() > 1 else 9.0)
		"throw":          # [throw, from, to] - a stone or spear flies
			var from := _spot(String(a[1])) + Vector3(0, 1.6, 0)
			var to := _spot(String(a[2])) + Vector3(0, 2.6, 0)
			var rock := _item("stone", from)
			rock.position = from
			var tw := rock.create_tween()
			tw.tween_property(rock, "position", to, 0.7)
			tw.tween_callback(rock.queue_free)
		"fly":          # [fly, item, place] - brought down from the sky (ravens, manna)
			var end := _spot(String(a[2])) + Vector3(0, 0.6, 0)
			for i in 3:
				var bird := Fauna.create("dove")
				bird.set_process(false)
				_ch.add_child(bird)
				_darken(bird, Color("15151a"))
				Props.fly_path(bird, [end + Vector3(-30 + i * 4, 22, -20), end + Vector3(i - 1, 2.0, i * 0.6), end + Vector3(30, 25, 10 + i * 4)], 7.0 + i)
			_item(String(a[1]), Kit.ground(end + Vector3(0.6, 0, 0.6)))
		"put":          # [put, item, place, n]
			var n := int(a[3]) if a.size() > 3 else 1
			for i in n:
				_item(String(a[1]), Kit.ground(_spot(String(a[2])) + Vector3(cos(i * 2.4) * (0.5 + i * 0.25), 0, sin(i * 2.4) * (0.5 + i * 0.25))))
		"chariot":          # [chariot, place] - a chariot of fire sweeps down and carries someone up
			var at := Kit.ground(_spot(String(a[1])))
			var car := Node3D.new()
			car.position = at + Vector3(-25, 12, 0)
			_ch.add_child(car)
			var glow := Props.mat(Color(1.0, 0.5, 0.1), 0.4, 3.5)
			Props.box(car, Vector3(2.2, 1.0, 1.4), Vector3(0, 0.9, 0), Color.WHITE).material_override = glow
			for side in [-0.9, 0.9]:
				var wheel := TorusMesh.new()
				wheel.inner_radius = 0.6
				wheel.outer_radius = 0.85
				var w := MeshInstance3D.new()
				w.mesh = wheel
				w.material_override = glow
				w.position = Vector3(0, 0.6, side)
				w.rotation.x = PI * 0.5
				car.add_child(w)
			for i in 2:
				var horse := Fauna.create("horse")
				horse.set_process(false)
				horse.position = Vector3(2.6, 0, i * 1.4 - 0.7)
				horse.rotation.y = PI * 0.5
				car.add_child(horse)
				_darken(horse, Color(1.0, 0.45, 0.1), 2.5)
			Props.fire(car, Vector3(-1.2, 0.6, 0), 1.4, 3.0)
			var tw := car.create_tween()
			tw.tween_property(car, "position", at + Vector3(0, 0.5, 0), 2.5).set_trans(Tween.TRANS_SINE)
			tw.tween_interval(1.0)
			tw.tween_property(car, "position", at + Vector3(20, 60, -10), 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tw.tween_callback(car.queue_free)
			Sfx.play_thunder(_ch)

func _snow(secs: float) -> void:
	var flake := SphereMesh.new()
	flake.radius = 0.04
	flake.height = 0.08
	flake.radial_segments = 6
	flake.rings = 3
	flake.material = Props.mat(Color.WHITE, 0.6, 0.6)
	var fall := CPUParticles3D.new()
	fall.mesh = flake
	fall.amount = 900
	fall.lifetime = 6.0
	fall.preprocess = 3.0
	fall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fall.emission_box_extents = Vector3(18, 1, 18)
	fall.direction = Vector3.DOWN
	fall.spread = 14.0
	fall.gravity = Vector3(0, -0.4, 0)
	fall.initial_velocity_min = 1.0
	fall.initial_velocity_max = 2.0
	(_ch.player as Node3D).add_child(fall)
	fall.position = Vector3(0, 9, 0)
	var tw := fall.create_tween()
	tw.tween_interval(secs)
	tw.tween_callback(func() -> void: fall.emitting = false)
	tw.tween_interval(fall.lifetime)
	tw.tween_callback(fall.queue_free)

func _shake() -> void:
	var cam: Camera3D = _ch.get_viewport().get_camera_3d()
	if cam == null:
		return
	var tw := cam.create_tween()
	for i in 14:
		tw.tween_property(cam, "h_offset", 0.25 if i % 2 == 0 else -0.25, 0.06)
	tw.tween_property(cam, "h_offset", 0.0, 0.06)

func _darken(n: Node, col: Color, glow := 0.0) -> void:
	for c: Node in n.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).material_override = Props.mat(col, 0.8, glow)
		_darken(c, col, glow)

func _bow(toward: Vector3, standing: Array, down: bool) -> void:
	for crowd: Node3D in _crowds:
		crowd.bow(toward, down)
	for key: String in cast:
		var n: Node3D = cast[key]
		if standing.has(key) or not n.visible or not n.has_method("gesture"):          # only people kneel
			continue
		var tw := n.create_tween()
		if down:
			if "follow" in n:          # people only: animals and angels have nothing to stop
				n.follow = false
			n.rotation.y = atan2(toward.x - n.global_position.x, toward.z - n.global_position.z)
			n.gesture("pray")
			tw.tween_property(n, "rotation:x", PI * 0.36, 0.9).set_trans(Tween.TRANS_SINE)
		else:
			tw.tween_property(n, "rotation:x", 0.0, 1.0)

func _go(key: String, companions: Array) -> void:
	await _ch.hud.fade_out(0.6).finished
	if not is_instance_valid(_ch):
		return
	if places.has(key):
		(places[key] as Node3D).visible = true          # a place kept out of sight until the story gets there
	var at := at_place(key)
	at.y = Kit.Terrain.height(at.x, at.z) + 0.4
	_ch.player.release_anim()
	_ch.player.global_position = at
	_ch.player.velocity = Vector3.ZERO
	_air(not _enclosed(key))
	var i := 0
	for who: String in companions:
		for n: Node3D in _who(who):
			i += 1
			n.visible = true
			n.global_position = Kit.ground(at + Vector3((i % 2) * 3.0 - 1.5, 0, -1.5 - i * 0.8))
	_ch.hud.fade_in(0.9)

func _toss(to: Vector3) -> void:
	var player: Node3D = _ch.player
	var from := player.global_position
	_ch.player.force_anim("jump", 0.1)
	var tw: Tween = _ch.create_tween()
	tw.tween_method(func(t: float) -> void:
		var p := from.lerp(to, t)
		p.y = lerpf(from.y, to.y - 0.8, t * t) + sin(t * PI) * 3.0
		player.global_position = p
		_ch.player.velocity = Vector3.ZERO
		, 0.0, 1.0, 1.4)
	tw.tween_callback(func() -> void:
		Sfx.play_thunder(_ch)
		_ch.player.release_anim())

# ------------------------------------------------------------------ the great fish

## Whether a place is shut in from the world (the inside of the fish).
func _enclosed(key: String) -> bool:
	var all: Dictionary = spec.get("places", {})
	return all.has(key) and String((all[key] as Array)[0]) == "belly"

## Butterflies, dust and fireflies drift round the player out of doors only.
func _air(on: bool) -> void:
	for c: Node in _ch.player.get_children():
		if c.is_in_group("air_life"):
			(c as Node3D).visible = on

## Hold the player at a spot that a tween moves about, so gravity and swimming leave them be.
func _carry(tw: Tween, from: Vector3, to: Vector3, secs: float, arc := 0.0) -> void:
	tw.tween_method(func(t: float) -> void:
		var p := from.lerp(to, t)
		p.y += sin(t * PI) * arc
		_ch.player.global_position = p
		_ch.player.velocity = Vector3.ZERO
		, 0.0, 1.0, secs)

## Like _carry, between two places that may themselves be moving.
func _ride(tw: Tween, from: Callable, to: Callable, secs: float, arc := 0.0) -> void:
	tw.tween_method(func(t: float) -> void:
		var a: Vector3 = from.call()
		var b: Vector3 = to.call()
		_ch.player.global_position = a.lerp(b, t) + Vector3(0, sin(t * PI) * arc, 0)
		_ch.player.velocity = Vector3.ZERO
		, 0.0, 1.0, secs)

func _swallow(fish_key: String, belly_key: String) -> void:
	var holder: Node3D = places[fish_key]
	var fish := holder.get_child(0) as GreatFish
	var player: Node3D = _ch.player
	var could_move: bool = _ch.player.movement_enabled
	_ch.player.movement_enabled = false
	var at := player.global_position
	at.y = holder.position.y - 0.6
	var way := (at - holder.position) * Vector3(1, 0, 1)
	way = way.normalized() if way.length() > 1.0 else Vector3(0, 0, -1)
	var surface := Vector3(at.x, holder.position.y, at.z)
	holder.visible = true
	fish.global_position = surface - way * 18.0 + Vector3(0, -7.0, 0)
	fish.rotation = Vector3(0, atan2(way.x, way.z), 0)
	_ch.player.yaw = Kit.yaw_to(at, at - way.rotated(Vector3.UP, 0.5) * 10.0)          # turn to see it coming, looking into its mouth
	var near: float = _ch.player.cam_distance
	_ch.player.cam_distance = maxf(near, 10.0)          # stand back: the whole mouth has to be seen
	var tw: Tween = _ch.create_tween()
	_carry(tw, player.global_position, at, 0.4)
	tw.parallel().tween_property(fish, "global_position", surface - way * 13.0 + Vector3(0, -0.2, 0), 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(fish.spout)
	tw.tween_callback(Sfx.play_thunder.bind(_ch))
	_carry(tw, at, at, 1.0)
	tw.tween_property(fish.jaw, "rotation:x", 0.8, 0.8)
	tw.parallel().tween_property(fish, "rotation:x", -0.3, 0.8)
	tw.parallel().tween_property(fish, "global_position", surface - way * 11.0 + Vector3(0, 1.5, 0), 0.8)
	_carry(tw, at, at, 0.4)
	tw.tween_property(fish, "global_position", surface - way * 5.4 + Vector3(0, 1.2, 0), 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_ride(tw, func() -> Vector3: return at, fish.tongue_point, 0.7)          # up onto the tongue
	_ride(tw, fish.tongue_point, fish.throat_point, 1.2)          # and down the throat
	tw.tween_callback(func() -> void: player.visible = false)
	tw.tween_property(fish.jaw, "rotation:x", 0.0, 1.0).set_trans(Tween.TRANS_SINE)          # gently: nobody is bitten
	_ride(tw, fish.throat_point, fish.throat_point, 0.5)
	tw.tween_property(fish, "global_position", surface + way * 5.0 + Vector3(0, -8.0, 0), 1.8).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(fish, "rotation:x", 0.45, 1.8)
	await tw.finished
	await _go(belly_key, [])
	holder.visible = false
	player.visible = true
	_ch.player.cam_distance = near
	_ch.player.movement_enabled = could_move

func _spit(fish_key: String, land_key: String) -> void:
	await _ch.hud.fade_out(0.6).finished
	if not is_instance_valid(_ch):
		return
	var holder: Node3D = places[fish_key]
	var fish := holder.get_child(0) as GreatFish
	var player: Node3D = _ch.player
	var could_move: bool = _ch.player.movement_enabled
	_ch.player.movement_enabled = false
	var inland := at_place(land_key)
	var way := (inland - holder.position) * Vector3(1, 0, 1)
	way = way.normalized()          # from the sea toward the land
	var edge := inland          # walk down to the water to find where the beach really is
	for step in 160:
		if Kit.Terrain.height(edge.x, edge.z) < Kit.Terrain.WATER_LEVEL:
			break
		edge -= way
	var land := Kit.ground(edge + way * 4.0) + Vector3(0, 0.4, 0)
	holder.position = Vector3(edge.x, holder.position.y, edge.z) - way * 10.0
	var all: Dictionary = spec.get("places", {})
	for key: String in all:
		if String((all[key] as Array)[0]) == "belly":
			(places[key] as Node3D).visible = false          # out of the fish: its inside is gone from view
	holder.visible = true
	fish.global_position = holder.position - way * 10.0 + Vector3(0, -7.0, 0)
	fish.rotation = Vector3(0, atan2(way.x, way.z), 0)
	player.visible = false
	_air(true)
	var seat := land + way * 2.0          # a step inland, looking back at the sea
	_ch.player.global_position = seat
	_ch.player.yaw = Kit.yaw_to(seat, holder.position + way.rotated(Vector3.UP, PI / 2.0) * 7.0)
	_ch.hud.fade_in(0.9)
	var tw: Tween = _ch.create_tween()
	_carry(tw, seat, seat, 1.0)
	tw.parallel().tween_property(fish, "global_position", holder.position + Vector3(0, 1.0, 0), 1.8).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(fish.spout)
	tw.tween_property(fish.jaw, "rotation:x", 0.8, 0.6)
	tw.parallel().tween_property(fish, "rotation:x", -0.3, 0.6)
	tw.tween_callback(func() -> void:
		player.visible = true
		_ch.player.force_anim("jump", 0.1)
		Sfx.play_thunder(_ch))
	_ride(tw, fish.throat_point, fish.tongue_point, 0.6)          # out of the throat, along the tongue
	_ride(tw, fish.tongue_point, func() -> Vector3: return land, 1.2, 1.4)          # and out of the open mouth
	tw.tween_callback(_ch.player.release_anim)
	tw.tween_property(fish.jaw, "rotation:x", 0.0, 0.8)
	tw.tween_property(fish, "global_position", holder.position - way * 12.0 + Vector3(0, -8.0, 0), 2.5).set_ease(Tween.EASE_IN)
	await tw.finished
	holder.visible = false
	_ch.player.movement_enabled = could_move

# ------------------------------------------------------------------ escorts and pits

## The pit dug at a place, or {} when the ground there is whole.
func _pit_at(key: String) -> Dictionary:
	var at := at_place(key)
	for hole: Dictionary in Kit.Terrain.pits:
		if Vector2(at.x - float(hole["x"]), at.z - float(hole["z"])).length() < 2.0:
			return hole
	return {}

## The height to walk at: the ground, or the paved rim where the ground has been dug away beneath it.
func _footing(p: Vector3) -> float:
	for hole: Dictionary in Kit.Terrain.pits:
		var d := Vector2(p.x - float(hole["x"]), p.z - float(hole["z"])).length()
		if d < float(hole["r"]) + 6.0:
			return float(hole["rim"])
	return Kit.Terrain.height(p.x, p.z)

## The player does not go willingly: soldiers come behind, prod and shout, and at the edge of a pit push them over.
func _cast_in(key: String, guards: Array, companions: Array) -> void:
	var hole := _pit_at(key)
	var player: Node3D = _ch.player
	var target := at_place(key)
	var from := player.global_position
	var back := Vector3(from.x - target.x, 0, from.z - target.z)
	back = back.normalized() if back.length() > 0.5 else Vector3(0, 0, 1)
	var r := float(hole.get("r", 0.0))
	var edge := target + back * (r + 1.2 if not hole.is_empty() else 4.5)
	edge.y = _footing(edge)
	if Vector2(from.x - edge.x, from.z - edge.z).length() > 26.0:          # too far to watch: begin nearer
		from = edge + back * 22.0
	var walk := clampf(Vector2(from.x - edge.x, from.z - edge.z).length() / 2.6, 2.0, 9.0)
	var ahead := Vector3(edge.x - from.x, 0, edge.z - from.z).normalized()
	var side := Vector3(-ahead.z, 0, ahead.x)
	_ch.player.force_anim("walk", 0.2)
	_ch.player.pivot.rotation.y = atan2(ahead.x, ahead.z)
	_ch.player.yaw = atan2(-ahead.x, -ahead.z) + 0.55          # the camera sees the spears at their back
	_ch.player.pitch = 0.42
	var escort: Array = []
	for g: String in guards:
		escort.append_array(_who(g))
	var others: Array = []
	var loyal: Array = []          # companions who were following, to follow again afterwards
	for o: String in companions:
		others.append_array(_who(o))
	for n: Node3D in others:
		if "follow" in n and n.follow:
			loyal.append(n)
			n.follow = false
	for i in escort.size():
		var n: Node3D = escort[i]
		n.visible = true
		if "follow" in n:
			n.follow = false
		n.global_position = Kit.ground(from - ahead * 1.6 + side * (i - (escort.size() - 1) * 0.5) * 1.5)
	var shouts := ["Move!", "Walk!", "Get on!", "To the king's word!"]
	var said: Array = [0]
	if _march != null:
		_march.kill()
	_march = _ch.create_tween()
	_march.tween_method(func(t: float) -> void:
		var p := from.lerp(edge, t)
		p.y = _footing(p) + 0.05
		var shove := maxf(0.0, sin(t * walk * PI * 1.1)) * 0.22          # a jab in the back, and a stumble forward
		player.global_position = p + ahead * shove
		_ch.player.velocity = Vector3.ZERO
		for i in escort.size():
			var n: Node3D = escort[i]
			var want := p - ahead * (1.5 - shove * 2.0) + side * (i - (escort.size() - 1) * 0.5) * 1.3
			want.y = _footing(want)
			n.global_position = want
			n.rotation.y = atan2(ahead.x, ahead.z)
		for i in others.size():
			var n: Node3D = others[i]
			var want := p + side * (1.3 if i % 2 == 0 else -1.3) * (1 + i / 2) - ahead * 0.3
			want.y = _footing(want)
			n.global_position = want
			n.rotation.y = atan2(ahead.x, ahead.z)
		var beat := int(t * walk / 1.8)
		if beat >= int(said[0]) and not escort.is_empty():
			said[0] = beat + 1
			var n: Node3D = escort[beat % escort.size()]
			n.gesture("punch")
			Props.bubble(n, shouts[beat % shouts.size()], 1.4, 2.6)
		, 0.0, 1.0, walk)
	if hole.is_empty():          # no pit: pushed the last of the way in
		var inside := target + back * 1.0
		inside.y = _footing(inside) + 0.05
		_march.tween_property(player, "global_position", inside, 1.2)
		for n: Node3D in others:
			_march.parallel().tween_property(n, "global_position", inside + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.0, 1.0)), 1.2)
		_march.tween_callback(_ch.player.release_anim)
		_march.tween_callback(func() -> void:
			for n: Node3D in loyal:
				n.follow = true)
		return
	var floor_spot := target + back * r * 0.55
	floor_spot.y = float(hole["floor"]) + 0.1
	_march.tween_callback(func() -> void:
		_ch.player.force_anim("jump", 0.1)
		for n: Node3D in escort:
			n.gesture("punch")
		_ch.player.pitch = 1.05
		_ch.player.cam_distance = 9.0)
	_march.tween_method(func(t: float) -> void:
		var p := edge.lerp(floor_spot, t)
		p.y = lerpf(edge.y, floor_spot.y, t * t) + sin(t * PI) * 1.4
		player.global_position = p
		_ch.player.velocity = Vector3.ZERO
		, 0.0, 1.0, 0.9)
	_march.tween_callback(func() -> void:
		Sfx.play_thunder(_ch)
		_shake()
		_ch.player.force_anim("sleep", 0.15))
	_march.tween_interval(1.4)
	_march.tween_callback(func() -> void:
		_ch.player.release_anim()
		_ch.player.force_anim("standup", 0.3))
	_march.tween_interval(1.6)
	_march.tween_callback(_ch.player.release_anim)

func _haul_out(key: String) -> void:
	var hole := _pit_at(key)
	if hole.is_empty():
		return
	var player: Node3D = _ch.player
	var from := player.global_position
	var out := Vector3(0, 0, 1)          # up on the side where the way goes on
	var top := Vector3(float(hole["x"]), 0, float(hole["z"])) + out * (float(hole["r"]) + 4.8)
	top.y = float(hole["rim"]) + 0.2
	if _march != null:
		_march.kill()
	_ch.player.release_anim()
	_march = _ch.create_tween()
	_march.tween_method(func(t: float) -> void:
		var p := from.lerp(top, t)
		p.y = lerpf(from.y, top.y, minf(t * 1.6, 1.0)) + sin(t * PI) * 1.2
		player.global_position = p
		_ch.player.velocity = Vector3.ZERO
		, 0.0, 1.0, 2.6)
	_march.tween_callback(func() -> void:
		_ch.player.pitch = 0.35
		_ch.player.cam_distance = 6.5)

func _move_in_pit(who: String, key: String, down: bool) -> void:
	var hole := _pit_at(key)
	if hole.is_empty():
		return
	for n: Node3D in _who(who):
		if "follow" in n:
			n.follow = false
		var centre := Vector3(float(hole["x"]), 0, float(hole["z"]))
		var spot := centre + Vector3(0, float(hole["floor"]) + 0.05, 0)
		var brink := centre + Vector3(0, float(hole["rim"]), float(hole["r"]) + 1.6)
		if down:
			n.global_position = brink
		var tw := n.create_tween()
		tw.tween_property(n, "global_position", spot + Vector3(0, float(hole["depth"]) + 0.6, 0) if down else brink + Vector3(0, 0.4, -1.6), 1.0)
		tw.tween_property(n, "global_position", spot if down else brink, 2.2).set_trans(Tween.TRANS_SINE)

# ------------------------------------------------------------------ people and animals

func _vec(v: Variant) -> Vector3:
	var a: Array = v
	return Vector3(float(a[0]), 0, float(a[1]))

func _person(c: Array) -> Node3D:
	var opts: Dictionary = c[3] if c.size() > 3 else {}
	var at := at_place(String(c[0])) + _vec(opts.get("off", [0, 0]))
	var model := String(c[1])
	var col := Color(String(c[2]))
	var clothes := {"tint": col} if model == "eve" else {"shirt": col, "shorts": col.darkened(0.35)}
	var size := float(opts.get("size", 1.0))
	var n := Kit.person(_ch, model, at, size, clothes)
	n.visible = not bool(opts.get("hidden", false))
	n.target = _ch.player
	if bool(opts.get("follow", false)):
		n.follow = true
	if opts.has("name"):
		var tag := Label3D.new()
		tag.text = String(opts["name"])
		tag.font_size = 44
		tag.pixel_size = 0.004
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.outline_size = 14
		tag.modulate = Color("ffe6a8")
		tag.position.y = 2.25
		n.add_child(tag)
	if bool(opts.get("crown", false)):
		var gold := Props.mat(Color("f2c14a"), 0.3, 0.8)
		var band := CylinderMesh.new()
		band.top_radius = 0.13
		band.bottom_radius = 0.12
		band.height = 0.09
		var crown := MeshInstance3D.new()
		crown.mesh = band
		crown.material_override = gold
		crown.position.y = 1.84
		n.add_child(crown)
		for i in 6:
			Props.box(n, Vector3(0.03, 0.09, 0.03), Vector3(cos(i * TAU / 6.0) * 0.12, 1.92, sin(i * TAU / 6.0) * 0.12), Color.WHITE).material_override = gold
	if bool(opts.get("spear", false)):
		Props.box(n, Vector3(0.05, 2.3, 0.05), Vector3(0.42, 1.15, 0.1), Color("5a3f26"))
		Props.box(n, Vector3(0.11, 0.28, 0.04), Vector3(0.42, 2.4, 0.1), Color("c9ccd2"))
		var helm := SphereMesh.new()
		helm.radius = 0.15
		helm.height = 0.2
		var h := MeshInstance3D.new()
		h.mesh = helm
		h.material_override = Props.mat(Color("b08a3a"), 0.35, 0.2)
		h.position.y = 1.83
		n.add_child(h)
	return n

func _beast(b: Array) -> Node3D:
	var opts: Dictionary = b[2] if b.size() > 2 else {}
	var at := Kit.ground(at_place(String(b[1])) + _vec(opts.get("off", [2, 2])))
	var a := Fauna.create(String(b[0]))
	a.position = at
	_ch.fauna_root.add_child(a)
	a.home = at
	a.radius = float(opts.get("radius", 1.5))
	a.discovered = true
	a.scale = Vector3.ONE * float(opts.get("size", 1.0))
	a.visible = not bool(opts.get("hidden", false))
	return a

# ------------------------------------------------------------------ things to gather

func _item(kind: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_ch.add_child(n)
	match kind:
		"stone":
			Props._blob(n, Vector3(0, 0.22, 0), Vector3(0.24, 0.18, 0.22), Props.mat(Color("b9b3a6"), 0.8, 0.25))
		"bread":
			Props._blob(n, Vector3(0, 0.18, 0), Vector3(0.32, 0.16, 0.24), Props.mat(Color("c98a3f"), 0.8, 0.3))
		"grapes":
			for i in 10:
				Props._blob(n, Vector3((i % 3 - 1) * 0.13, 0.62 - i * 0.05, (i % 2) * 0.1), Vector3.ONE * 0.09, Props.mat(Color("6a2f86"), 0.5, 0.4))
		"fruit":
			for i in 3:
				Props._blob(n, Vector3(cos(i * 2.1) * 0.18, 0.16, sin(i * 2.1) * 0.18), Vector3.ONE * 0.14, Props.mat(Color("c0392b"), 0.5, 0.35))
		"grain":
			for i in 9:
				var s := Props.box(n, Vector3(0.04, 0.8, 0.04), Vector3(cos(i * 0.7) * 0.1, 0.4, sin(i * 0.7) * 0.1), Color("e3bd52"))
				s.rotation = Vector3(sin(i) * 0.25, 0, cos(i) * 0.25)
		"jar":
			Props._blob(n, Vector3(0, 0.3, 0), Vector3(0.22, 0.3, 0.22), Props.mat(Color("a85a32"), 0.8, 0.2))
			Props.box(n, Vector3(0.16, 0.18, 0.16), Vector3(0, 0.65, 0), Color("8a4626"))
		"scroll":
			for x in [-0.22, 0.22]:
				Props.box(n, Vector3(0.1, 0.5, 0.1), Vector3(x, 0.3, 0), Color("6a4a2a"))
			Props.box(n, Vector3(0.36, 0.34, 0.03), Vector3(0, 0.3, 0), Color("f2e6c2")).material_override = Props.mat(Color("f2e6c2"), 0.7, 0.5)
		"wood":
			for i in 4:
				var l := Props.box(n, Vector3(0.9, 0.12, 0.12), Vector3(0, 0.1 + i * 0.08, (i % 2) * 0.12), Color("7a5330"))
				l.rotation.y = i * 0.5
		"brick":
			for i in 4:
				Props.box(n, Vector3(0.45, 0.22, 0.25), Vector3((i % 2) * 0.3 - 0.15, 0.12 + (i / 2) * 0.22, 0), Color("b9824e"))
		"gold":
			for i in 7:
				Props._blob(n, Vector3(cos(i) * 0.2, 0.08 + (i % 3) * 0.06, sin(i) * 0.2), Vector3(0.12, 0.05, 0.12), Props.mat(Color("f2c14a"), 0.25, 1.0))
		"arrow":
			Props.box(n, Vector3(0.04, 0.9, 0.04), Vector3(0, 0.45, 0), Color("6a4a2a"))
			Props.box(n, Vector3(0.1, 0.16, 0.03), Vector3(0, 0.95, 0), Color("c9ccd2"))
		"lamp":
			Props._blob(n, Vector3(0, 0.16, 0), Vector3(0.24, 0.12, 0.18), Props.mat(Color("a85a32"), 0.8, 0.2))
			Props._blob(n, Vector3(0.18, 0.34, 0), Vector3(0.06, 0.13, 0.06), Props.mat(Color(1.0, 0.7, 0.2), 0.4, 3.0))
		"horn":
			var cone := CylinderMesh.new()
			cone.top_radius = 0.18
			cone.bottom_radius = 0.04
			cone.height = 0.75
			Props._part(n, cone, Vector3(0, 0.3, 0), Props.mat(Color("d8b060"), 0.4, 0.5)).rotation.z = 1.1
		_:          # a little light: a sign, a feather, a blessing
			Props._blob(n, Vector3(0, 0.6, 0), Vector3.ONE * 0.16, Props.mat(Color(1.0, 0.92, 0.6), 0.3, 3.0))
	return n

# ------------------------------------------------------------------ set pieces

func _falls(n: Node3D) -> Node3D:
	n.set_meta("falls", true)
	return n

func _piece(n: Node3D, kind: String, o: Dictionary) -> void:
	match kind:
		"camp":
			Kit.camp(n, Vector3.ZERO, int(o.get("tents", 6)), float(o.get("r", 11.0)), [Color("d9d0b8"), Color("c4b89a"), Color("e6dcc4"), Color("b8a888")], 1.0)
			_reground(n)
		"furnace":          # a brick furnace: walls higher than a man, an arched mouth, a chimney and a fire within
			var face: Array = o.get("face", [0, 0])
			var turn := atan2(float(face[1]) - n.position.z, float(face[0]) - n.position.x)          # the mouth looks this way
			var brick := Color("9c4a2e")
			var r := 3.8
			var count := 24
			for i in count:
				var a := i * TAU / count
				var off := absf(angle_difference(a, turn))
				var at := Vector3(cos(a) * r, 0, sin(a) * r)
				var yaw := -a - PI * 0.5
				if off > 0.6:
					Walls.block(n, Vector3(TAU * r / count + 0.15, 4.4, 0.9), at + Vector3(0, 2.0, 0), yaw, brick.darkened((i % 3) * 0.06))
				else:
					Walls.block(n, Vector3(TAU * r / count + 0.15, 1.2, 1.0), at + Vector3(0, 3.6, 0), yaw, brick.darkened(0.25), false)          # over the mouth
				Walls.block(n, Vector3(TAU * r / count * 0.6, 0.45, 1.05), at + Vector3(0, 4.4, 0), yaw, brick.darkened(0.15), false)
			var back := Vector3(cos(turn + PI), 0, sin(turn + PI))
			Walls.block(n, Vector3(1.6, 8.0, 1.6), back * (r + 0.9) + Vector3(0, 3.6, 0), -turn, brick.darkened(0.2))          # chimney
			Walls.block(n, Vector3(r * 2.0, 0.2, r * 2.0), Vector3(0, -0.02, 0), -turn, Color("3a2a22"), false)          # ash floor
			Bake.merge(n)          # the brickwork only: flames keep flickering, so they are lit afterwards
			Props.fire(n, back * (r + 0.9) + Vector3(0, 7.7, 0), 0.9, 2.0)
			for s: float in [-1.0, 1.0]:          # stoking fires either side of the mouth
				var a := turn + s * 0.95
				Props.fire(n, Vector3(cos(a) * (r + 0.9), 0.1, sin(a) * (r + 0.9)), 0.7, 1.4)
			Props.fire(n, back * 2.2 + Vector3(0, 0.1, 0), 1.1, 2.4)
		"ship":          # a wooden ship with a deck to stand on, a mast and a sail
			var wood := Color("6b4526")
			var deck := 1.2
			Props.box(n, Vector3(6.0, 0.3, 14.0), Vector3(0, deck - 0.15, 0), Color("8a6238"))
			for x: float in [-3.1, 3.1]:
				Props.box(n, Vector3(0.4, 2.2, 14.0), Vector3(x, 0.6, 0), wood)          # sides
				Props.box(n, Vector3(0.25, 0.2, 14.0), Vector3(x, deck + 0.8, 0), wood.darkened(0.2))          # rail
				for k in 8:
					Props.box(n, Vector3(0.18, 0.8, 0.18), Vector3(x, deck + 0.4, k * 1.9 - 6.6), wood.darkened(0.2))
			for end: float in [-1.0, 1.0]:
				Props.box(n, Vector3(4.6, 2.4, 1.6), Vector3(0, 0.7, end * 7.4), wood.darkened(0.1))
				Props.box(n, Vector3(2.0, 3.2, 1.2), Vector3(0, 1.2, end * 8.5), wood.darkened(0.15))
			Props.box(n, Vector3(0.45, 9.0, 0.45), Vector3(0, deck + 4.5, -2.0), wood.darkened(0.25))          # mast
			Props.box(n, Vector3(7.0, 0.2, 0.2), Vector3(0, deck + 8.0, -2.0), wood.darkened(0.25))
			Props.box(n, Vector3(6.4, 4.4, 0.12), Vector3(0, deck + 5.7, -1.8), Color("d8c9a0"))          # sail
			Props.solid(n, Vector3(6.0, 0.6, 14.0), Vector3(0, deck - 0.3, 0))
			Kit.Terrain.platforms.append({"x0": n.position.x - 2.9, "x1": n.position.x + 2.9, "z0": n.position.z - 6.9, "z1": n.position.z + 6.9, "y": n.position.y + deck})
		"fish":          # the great fish the Lord prepared: it swims, and opens its mouth (great_fish.gd)
			n.add_child(GreatFish.new())
		"belly":          # inside the fish: soft red walls and great ribs all round
			var flesh := StandardMaterial3D.new()
			flesh.albedo_color = Color("5a2430")
			flesh.cull_mode = BaseMaterial3D.CULL_FRONT
			flesh.roughness = 0.5
			var sm := SphereMesh.new()
			sm.radius = 11.0
			sm.height = 26.0
			var shell := MeshInstance3D.new()
			shell.mesh = sm
			shell.material_override = flesh
			shell.position.y = 1.0
			n.add_child(shell)
			var breath := shell.create_tween().set_loops()          # it is alive: the walls swell and settle
			breath.tween_property(shell, "scale", Vector3(1.05, 1.03, 1.02), 2.2).set_trans(Tween.TRANS_SINE)
			breath.tween_property(shell, "scale", Vector3.ONE, 2.2).set_trans(Tween.TRANS_SINE)
			Roads.segments.append([Vector2(n.position.x, n.position.z), Vector2(n.position.x, n.position.z), 12.0])          # nothing grows in here
			var floor_disc := CylinderMesh.new()
			floor_disc.top_radius = 11.0
			floor_disc.bottom_radius = 11.0
			floor_disc.height = 0.1
			var tongue := MeshInstance3D.new()
			tongue.mesh = floor_disc
			tongue.material_override = Props.mat(Color("7a3038"), 0.4)
			tongue.position.y = 0.04
			n.add_child(tongue)
			# closed all round: solid walls, roof and floor, so neither Jonah nor the camera can get outside
			for k in 24:
				var turn := TAU * k / 24.0
				Props.solid(n, Vector3(2.5, 14.0, 0.6), Vector3(sin(turn) * 9.0, 7.0, cos(turn) * 9.0))
				(n.get_child(n.get_child_count() - 1) as Node3D).rotation.y = turn
			Props.solid(n, Vector3(20.0, 0.6, 20.0), Vector3(0, 11.0, 0))
			Props.solid(n, Vector3(20.0, 0.6, 20.0), Vector3(0, -0.3, 0))
			Kit.Terrain.platforms.append({"x0": n.position.x - 9.0, "x1": n.position.x + 9.0, "z0": n.position.z - 9.0, "z1": n.position.z + 9.0, "y": n.position.y})
			for k in 6:          # the great ribs: unbroken arches, one behind another
				var bone := Props.mat(Color("d9b9a8").darkened(k % 2 * 0.15), 0.6)
				for i in 16:
					var a := PI * (i + 0.5) / 16.0
					var rib := Props.box(n, Vector3(0.4, 1.55, 0.4), Vector3(cos(a) * 7.4, sin(a) * 6.0, k * 2.8 - 7.0), Color.WHITE)
					rib.rotation.z = a
					rib.material_override = bone
			for i in 26:
				Props.box(n, Vector3(0.14, 0.04, 1.2), Vector3(sin(i * 2.4) * 5.0, 0.1, cos(i * 1.7) * 6.0), Color("3f6b3a"), i * 0.9)          # weeds
			var glow := OmniLight3D.new()
			glow.light_color = Color(1.0, 0.55, 0.5)
			glow.light_energy = 2.2
			glow.omni_range = 16.0
			glow.position.y = 3.5
			n.add_child(glow)
		"calm":          # a stretch of lake that can be walked upon
			var half := float(o.get("half", 6.0))
			Props.solid(n, Vector3(half * 2.0, 0.3, half * 2.0), Vector3(0, -0.15, 0))
			Kit.Terrain.platforms.append({"x0": n.position.x - half, "x1": n.position.x + half, "z0": n.position.z - half, "z1": n.position.z + half, "y": n.position.y})
		"fold":          # a low ring of stones with a gap to go in by: the sheep show over the top
			for i in 26:
				var a := i * TAU / 26.0
				if i < 3:
					continue
				Walls.block(n, Vector3(1.5, 0.75, 0.6), Vector3(cos(a) * 6.0, 0.35, sin(a) * 6.0), -a - PI * 0.5, Color("8d877a").darkened((i % 3) * 0.06))
		"stable":          # a lowly shelter, open at the front: straw, hay, doves on the roof and the child in the manger
			var wood := Color("6b4a2a")
			var straw := Color("d8b85a")
			for x: float in [-3.2, 3.2]:
				for z: float in [-2.0, 1.6]:
					Props.box(n, Vector3(0.24, 3.4, 0.24), Vector3(x, 1.7, z), wood)
			Props.box(n, Vector3(7.2, 0.24, 4.6), Vector3(0, 3.5, -0.2), Color("a8844a"))          # thatch
			Props.box(n, Vector3(6.6, 2.3, 0.18), Vector3(0, 1.15, -2.15), wood.darkened(0.15))
			Props.box(n, Vector3(6.6, 0.05, 4.2), Vector3(0, 0.03, -0.1), straw.darkened(0.25))          # straw underfoot
			for bale: Vector3 in [Vector3(-2.6, 0.3, -1.5), Vector3(-1.7, 0.3, -1.6), Vector3(-2.2, 0.85, -1.55), Vector3(2.6, 0.3, -1.5)]:
				Props.box(n, Vector3(0.85, 0.55, 0.6), bale, straw.darkened(0.08))
				Props.box(n, Vector3(0.08, 0.57, 0.62), bale, wood)          # the cord round each bale
			for x: float in [-0.55, 0.55]:          # the manger: a wooden trough on crossed legs
				for lean: float in [-0.5, 0.5]:
					var leg := Props.box(n, Vector3(0.1, 0.8, 0.1), Vector3(x, 0.36, 0.5), wood.darkened(0.2))
					leg.rotation.x = lean
			Props.box(n, Vector3(1.5, 0.28, 0.78), Vector3(0, 0.74, 0.5), wood)
			for k in 26:          # hay spilling over the edges
				var blade := Props.box(n, Vector3(0.45, 0.035, 0.035), Vector3(sin(k * 2.4) * 0.6, 0.91 + (k % 3) * 0.02, 0.5 + cos(k * 1.7) * 0.34), straw.lightened((k % 4) * 0.06))
				blade.rotation = Vector3(0, k * 1.3, sin(k * 3.1) * 0.35)
			Props._blob(n, Vector3(0.1, 1.05, 0.5), Vector3(0.62, 0.24, 0.32), Props.mat(Color("f6f1e2"), 0.9, 0.25))          # swaddling clothes
			for k in 3:
				Props.box(n, Vector3(0.05, 0.25, 0.34), Vector3(-0.08 + k * 0.2, 1.06, 0.5), Color("d9cdb0"))
			Props._blob(n, Vector3(-0.56, 1.15, 0.5), Vector3(0.21, 0.21, 0.21), Props.mat(Color("c99272"), 0.8, 0.2))          # the child's face
			for x: float in [-1.9, -1.45, 2.2]:          # doves resting on the roof
				var white := Props.mat(Color("f4f2ee"), 0.8)
				Props._blob(n, Vector3(x, 3.78, 1.7), Vector3(0.22, 0.14, 0.13), white)
				Props._blob(n, Vector3(x + 0.19, 3.9, 1.7), Vector3(0.08, 0.08, 0.08), white)
				Props.box(n, Vector3(0.16, 0.03, 0.12), Vector3(x - 0.25, 3.8, 1.7), Color("dcd8d0"))
				Props.box(n, Vector3(0.08, 0.03, 0.03), Vector3(x + 0.3, 3.89, 1.7), Color("e0902a"))
			for spec_light: Array in [[Vector3(0, 2.6, 0.6), 2.4, 8.0], [Vector3(-0.4, 1.5, 0.8), 1.2, 3.0]]:
				var warm := OmniLight3D.new()
				warm.light_color = Color(1.0, 0.82, 0.5)
				warm.light_energy = spec_light[1]
				warm.omni_range = spec_light[2]
				warm.position = spec_light[0]
				n.add_child(warm)
		"star":          # a bright star standing over a place
			Props._blob(n, Vector3(0, 17.0, 0), Vector3(0.6, 0.6, 0.6), Props.mat(Color("fff4c0"), 0.2, 6.0))
			for i in 4:
				var ray := Props.box(n, Vector3(0.12, 4.6 if i < 2 else 2.8, 0.12), Vector3(0, 17.0, 0), Color.WHITE)
				ray.rotation.z = [0.0, PI * 0.5, PI * 0.25, -PI * 0.25][i]
				ray.material_override = Props.mat(Color("fff4c0"), 0.2, 5.0)
		"cross":          # three empty wooden crosses on the hill
			var timber := Color("5a3c22")
			for i in 3:
				var x := (i - 1) * 3.6
				var high := 5.4 if i == 1 else 4.4
				Props.box(n, Vector3(0.3, high, 0.3), Vector3(x, high * 0.5, 0), timber)
				Props.box(n, Vector3(2.0, 0.28, 0.3), Vector3(x, high - 1.0, 0), timber)
		"tomb":          # a tomb cut in the rock, with a dark doorway
			var rock := Color("8d8478")
			for part: Array in [[Vector3(-2.6, 1.6, -0.8), Vector3(1.9, 2.2, 1.8)], [Vector3(2.6, 1.6, -0.8), Vector3(1.9, 2.2, 1.8)], [Vector3(0, 3.7, -0.8), Vector3(3.6, 1.3, 1.8)], [Vector3(0, 1.4, -2.4), Vector3(3.2, 2.4, 1.0)]]:
				Props._blob(n, part[0], part[1], Props.mat(rock, 1.0))
			Props.box(n, Vector3(2.0, 2.4, 0.2), Vector3(0, 1.2, -1.4), Color("100c0a"))
			Props.box(n, Vector3(1.8, 0.3, 0.8), Vector3(0, 0.5, -1.0), Color("cfc6b4"))          # where he lay
			Props.box(n, Vector3(1.4, 0.06, 0.5), Vector3(0, 0.69, -1.0), Color("f4f0e4"))          # the linen
		"seal":          # the great round stone before a tomb
			var wheel := CylinderMesh.new()
			wheel.top_radius = 1.45
			wheel.bottom_radius = 1.45
			wheel.height = 0.55
			var stone := MeshInstance3D.new()
			stone.mesh = wheel
			stone.material_override = Props.mat(Color("8f877a"), 1.0)
			stone.rotation.x = PI * 0.5
			stone.position.y = 1.35
			n.add_child(stone)
		"den":          # a pit in the ground, lined with stone
			for hole: Dictionary in Kit.Terrain.pits:
				if Vector2(n.position.x - float(hole["x"]), n.position.z - float(hole["z"])).length() < 2.0:
					Walls.line_pit(n, hole)
		"tent":
			Props.tent(n, Vector3.ZERO, float(o.get("turn", 0.0)), Color(String(o.get("col", "d9d0b8"))))
		"altar":
			Props.stone_altar(n, Vector3.ZERO, float(o.get("size", 1.0)))
		"fire":
			Props.fire(n, Vector3.ZERO, float(o.get("size", 1.4)), 2.6)
		"well":
			City.well(n, Vector3.ZERO)
		"village", "town":
			var count := int(o.get("n", 7 if kind == "village" else 14))
			for i in count:
				var a := i * TAU / count
				var r := float(o.get("r", 13.0)) + (i % 3) * 3.0
				var p := Vector3(cos(a) * r, 0, sin(a) * r)
				p.y = Kit.Terrain.height(n.position.x + p.x, n.position.z + p.z) - n.position.y
				City.house(n, p, -a - PI * 0.5, i)
			var green := Node3D.new()          # date palms between the houses, and the town well off to one side
			n.add_child(green)
			for i in count / 2:
				var a := (i * 2.0 + 1.0) * TAU / count
				var out := float(o.get("r", 13.0)) + 4.0 + (i % 2) * 2.0
				var q := Vector3(cos(a) * out, 0, sin(a) * out)
				var ground := Kit.Terrain.height(n.position.x + q.x, n.position.z + q.z)
				if ground > Kit.Terrain.WATER_LEVEL + 0.6:
					Royal.palm(green, Vector3(q.x, ground - n.position.y, q.z), i)
			Bake.merge(green)
			var side := float(o.get("r", 13.0)) * 0.6
			City.well(n, Vector3(side * 0.8, 0, side * 0.6))
		"wall":          # a great city's two walls, one inside the other, each with a gate; every block can fall
			var r := float(o.get("r", 14.0))
			for ring: Array in [[r, 6.2], [r + 4.5, 4.2]]:
				var across := float(ring[0])
				var blocks := int(across * 2.4)
				for i in blocks:
					var a := i * TAU / blocks
					if absi(i - blocks / 4) <= 1:
						continue          # the gate
					var p := Vector3(cos(a) * across, 0, sin(a) * across)
					var ground := Kit.Terrain.height(n.position.x + p.x, n.position.z + p.z)
					if ground < Kit.Terrain.WATER_LEVEL + 0.8:
						continue          # no wall stands in the water
					p.y = ground - n.position.y
					var high := float(ring[1]) - (0.0 if i % 2 == 0 else 0.9)          # the higher ones are the battlements
					_falls(Walls.block(n, Vector3(TAU * across / blocks + 0.2, high + 0.6, 1.4), p + Vector3(0, high * 0.5 - 0.3, 0), -a - PI * 0.5, Color(String(o.get("col", "b09a6c"))), false))
			for i in int(o.get("houses", 5)):
				var a := i * 1.3
				City.house(n, Vector3(cos(a) * r * 0.5, 0, sin(a) * r * 0.5), -a, i)
		"hall":          # a king's house, open at the front
			Royal.palace(n)
		"temple":          # the house of the Lord (royal.gd)
			Royal.temple(n)
		"pillars":          # a Philistine house of worship, open at the front: two wooden pillars on stone bases, close enough for one man to reach both, hold up a roof full of people
			var stone := Color("b7a27a")
			var timber := Color("7a5230")
			Props.box(n, Vector3(13.0, 0.14, 10.0), Vector3(0, 0.07, 0), stone.darkened(0.2))          # paved floor
			_falls(Walls.block(n, Vector3(13.0, 5.2, 0.7), Vector3(0, 2.6, -5.0), 0.0, stone))
			for x: float in [-6.5, 6.5]:
				_falls(Walls.block(n, Vector3(0.7, 5.2, 10.0), Vector3(x, 2.6, 0), 0.0, stone.darkened(0.08)))
				_falls(_column(n, Vector3(x, 0, 5.0), 5.2, stone.lightened(0.1)))
			var pair: Array = []
			for x: float in [-0.88, 0.88]:
				var base := CylinderMesh.new()
				base.top_radius = 0.42
				base.bottom_radius = 0.52
				base.height = 0.4
				var foot := MeshInstance3D.new()
				foot.mesh = base
				foot.material_override = Walls.mat(Color("8d857a"))
				foot.position = Vector3(x, 0.34, 1.0)
				n.add_child(foot)
				var hinge := Node3D.new()          # leans from its foot when pushed
				hinge.position = Vector3(x, 0.5, 1.0)
				n.add_child(hinge)
				var post := CylinderMesh.new()
				post.top_radius = 0.2
				post.bottom_radius = 0.27
				post.height = 4.5
				var shaft := MeshInstance3D.new()
				shaft.mesh = post
				shaft.material_override = Props.mat(timber, 0.8)
				shaft.position.y = 2.25
				hinge.add_child(shaft)
				_falls(hinge)
				pair.append(hinge)
			n.set_meta("pillars", pair)
			_falls(Props.box(n, Vector3(13.6, 0.4, 0.6), Vector3(0, 5.2, 1.0), timber.darkened(0.2)))          # the great beam they carry
			for i in 6:
				_falls(Props.box(n, Vector3(2.2, 0.3, 10.4), Vector3(-5.5 + i * 2.2, 5.55, 0), Color("8f7a58").darkened((i % 2) * 0.1)))
			for i in 34:          # the people up on the roof
				var who := Node3D.new()
				who.position = Vector3(-6.0 + (i % 17) * 0.75, 5.7, 4.6 - (i / 17) * 1.6)
				n.add_child(who)
				var robe := Color.from_hsv(fposmod(i * 0.17, 1.0), 0.55, 0.7)
				Props.box(who, Vector3(0.36, 0.85, 0.24), Vector3(0, 0.45, 0), robe)
				Props._blob(who, Vector3(0, 1.05, 0), Vector3(0.15, 0.17, 0.15), Props.mat(Color("b98562"), 0.8))
				_falls(who)
			var warm := OmniLight3D.new()
			warm.light_color = Color(1.0, 0.82, 0.55)
			warm.light_energy = 1.6
			warm.omni_range = 11.0
			warm.position = Vector3(0, 3.8, 2.5)
			n.add_child(warm)
		"prison":          # a cell open toward the camera: three stone walls, and barred doors that can swing down
			var rock := Color("8d8578")
			Props.box(n, Vector3(8.0, 0.12, 6.0), Vector3(0, 0.06, 0), rock.darkened(0.25))
			Walls.block(n, Vector3(8.0, 3.6, 0.6), Vector3(0, 1.8, -3.0), 0.0, rock)
			for x: float in [-4.0, 4.0]:
				Walls.block(n, Vector3(0.6, 3.6, 6.0), Vector3(x, 1.8, 0), 0.0, rock.darkened(0.1))
			for side: float in [-1.0, 1.0]:
				var door := Node3D.new()
				door.position = Vector3(side * 2.8, 0, 3.0)
				n.add_child(door)
				for i in 5:
					Props.box(door, Vector3(0.09, 2.8, 0.09), Vector3(-0.9 + i * 0.45, 1.4, 0), Color("3a3a40"))
				for y: float in [0.3, 2.6]:
					Props.box(door, Vector3(2.1, 0.1, 0.1), Vector3(0, y, 0), Color("3a3a40"))
				_falls(door)
			var torch := OmniLight3D.new()
			torch.light_color = Color(1.0, 0.75, 0.45)
			torch.light_energy = 1.2
			torch.omni_range = 7.0
			torch.position = Vector3(0, 2.8, 0)
			n.add_child(torch)
		"sheet":          # a great sheet let down by its four corners, full of all manner of creatures
			Props.box(n, Vector3(7.0, 0.12, 7.0), Vector3(0, 4.0, 0), Color("f6f3ea"))
			for x: float in [-3.4, 3.4]:
				for z: float in [-3.4, 3.4]:
					Props.box(n, Vector3(0.07, 6.0, 0.07), Vector3(x, 7.0, z), Color("e8d9a8"))
			for i in 14:
				var fur := Color.from_hsv(fposmod(i * 0.23, 1.0), 0.35, 0.65)
				var at := Vector3(-2.6 + (i % 5) * 1.3, 4.35, -2.2 + (i / 5) * 1.7)
				Props._blob(n, at, Vector3(0.42, 0.3, 0.55), Props.mat(fur, 0.9))
				Props._blob(n, at + Vector3(0, 0.3, 0.45), Vector3(0.2, 0.2, 0.2), Props.mat(fur.darkened(0.1), 0.9))
		"lampstands":          # seven golden candlesticks in a half circle
			for i in 7:
				var a := PI * (0.12 + i * 0.127)
				var at := Vector3(cos(a) * 5.5, 0, -sin(a) * 4.0)
				_column(n, at, 1.8, Color("e0b23c")).scale = Vector3(0.3, 1.0, 0.3)
				var flame := Props._blob(n, at + Vector3(0, 2.05, 0), Vector3(0.16, 0.28, 0.16), Props.mat(Color("ffd070"), 0.4, 2.5))
				flame.visible = true
			var glow := OmniLight3D.new()
			glow.light_color = Color(1.0, 0.85, 0.55)
			glow.light_energy = 2.0
			glow.omni_range = 14.0
			glow.position = Vector3(0, 3.0, -1.0)
			n.add_child(glow)
		"throne":          # steps, a golden seat filled with light, a rainbow round about it and a sea like glass before it
			for i in 3:
				Props.box(n, Vector3(9.0 - i * 2.0, 0.4, 6.0 - i * 1.4), Vector3(0, 0.2 + i * 0.4, 0), Color("f4efe2"))
			Props.box(n, Vector3(2.4, 0.5, 1.6), Vector3(0, 1.5, -0.4), Color("e0b23c"))
			Props.box(n, Vector3(2.4, 3.2, 0.4), Vector3(0, 3.0, -1.2), Color("e0b23c"))
			Props._blob(n, Vector3(0, 2.7, -0.5), Vector3(0.9, 1.2, 0.5), Props.mat(Color("fff6d8"), 0.3, 3.0))
			var bands: Array[Color] = [Color("e8534a"), Color("f29b3a"), Color("f4d94a"), Color("5ec26a"), Color("4aa3e0"), Color("6a5ad0"), Color("a65ac8")]
			for i in bands.size():
				for k in 24:
					var a := PI * (k + 0.5) / 24.0
					var r := 7.0 - i * 0.28
					var bit := Props.box(n, Vector3(0.28, r * PI / 23.0, 0.2), Vector3(cos(a) * r, sin(a) * r + 0.3, -2.2), bands[i])
					bit.material_override = Props.mat(bands[i], 0.4, 0.9)
					bit.rotation.z = a
			Props.box(n, Vector3(16.0, 0.06, 7.0), Vector3(0, 0.05, 7.5), Color("bfe4f0"))
			var shine := OmniLight3D.new()
			shine.light_color = Color(1.0, 0.93, 0.7)
			shine.light_energy = 3.0
			shine.omni_range = 22.0
			shine.position = Vector3(0, 4.0, 1.5)
			n.add_child(shine)
		"newcity":          # the holy city (royal.gd)
			Royal.city(n)
		"goldstreet":          # its street of gold, the river of life and the trees of life
			Royal.street(n, float(o.get("long", 60.0)))
		"tabernacle":
			Exodus.fence(n, Vector3.ZERO, 16.0, 22.0)
			Props.tent(n, Vector3(0, 0, -5), PI, Color("8a4a6a"))
			Exodus.altar(n, Vector3(0, 0, 4))
			_reground(n)
		"ark":
			Exodus.ark(n, Vector3.ZERO)
		"idol":
			n.scale = Vector3.ONE * float(o.get("size", 1.0))
			var col := Color(String(o.get("col", "d4a63a")))
			Props.box(n, Vector3(2.4, 0.8, 2.4), Vector3(0, 0.4, 0), Color("6f6a60"))
			_falls(Props.box(n, Vector3(0.9, 2.4, 0.6), Vector3(0, 2.0, 0), col))
			_falls(Props.box(n, Vector3(0.7, 0.7, 0.6), Vector3(0, 3.6, 0), col.lightened(0.1)))
			for x in [-0.75, 0.75]:
				_falls(Props.box(n, Vector3(0.35, 1.5, 0.35), Vector3(x, 2.4, 0), col.darkened(0.1)))
		"stones":
			var count := int(o.get("n", 12))
			for i in count:
				var a := i * TAU / count
				Props._blob(n, Vector3(cos(a) * 3.0, 0.7, sin(a) * 3.0), Vector3(0.45, 0.75, 0.4), Props.mat(Color("9a948a").darkened((i % 3) * 0.08), 0.9))
		"tree":
			var s := float(o.get("size", 1.0))
			Props.box(n, Vector3(0.7, 3.4, 0.7) * s, Vector3(0, 1.7 * s, 0), Color("6b4a2e"))
			for i in 7:
				var a := i * 0.9
				Props._blob(n, Vector3(cos(a) * 1.4, 3.8 + (i % 3) * 0.5, sin(a) * 1.4) * s, Vector3(1.5, 1.1, 1.5) * s, Props.mat(Color(String(o.get("col", "3f7a2e"))).darkened((i % 3) * 0.08), 0.9))
		"field":
			for i in int(o.get("n", 26)):
				var a := i * 2.4
				var r := 1.5 + sqrt(float(i)) * 1.9
				var p := Vector3(cos(a) * r, 0, sin(a) * r)
				p.y = Kit.Terrain.height(n.position.x + p.x, n.position.z + p.z) - n.position.y
				for k in 5:
					var s := Props.box(n, Vector3(0.05, 0.9, 0.05), p + Vector3(cos(k * 1.3) * 0.2, 0.45, sin(k * 1.3) * 0.2), Color("dcb54e"))
					s.rotation = Vector3(sin(k + i) * 0.2, 0, cos(k + i) * 0.2)
		"vineyard":
			for x in 4:
				for z in 5:
					var p := Vector3(x * 2.6 - 3.9, 0, z * 2.2 - 4.4)
					p.y = Kit.Terrain.height(n.position.x + p.x, n.position.z + p.z) - n.position.y
					Props.box(n, Vector3(0.12, 1.2, 0.12), p + Vector3(0, 0.6, 0), Color("5a3f26"))
					Props._blob(n, p + Vector3(0, 1.25, 0), Vector3(0.75, 0.45, 0.6), Props.mat(Color("4d7a2a"), 0.9))
					Props._blob(n, p + Vector3(0.3, 0.9, 0.3), Vector3(0.16, 0.24, 0.16), Props.mat(Color("5a2a72"), 0.6, 0.15))
		"cave":
			for i in 16:
				var a := PI * (0.12 + 0.76 * i / 15.0)
				Props._blob(n, Vector3(cos(a) * 4.2, sin(a) * 3.6, -1.0 - (i % 3)), Vector3(1.9, 1.7, 2.6), Props.mat(Color("6e6254").darkened((i % 4) * 0.06), 1.0))
			Props._blob(n, Vector3(0, 0.6, -3.2), Vector3(3.6, 3.0, 0.5), Props.mat(Color("0d0a08"), 1.0))
		"rock":
			for i in 5:
				Props._blob(n, Vector3((i - 2) * 1.0, 0.8 + (i % 2) * 0.5, (i % 3) * 0.6), Vector3(1.3, 1.2 + (i % 2) * 0.5, 1.2), Props.mat(Color("8a8070").darkened((i % 3) * 0.08), 1.0))
		"pole":          # the serpent of brass lifted up on a pole
			Props.box(n, Vector3(0.18, 4.4, 0.18), Vector3(0, 2.2, 0), Color("6a4a2a"))
			var brass := Props.mat(Color("c98a3a"), 0.25, 0.9)
			for i in 26:
				var t := i / 25.0
				Props._blob(n, Vector3(cos(t * 11.0) * 0.3, 2.4 + t * 2.0, sin(t * 11.0) * 0.3), Vector3.ONE * (0.09 + 0.05 * t), brass)
		"pit":
			Kit.pit(n, Vector3.ZERO)
			_reground(n)
		"gate":
			Royal.gate(n)
		"market":
			for i in 4:
				var a := i * TAU / 4.0
				City.stall(n, Vector3(cos(a) * 6.0, 0, sin(a) * 6.0), -a, [Color("b8402e"), Color("2e6ab8"), Color("d6a52a"), Color("3a8a52")][i])
		"feast":
			City.feast(n, Vector3.ZERO, 0.0)
		"palace":
			Royal.palace(n, 1.35)
			_reground(n)

func _column(n: Node3D, at: Vector3, high: float, col: Color) -> Node3D:
	var c := CylinderMesh.new()
	c.top_radius = 0.4
	c.bottom_radius = 0.5
	c.height = high
	var mi := Props._part(n, c, at + Vector3(0, high * 0.5, 0), Props.mat(col, 0.8))
	return mi

## Some builders take world positions and return pieces at ground height: bring those back to sit under this place's node.
func _reground(n: Node3D) -> void:
	for c: Node in n.get_children():
		var m := c as Node3D
		if m != null:
			m.position.y = Kit.Terrain.height(n.position.x + m.position.x, n.position.z + m.position.z) - n.position.y
