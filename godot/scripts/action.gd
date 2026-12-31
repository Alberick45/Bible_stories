extends CanvasLayer
## A moment the player carries out themselves, in place of watching it happen.
##   "sling" / "bow": aim with the mouse, finger or arrow keys, then click, tap, S or Space to let fly. A miss is no
##                    failure: try again, and each try God guides it a little more, so the third one always strikes home.
##   "strike":        press again and again to put all your strength into it (shouting, blowing the trumpet).
##   "push", "wrestle", "roll", "haul": the same, but seen close up, with your hands on the pillars, the man, the stone or
##                    the net, and the thing giving way a little more with every effort.
##   "raise":         hold your hands up (a rod over the sea, prayer on a hill).   "smite": strike with the rod or mantle.
##   "build"/"hammer": lay stones or nail timber, and the work grows with every press.   "dip": go under the water.
##   "draw"/"lower":  haul someone up out of a pit, or let a friend down on ropes.
## The story goal it stands for has one hidden marker; finishing the action collects it, so the chapter carries on just
## as if the player had walked there (which is also how tests/smoke.gd completes it).

const Terrain := preload("res://scripts/terrain.gd")
const Ages := preload("res://scripts/ages.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Props := preload("res://scripts/props.gd")
const TOUCH := preload("res://scripts/touch_controls.gd")
const GOLD := Color(1.0, 0.85, 0.45)

var ch: Node
var kind := "sling"
var target: Node3D
var _marker: Node3D
var _aim := Vector2.ZERO
var _sight: Control
var _hint: Label
var _bar: ProgressBar
var _misses := 0
var _power := 0.0
var _flying := false
var _done := false
var _t := 0.0
var _easy := false
var _old_offset := 0.0
var stand := 0.0          # how far in front of a place to stand for "strike"
var _sticks: Array[Node] = []
var _cine: Camera3D          # a camera of its own, set inside the scene
var _was: Camera3D
var _posed: Array[Node3D] = []
var _rest_at := Vector3.ZERO          # where the thing being struggled with started
var _rest_turn := Vector3.ZERO
var _mid := Vector3.ZERO
var _net: Node3D
var _pieces: Array[Node3D] = []          # stones or planks, shown one by one as the work goes on
var _ropes: Array[MeshInstance3D] = []
var _bed: Node3D
var _rod: Node3D
var _pool: MeshInstance3D
var _light: OmniLight3D
var _front := Vector3(0, 0, -1)
var _home := Vector3.ZERO          # where the player stood when the work began

const CLOSE := ["push", "wrestle", "roll", "haul", "raise", "smite", "build", "hammer", "draw", "lower", "basket", "dip"]
const KEPT := ["build", "hammer", "dip"]          # what is done stays done: the bar never slips back
const DOING := {"push": "Push!", "wrestle": "Hold on!", "roll": "Roll it away!", "haul": "Pull in the net!",
	"raise": "Lift your hands!", "smite": "Strike!", "build": "Lay the stones!", "hammer": "Nail the timber!",
	"draw": "Pull the ropes!", "lower": "Let him down gently!", "basket": "Let the basket down!", "dip": "Dip under the water!"}

static func open(chapter: Node, how: String, at: Node3D, marker: Node3D, stand_off := 0.0) -> CanvasLayer:
	var a: CanvasLayer = load("res://scripts/action.gd").new()
	a.ch = chapter
	a.kind = how
	a.target = at
	a._marker = marker
	a.stand = stand_off
	chapter.add_child(a)
	return a

func _aiming() -> bool:
	return kind == "sling" or kind == "bow"

func _ready() -> void:
	layer = 6
	var band := Ages.current()
	_easy = band == "lambs" or band == "sprouts"          # the littlest ones never miss
	ch.player.movement_enabled = false
	for c: Node in ch.get_children():
		if c.get_script() == TOUCH:          # the joystick would swallow the aiming finger
			c.set("visible", false)
			c.process_mode = Node.PROCESS_MODE_DISABLED
			_sticks.append(c)
	_rest_at = target.position
	_rest_turn = target.rotation
	if CLOSE.has(kind):
		_stage_close()
	else:
		_face_target()
	_hint = Label.new()
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -196.0
	_hint.offset_bottom = -162.0
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 24)
	_hint.add_theme_color_override("font_color", GOLD)
	_hint.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	_hint.add_theme_constant_override("outline_size", 10)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	if _aiming():
		_hint.text = "Aim with the mouse or your finger.  Click, tap, S or Space to %s!" % ("shoot" if kind == "bow" else "sling")
		_aim = get_viewport().get_visible_rect().size * Vector2(0.5, 0.42)
		_sight = Control.new()
		_sight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sight.draw.connect(_draw_sight)
		add_child(_sight)
	else:
		_hint.text = String(DOING.get(kind, "")) + "  Press S or Space, click or tap, again and again!"
		_bar = ProgressBar.new()
		_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		_bar.offset_left = -220.0
		_bar.offset_right = 220.0
		_bar.offset_top = -154.0
		_bar.offset_bottom = -124.0
		_bar.show_percentage = false
		_bar.add_theme_stylebox_override("background", _box(Color(0.08, 0.05, 0.03, 0.85)))
		_bar.add_theme_stylebox_override("fill", _box(GOLD))
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_bar)

func _box(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(8)
	s.set_border_width_all(2)
	s.border_color = Color(0.1, 0.05, 0.02)
	return s

## For chapters with their own script: the goal now showing is done by hand at this spot, not by walking to a marker.
static func take_over(chapter: Node, how: String, spot: Vector3, stand_off := 0.0) -> void:
	chapter.goal_override = {"points": [Vector3(spot.x, -80.0, spot.z)], "kind": "none"}
	var tree := chapter.get_tree()
	for i in 6:
		await tree.process_frame
		if not is_instance_valid(chapter):
			return
		if not chapter.goal_markers.is_empty():
			var at := Node3D.new()
			chapter.add_child(at)
			at.global_position = spot
			open(chapter, how, at, chapter.goal_markers[0], stand_off)
			return

## Stand the player a fair distance off, facing what is to be struck, with the camera looking over one shoulder.
func _face_target() -> void:
	var player: Node3D = ch.player
	var back := player.global_position - target.global_position
	back.y = 0.0
	var gap := back.length()
	back = back / gap if gap > 0.5 else Vector3(0, 0, 1)
	if _aiming():
		gap = clampf(gap, 12.0, 20.0)
	elif target.get("species") != null:          # wrestling: right up close
		gap = 2.6
	else:          # a house or a city: square on to its front
		back = Vector3(0, 0, 1)
		gap = stand
	var at := target.global_position + back * gap
	at.y = maxf(Terrain.height(at.x, at.z), target.global_position.y - 1.0) + 0.3
	player.global_position = at
	ch.player.yaw = atan2(back.x, back.z) + (0.5 if target.get("species") != null and not _aiming() else 0.0)
	ch.player.pitch = 0.2 if _aiming() else 0.34
	ch.player.cam_distance = 5.5
	ch.player.pivot.rotation.y = atan2(-back.x, -back.z)
	var cam := get_viewport().get_camera_3d()
	if cam != null and _aiming():
		_old_offset = cam.h_offset
		cam.h_offset = 1.1          # look past the player, not through them

## Close work: put the player right at it, hands and all, and look on from inside the scene.
func _stage_close() -> void:
	var player: Node3D = ch.player
	var spot := target.global_position
	var front := Vector3(0, 0, 1)
	var eye := Vector3(0, 1.8, 5.0)
	var look := Vector3(0, 1.2, 0)
	match kind:
		"push":          # between the two middle pillars, one hand on each
			_stand(player, spot + Vector3(0, 0.15, 1.0), front)
			_pose(player, "out")
			eye = Vector3(0.0, 2.2, 6.0)
			look = Vector3(0, 2.0, 0.6)
		"wrestle":          # chest to chest, seen from the side
			var from := spot - player.global_position
			front = Vector3(from.x, 0, from.z).normalized() if Vector2(from.x, from.z).length() > 0.3 else Vector3(0, 0, 1)
			var beast := target.get("species") != null
			_mid = spot - front * (0.6 if beast else 0.4)
			_stand(player, spot - front * (1.08 if beast else 0.76), front)
			if beast:          # it rears up at you, face to face
				target.rotation.y = atan2(-front.x, -front.z)
			_pose(player, "reach")
			if not beast:
				_pose(target, "reach")
			var side := Vector3(-front.z, 0, front.x)
			eye = _mid - spot + side * 3.3 + Vector3(0, 1.5, 0)
			look = _mid - spot + Vector3(0, 1.0, 0)
		"roll":          # shoulder to the great stone
			_stand(player, spot + Vector3(-1.56, 0.0, 0.15), Vector3(1, 0, 0))
			_pose(player, "reach")
			eye = Vector3(-0.6, 2.0, 5.6)
			look = Vector3(0, 1.1, 0)
		"haul":          # at the side of the ship, hauling in
			_stand(player, spot + Vector3(2.4, 1.25, 1.0), Vector3(1, 0, 0))
			_pose(player, "reach")
			eye = Vector3(7.5, 3.8, 6.5)
			look = Vector3(3.0, 1.0, 1.0)
			_net = _netful()
			ch.add_child(_net)
			_net.global_position = spot + Vector3(4.2, -0.9, 1.0)
		"raise", "smite", "build", "hammer":
			var here := player.global_position
			var to := Vector3(spot.x - here.x, 0, spot.z - here.z)
			_front = to.normalized() if to.length() > 0.5 else Vector3(0, 0, -1)
			var side := Vector3(-_front.z, 0, _front.x)
			var gap := stand
			if gap <= 0.0 and kind != "raise":
				gap = 1.7 if kind == "smite" else 2.0
			if gap > 0.0:
				here = spot - _front * gap
			_stand(player, here, _front)
			here = player.global_position
			if kind == "raise":
				_pose(player, "up")
				_rod = _stick(Vector3(0.06, 0.06, 1.5), Color("7a5230"))
				_rod.global_position = here + Vector3(0, 2.3, 0)
				_rod.rotation.y = atan2(side.x, side.z)
				_light = OmniLight3D.new()
				_light.light_color = GOLD
				_light.light_energy = 0.0
				_light.omni_range = 9.0
				ch.add_child(_light)
				_light.global_position = here + Vector3(0, 3.4, 0)
				eye = here - _front * 4.4 + side * 2.4 + Vector3(0, 5.0, 0) - spot
				look = here + _front * 2.5 + Vector3(0, 1.3, 0) - spot
			else:
				_pose(player, "reach")
				eye = here + side * 3.8 - _front * 1.4 + Vector3(0, 2.0, 0) - spot
				look = here + _front * 1.1 + Vector3(0, 0.9, 0) - spot
				if kind == "smite":
					_rod = Node3D.new()
					ch.add_child(_rod)
					_rod.global_position = here + _front * 0.45 + Vector3(0, 1.3, 0)
					_rod.rotation.y = atan2(_front.x, _front.z)
					var shaft := Props.box(_rod, Vector3(0.07, 0.07, 1.5), Vector3(0, 0, 0.6), Color("7a5230"))
					shaft.material_override = Props.mat(Color("7a5230"), 0.9)
					_rod.rotation.x = -0.9
				else:
					_lay_out(spot, side)
		"dip":
			_stand(player, spot, front)
			_home = player.global_position
			_pool = _river(Vector3(_home.x, _home.y + 0.55, _home.z))
			eye = Vector3(3.6, 2.4, 4.6)
			look = Vector3(0, 0.8, 0)
		"draw":          # someone far down: up they come, hand over hand
			var from := Vector3(player.global_position.x - spot.x, 0, player.global_position.z - spot.z)
			var out := from.normalized() if from.length() > 0.5 else Vector3(0, 0, 1)
			_front = -out
			var rim := spot + out * 3.2
			rim.y = Terrain.height(rim.x, rim.z)
			_stand(player, rim, _front)
			_pose(player, "reach")
			var up := maxf(rim.y - spot.y, 1.0)
			eye = out * 3.6 + Vector3(-out.z, 0, out.x) * 2.0 + Vector3(0, up + 8.0, 0)
			look = Vector3(0, up * 0.5, 0)
			_ropes = [_rope(), _rope()]
		"lower", "basket":          # up on the beams, letting the bed (or a man in a basket) down between them
			var wood := Color("7a5230")
			for x: float in [-1.6, 1.6]:
				for z: float in [-1.6, 1.6]:
					_stick(Vector3(0.22, 3.6, 0.22), wood).global_position = spot + Vector3(x, 1.8, z)
				_stick(Vector3(0.9, 0.24, 3.6), Color("8f7a58")).global_position = spot + Vector3(x * 1.05, 3.7, 0)
			_bed = Node3D.new()
			ch.add_child(_bed)
			if kind == "basket":
				var weave := Props.mat(Color("9a7440"), 1.0)
				var tub := CylinderMesh.new()
				tub.top_radius = 0.75
				tub.bottom_radius = 0.55
				tub.height = 0.8
				Props._part(_bed, tub, Vector3(0, 0.4, 0), weave)
				Props.box(_bed, Vector3(0.45, 0.6, 0.32), Vector3(0, 0.95, 0), Color("7a3a2a"))
				Props._blob(_bed, Vector3(0, 1.45, 0), Vector3(0.19, 0.2, 0.19), Props.mat(Color("a8744c"), 0.8))
			else:
				Props.box(_bed, Vector3(1.0, 0.14, 1.9), Vector3.ZERO, Color("c8b890"))
				Props.box(_bed, Vector3(0.5, 0.26, 1.1), Vector3(0, 0.2, 0.15), Color("6a8a9a"))
				Props._blob(_bed, Vector3(0, 0.26, -0.65), Vector3(0.19, 0.19, 0.19), Props.mat(Color("a8744c"), 0.8))
			_bed.global_position = spot + Vector3(0, 3.6, 0)
			_home = spot + Vector3(-1.75, 3.85, 0)
			player.global_position = _home
			ch.player.pivot.rotation.y = PI * 0.5
			_pose(player, "reach")
			_ropes = [_rope(), _rope()]
			eye = Vector3(2.6, 4.6, 7.0)
			look = Vector3(-0.2, 2.4, 0)
	_was = get_viewport().get_camera_3d()
	_cine = Camera3D.new()
	_cine.fov = 62.0
	ch.add_child(_cine)
	var seat := spot + eye
	seat.y = maxf(seat.y, Terrain.height(seat.x, seat.z) + 1.2)          # never under the ground
	_cine.global_position = seat
	_cine.look_at(spot + look)
	_cine.make_current()

func _stand(who: Node3D, at: Vector3, facing: Vector3) -> void:
	var ground: float = Terrain.height(at.x, at.z)
	at.y = maxf(at.y, ground + 0.05)
	who.global_position = at
	ch.player.velocity = Vector3.ZERO
	ch.player.pivot.rotation.y = atan2(facing.x, facing.z)

## Water to stand in, where the scene has none of its own.
func _river(at: Vector3) -> MeshInstance3D:
	var water := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 7.0
	disc.bottom_radius = 7.0
	disc.height = 0.06
	water.mesh = disc
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.45, 0.6, 0.82)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.metallic = 0.3
	water.material_override = m
	ch.add_child(water)
	water.global_position = at
	return water

## A plain length of wood: part of the scene, taken away afterwards unless it is the work itself.
func _stick(size: Vector3, col: Color) -> Node3D:
	var holder := Node3D.new()
	ch.add_child(holder)
	Props.box(holder, size, Vector3.ZERO, col)
	_pieces.append(holder)
	return holder

func _rope() -> MeshInstance3D:
	var rope := MeshInstance3D.new()
	var line := CylinderMesh.new()
	line.top_radius = 0.035
	line.bottom_radius = 0.035
	line.height = 1.0
	rope.mesh = line
	rope.material_override = Props.mat(Color("b59a66"), 1.0)
	ch.add_child(rope)
	return rope

func _stretch(rope: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var along := b - a
	var y := along.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	rope.global_transform = Transform3D(Basis(x, y * along.length(), x.cross(y)), (a + b) * 0.5)

## The work to be done, laid out unseen: courses of stone, or a frame of planks.
func _lay_out(spot: Vector3, side: Vector3) -> void:
	var ground := Terrain.height(spot.x, spot.z)
	var turn := atan2(-side.z, side.x)
	for i in 20:
		var row := i / 4
		var piece: Node3D
		if kind == "build":
			var shade := Color("b7a27a").darkened(float((i * 7) % 5) * 0.05)
			piece = _stick(Vector3(0.86, 0.36, 0.5), shade)
			var along := (i % 4 - 1.5) * 0.9 + (0.22 if row % 2 == 1 else -0.22)
			piece.global_position = Vector3(spot.x, ground + 0.19 + row * 0.38, spot.z) + side * along
		else:
			piece = _stick(Vector3(3.6, 0.2, 0.14), Color("8a5a30").darkened(float(i % 3) * 0.08))
			piece.global_position = Vector3(spot.x, ground + 0.12 + i * 0.13, spot.z)
		piece.rotation.y = turn
		piece.visible = false

## A bulging net: loops of brown cord with the silver catch inside.
func _netful() -> Node3D:
	var net := Node3D.new()
	var cord := StandardMaterial3D.new()
	cord.albedo_color = Color(0.55, 0.42, 0.25)
	for i in 7:
		var ring := MeshInstance3D.new()
		var loop := TorusMesh.new()
		loop.inner_radius = 0.96
		loop.outer_radius = 1.0
		ring.mesh = loop
		ring.material_override = cord
		ring.rotation = Vector3(PI * 0.5, i * PI / 7.0, 0)
		ring.scale = Vector3(1.0, 1.0, 0.72)
		net.add_child(ring)
	var silver := StandardMaterial3D.new()
	silver.albedo_color = Color(0.78, 0.84, 0.9)
	silver.metallic = 0.6
	silver.roughness = 0.3
	for i in 36:
		var fish := MeshInstance3D.new()
		var body := SphereMesh.new()
		body.radius = 0.22
		body.height = 0.44
		body.radial_segments = 8
		body.rings = 4
		fish.mesh = body
		fish.material_override = silver
		fish.scale = Vector3(1.6, 0.5, 0.7)
		var turn := i * 2.399
		var out := 0.75 * sqrt(float(i) / 36.0)
		fish.position = Vector3(cos(turn) * out, -0.4 + (i % 5) * 0.14, sin(turn) * out)
		fish.rotation = Vector3(0, i * 1.7, sin(i * 2.1) * 0.5)
		net.add_child(fish)
	return net

## Hold a body in a pose: "out" spreads both arms wide, "reach" puts both hands forward.
func _pose(who: Node3D, how: String) -> void:
	for player: Node in who.find_children("*", "AnimationPlayer", true, false):
		(player as AnimationPlayer).active = false
	for found: Node in who.find_children("*", "Skeleton3D", true, false):
		var bones := found as Skeleton3D
		bones.reset_bone_poses()          # the figure's rest pose has its arms out
		if how == "reach" or how == "up":
			var axis := Vector3.UP if how == "reach" else Vector3.BACK
			var swing := -1.35 if how == "reach" else 1.2
			for side: Array in [["mixamorig_LeftArm", swing], ["mixamorig_RightArm", -swing]]:
				var i := bones.find_bone(side[0])
				if i < 0:
					continue
				var parent := bones.get_bone_global_rest(bones.get_bone_parent(i)).basis
				var turned: Basis = Basis(axis, float(side[1])) * bones.get_bone_global_rest(i).basis
				bones.set_bone_pose_rotation(i, (parent.inverse() * turned).get_rotation_quaternion())
	_posed.append(who)

## Everything gives way a little more as the strength builds; each effort shows in the bodies.
func _strain(delta: float) -> void:
	var f := _power / 100.0
	var shake := sin(_t * 31.0) * 0.015 * f
	match kind:
		"push":
			var pillars: Array = target.get_meta("pillars", [])
			for i in pillars.size():
				(pillars[i] as Node3D).rotation.z = (1.0 if i == 0 else -1.0) * (f * 0.09 + shake)
		"roll":
			target.position = _rest_at + Vector3(f * 2.3, 0, 0)
			for wheel: Node in target.get_children():          # it turns about its own middle, not about the ground
				(wheel as Node3D).basis = Basis(Vector3.BACK, -f * 1.6) * Basis(Vector3.RIGHT, PI * 0.5)
			(ch.player as Node3D).global_position.x = target.global_position.x - 1.56
		"wrestle":
			var turn := sin(_t * 0.9) * 0.9
			var axis := Vector3(sin(ch.player.pivot.rotation.y), 0, cos(ch.player.pivot.rotation.y))
			var sway := Vector3(-axis.z, 0, axis.x) * sin(_t * 2.6) * 0.14
			(ch.player as Node3D).global_position += (sway + axis * shake) * delta * 6.0
			target.rotation.x = (-0.55 if target.get("species") != null else 0.2) + sin(_t * 3.0) * 0.08 - (f * 0.25 if target.get("species") != null else 0.0)
			target.rotation.z = turn * 0.08
		"haul":
			_net.global_position.y = target.global_position.y - 0.9 + f * 2.2
		"raise":
			_light.light_energy = f * 3.0
		"draw":
			target.position.y = lerpf(_rest_at.y, _rest_at.y + maxf((ch.player as Node3D).global_position.y - _rest_at.y - 0.6, 0.0), f)
			var hands: Vector3 = (ch.player as Node3D).global_position + Vector3(0, 1.3, 0) + _front * 0.6
			for i in _ropes.size():
				_stretch(_ropes[i], hands, target.global_position + Vector3((i - 0.5) * 0.4, 1.2, 0))
		"lower", "basket":
			(ch.player as Node3D).global_position = _home
			_bed.global_position.y = target.global_position.y + 3.6 - f * 3.45
			for i in _ropes.size():
				var end := _bed.global_position + Vector3(0, 0.1, (i - 0.5) * 1.7)
				_stretch(_ropes[i], Vector3(end.x - 1.3 + i * 2.6, target.global_position.y + 3.9, end.z), end)
		"dip":
			(ch.player as Node3D).global_position.y = move_toward((ch.player as Node3D).global_position.y, _home.y, delta * 2.6)

func _draw_sight() -> void:
	var at := _point()
	var col := GOLD if not _flying else Color(GOLD, 0.35)
	_sight.draw_arc(at, 26.0, 0.0, TAU, 40, Color(0.1, 0.05, 0.02, 0.7), 6.0)
	_sight.draw_arc(at, 26.0, 0.0, TAU, 40, col, 3.0)
	for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_sight.draw_line(at + d * 12.0, at + d * 40.0, col, 3.0)
	_sight.draw_circle(at, 3.0, col)

## Where the sight is now: it drifts a little, like a sling being swung, so the moment of release matters.
func _point() -> Vector2:
	return _aim + Vector2(sin(_t * 2.3) * 22.0, sin(_t * 3.1) * 16.0) * (0.0 if _easy else 1.0)

func _process(delta: float) -> void:
	if _done:
		return
	if not is_instance_valid(_marker) or not is_instance_valid(target):          # finished from elsewhere
		_close()
		return
	_t += delta
	ch.player.movement_enabled = false
	ch.player.velocity = Vector3.ZERO
	if _aiming():
		var push := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
		_aim = (_aim + push * 420.0 * delta).clamp(Vector2.ZERO, get_viewport().get_visible_rect().size)
		_sight.queue_redraw()
	else:
		if not KEPT.has(kind):
			_power = maxf(0.0, _power - 9.0 * delta)
		_bar.value = _power
		if CLOSE.has(kind):
			_strain(delta)

func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	var go := false
	if event is InputEventMouseMotion:
		_aim = event.position
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_aim = event.position
		go = true
	elif event is InputEventKey and event.pressed and not event.echo:
		go = event.keycode == KEY_S or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER
	if not go:
		return
	get_viewport().set_input_as_handled()
	if _aiming():
		_loose()
	else:
		_heave()

## The height on the target that counts as struck: a giant's forehead, a beast's body.
func _heart() -> Vector3:
	var size := target.scale.y
	if target.get("species") != null:
		return target.global_position + Vector3(0, 0.8, 0)
	if size > 1.5:
		return target.global_position + Vector3(0, 1.7 * size, 0)
	return target.global_position + Vector3(0, 1.2, 0)

func _loose() -> void:
	if _flying:
		return
	_flying = true
	var cam := get_viewport().get_camera_3d()
	var goal := _heart()
	var sight := _point()
	var reach := 70.0 * (1.0 + _misses * 1.1)          # how near counts, growing with each try
	var hit := _easy or _misses >= 2 or (not cam.is_position_behind(goal) and sight.distance_to(cam.unproject_position(goal)) < reach)
	var from: Vector3 = (ch.player as Node3D).global_position + Vector3(0, 1.6, 0)
	var to := goal
	if not hit:
		to = cam.project_ray_origin(sight) + cam.project_ray_normal(sight) * (cam.global_position.distance_to(goal) + 4.0)
	var shot := MeshInstance3D.new()
	if kind == "bow":
		var shaft := CylinderMesh.new()
		shaft.top_radius = 0.03
		shaft.bottom_radius = 0.03
		shaft.height = 1.1
		shot.mesh = shaft
	else:
		var stone := SphereMesh.new()
		stone.radius = 0.14
		stone.height = 0.28
		shot.mesh = stone
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.82, 0.78, 0.7)
	m.emission_enabled = true
	m.emission = GOLD
	m.emission_energy_multiplier = 0.6 if _misses > 0 else 0.25
	shot.material_override = m
	ch.add_child(shot)
	shot.global_position = from
	if kind == "bow" and from.distance_to(to) > 0.5:
		shot.look_at(to)
		shot.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	ch.player.force_anim("kick", 0.1)
	var tw := shot.create_tween()
	tw.tween_method(func(t: float) -> void:
		shot.global_position = from.lerp(to, t) + Vector3(0, sin(t * PI) * 1.4, 0)
		, 0.0, 1.0, 0.75)
	tw.tween_callback(func() -> void:
		shot.queue_free()
		ch.player.release_anim()
		if hit:
			_win()
		else:
			_misses += 1
			_flying = false
			_hint.text = "So close! Try again - God is with you." if _misses == 1 else "Once more! God will guide it.")

func _heave() -> void:
	var step := 34.0 if _easy else 14.0
	if kind == "dip":          # seven times, as he was told
		step = 100.0 / 7.0 + 0.01
	_power = minf(100.0, _power + step)
	_bar.value = _power
	match kind:
		"build", "hammer":
			var shown := ceili(_power / 100.0 * 20.0)
			var laid := 0
			for piece: Node3D in _pieces:
				piece.visible = laid < shown
				laid += 1
			ch.player.force_anim("punch", 0.08)
		"smite":
			var tw := _rod.create_tween()
			tw.tween_property(_rod, "rotation:x", 0.35, 0.09)
			tw.tween_property(_rod, "rotation:x", -0.9, 0.18)
		"dip":
			(ch.player as Node3D).global_position.y = _home.y - 1.35
			Sfx.play_splash(ch, -4.0)
			_hint.text = "%d of 7" % roundi(_power / (100.0 / 7.0))
	if kind == "strike":          # a shout or a trumpet blast: the walls or the camp shudder
		ch.player.force_anim("kick", 0.08)
		var tw := target.create_tween()
		tw.tween_property(target, "position", _rest_at + Vector3(randf_range(-0.12, 0.12), 0, randf_range(-0.12, 0.12)), 0.05)
		tw.tween_property(target, "position", _rest_at, 0.08)
	if _power >= 100.0:
		ch.player.release_anim()
		_win()

func _win() -> void:
	_done = true
	Sfx.play_thunder(ch)
	var marker := _marker
	_close()
	if is_instance_valid(marker):
		ch.no_rest = true
		ch._on_marker_entered(ch.player, marker)

func _close() -> void:
	_done = true
	var cam := get_viewport().get_camera_3d()
	if cam != null and _aiming():
		cam.h_offset = _old_offset
	ch.player.movement_enabled = true
	ch.player.cam_distance = 6.5
	for c: Node in _sticks:
		c.set("visible", true)
		c.process_mode = Node.PROCESS_MODE_INHERIT
	for who: Node3D in _posed:
		if is_instance_valid(who):
			for player: Node in who.find_children("*", "AnimationPlayer", true, false):
				(player as AnimationPlayer).active = true
	if _net != null:
		_net.queue_free()
	if _rod != null:
		_rod.queue_free()
	if _light != null:
		_light.queue_free()
	if _bed != null:          # the friend is down: the frame and ropes go once it has been seen
		var bed := _bed
		ch.get_tree().create_timer(3.2).timeout.connect(func() -> void:
			if is_instance_valid(bed):
				bed.queue_free())
	for rope: MeshInstance3D in _ropes:
		rope.queue_free()
	if kind != "build" and kind != "hammer":          # what was built stays
		for piece: Node3D in _pieces:
			if is_instance_valid(piece):
				piece.queue_free()
	if kind == "dip":
		(ch.player as Node3D).global_position = _home
		var pool := _pool
		ch.get_tree().create_timer(3.2).timeout.connect(func() -> void:
			if is_instance_valid(pool):
				pool.queue_free())
	if is_instance_valid(target) and kind == "wrestle":
		target.rotation.x = _rest_turn.x
		target.rotation.z = _rest_turn.z
		if target.get("species") != null:
			target.rotation.y = _rest_turn.y
	if _cine != null:          # hold the close view a moment, to see it fall
		var cine := _cine
		var was := _was
		ch.get_tree().create_timer(3.2).timeout.connect(func() -> void:
			if is_instance_valid(was):
				was.make_current()
			if is_instance_valid(cine):
				cine.queue_free())
	queue_free()
