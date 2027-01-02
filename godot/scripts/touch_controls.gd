extends CanvasLayer
## On-screen controls for phones and tablets: a floating joystick (left), drag to look (right), and a jump button.
## Only shown on touch devices (or with the --touch launch flag). Taps still reach the HUD buttons and the story panel.

var player: Node
var _stick_id := -1
var _look_id := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO
var _look_start := Vector2.ZERO
var _look_active := false
var _jump_id := -1
var _draw_ctl: Control

const RADIUS := 78.0

static func wanted() -> bool:
	return DisplayServer.is_touchscreen_available() or OS.has_feature("web_android") or OS.has_feature("web_ios") or "--touch" in OS.get_cmdline_user_args() or "--touch" in OS.get_cmdline_args()

func _ready() -> void:
	layer = 4
	_draw_ctl = Control.new()
	_draw_ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_draw_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_ctl.draw.connect(_paint)
	add_child(_draw_ctl)

func _size() -> Vector2:
	return get_viewport().get_visible_rect().size

func _stick_home() -> Vector2:
	var s := _size()
	return Vector2(350.0, s.y - 265.0)          # clear of the button column and above the story panel

func _jump_rect() -> Rect2:
	var s := _size()
	return Rect2(s.x - 160.0, s.y - 310.0, 100.0, 100.0)

func _paint() -> void:
	var base := _origin if _stick_id != -1 else _stick_home()
	_draw_ctl.draw_circle(base, RADIUS, Color(1, 1, 1, 0.10))
	_draw_ctl.draw_arc(base, RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.35), 2.5, true)
	_draw_ctl.draw_circle(base + _knob, 34.0, Color(1, 1, 1, 0.38 if _stick_id != -1 else 0.2))
	var jr := _jump_rect()
	var c := jr.get_center()
	_draw_ctl.draw_circle(c, 46.0, Color(1, 1, 1, 0.22 if _jump_id != -1 else 0.10))
	_draw_ctl.draw_arc(c, 46.0, 0.0, TAU, 32, Color(1, 1, 1, 0.35), 2.5, true)
	_draw_ctl.draw_polyline(PackedVector2Array([c + Vector2(-14, 6), c + Vector2(0, -8), c + Vector2(14, 6)]), Color(1, 1, 1, 0.7), 3.5, true)

func _input(event: InputEvent) -> void:
	if player == null:
		return
	var s := _size()
	if event is InputEventScreenTouch:
		var p: Vector2 = event.position
		if event.pressed:
			if _jump_rect().grow(18.0).has_point(p) and _jump_id == -1:
				_jump_id = event.index
				player.do_action("jump")
			elif p.x < s.x * 0.42 and p.y > s.y * 0.35 and _stick_id == -1:
				_stick_id = event.index
				_origin = p
				_knob = Vector2.ZERO
			elif p.x > s.x * 0.42 and _look_id == -1:
				_look_id = event.index
				_look_start = p
				_look_active = false
		else:
			if event.index == _stick_id:
				_stick_id = -1
				_set_move(Vector2.ZERO)
			elif event.index == _look_id:
				_look_id = -1
			elif event.index == _jump_id:
				_jump_id = -1
		_draw_ctl.queue_redraw()
	elif event is InputEventScreenDrag:
		var p: Vector2 = event.position
		if event.index == _stick_id:
			var d := p - _origin
			if d.length() > RADIUS:
				d = d.normalized() * RADIUS
			_knob = d
			_set_move(d / RADIUS)
			_draw_ctl.queue_redraw()
		elif event.index == _look_id:
			if not _look_active and p.distance_to(_look_start) > 14.0:
				_look_active = true
			if _look_active:
				player.yaw -= event.relative.x * 0.006
				player.pitch = clamp(player.pitch + event.relative.y * 0.006, -0.2, 1.2)

func _set_move(v: Vector2) -> void:
	_axis("move_left", "move_right", v.x)
	_axis("move_forward", "move_back", v.y)
	if v.length() > 0.92:
		Input.action_press("sprint")
	else:
		Input.action_release("sprint")

func _axis(neg: String, pos: String, v: float) -> void:
	if v < -0.2:
		Input.action_press(neg, clamp(-v, 0.0, 1.0))
		Input.action_release(pos)
	elif v > 0.2:
		Input.action_press(pos, clamp(v, 0.0, 1.0))
		Input.action_release(neg)
	else:
		Input.action_release(neg)
		Input.action_release(pos)
