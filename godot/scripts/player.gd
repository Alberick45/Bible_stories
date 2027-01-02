extends CharacterBody3D
## Third-person player: WASD to move, right-mouse drag to orbit, wheel to zoom. Mixamo character + animations
## (shared with NPCs through rig.gd). Also: wading/swimming/diving in lakes, breath and lives (drowning).

signal splashed(pos: Vector3, strength: float)
signal ripple(pos: Vector3)
signal underwater_changed(on: bool)
signal drowned

const Terrain := preload("res://scripts/terrain.gd")
const Rig := preload("res://scripts/rig.gd")
const ANIMS := ["idle", "walk", "run", "talk", "pray", "jump", "kick", "angry", "sleep", "standup", "wave", "punch"]
const ACTION_KEYS := {KEY_T: "talk", KEY_P: "pray", KEY_J: "jump", KEY_K: "kick", KEY_R: "angry"}
const SWIM_SPEED := 2.2
const WADE_FROM := 0.35
const SWIM_FROM := 1.25

@export var model_path := "res://assets/characters/adam.fbx"
var dress := {}   # optional clothing recolour (see Rig.dress) for the chapter's hero
@export var walk_speed := 2.8
@export var run_speed := 6.0
var drift := true  # slow cinematic camera drift while narration plays

var movement_enabled := true
var yaw := PI
var pitch := 0.28
var cam_distance := 6.5
var cam: Camera3D
var pivot: Node3D       # hips-height pivot: carries facing (yaw) and swim tilt (pitch)
var model: Node3D
var anim: AnimationPlayer
var water: Node3D       # set by the chapter (null / invisible = no swimming)

# water / survival
var lives := 3
var breath := 1.0
var swimming := false
var wading := false
var diving := false
var cam_under := false
var drowning := false
var last_safe := Vector3.ZERO

var _current_anim := ""
var _forced := ""
var _action_until := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _was_wet := false
var _ripple_t := 0.0
var _safe_t := 0.0
var _t := 0.0
var deep_t := 0.0

func _ready() -> void:
	floor_snap_length = 0.7          # stay glued to slopes going downhill
	floor_max_angle = deg_to_rad(55.0)
	floor_constant_speed = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	cam = Camera3D.new()
	cam.fov = 60
	cam.far = 1500
	add_child(cam)
	cam.top_level = true
	cam.current = true

	pivot = Node3D.new()
	pivot.position.y = 0.9
	add_child(pivot)
	_load_model()
	last_safe = global_position

func _load_model() -> void:
	var packed: Variant = load(Rig.resolve(model_path))
	if packed == null:
		var m := MeshInstance3D.new()
		m.mesh = CapsuleMesh.new()
		pivot.add_child(m)
		model = m
		return
	model = packed.instantiate()
	pivot.add_child(model)
	Rig.fit(model, 1.8)
	if not dress.is_empty():
		Rig.dress(model, dress)
	model.position.y -= 0.9  # feet at the player's origin, hips at the pivot
	anim = Rig.animator(model, ANIMS)
	_play("idle")

# ---------------------------------------------------------------- animation control

func _play(name: String) -> void:
	if _forced != "":
		return
	if _action_until > 0.0 and name in ["idle", "walk", "run"]:
		return  # one-shot action still playing
	if anim and name != _current_anim and anim.has_animation(name):
		anim.play(name, 0.2)
		_current_anim = name

## One-shot actions from the action bar / keys (Talk, Pray, Jump, Kick, Angry).
func do_action(name: String) -> void:
	if not movement_enabled or not anim or not anim.has_animation(name) or swimming:
		return
	_action_until = min(anim.get_animation(name).length, 3.5)
	_current_anim = ""
	anim.play(name, 0.15)
	_current_anim = name
	if name == "jump" and is_on_floor():
		velocity.y = 5.5

## Story control (e.g. Adam's deep sleep): hold an animation until release_anim().
func force_anim(name: String, blend := 0.5) -> void:
	if anim and anim.has_animation(name):
		_forced = ""
		anim.play(name, blend)
		_current_anim = name
		_forced = name

func release_anim() -> void:
	_forced = ""
	_current_anim = ""
	_action_until = 0.0

func set_zoom(d: float) -> void:
	cam_distance = clamp(d, 2.5, 16.0)

func zoom_percent() -> int:
	return int(round(6.5 / cam_distance * 100.0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and ACTION_KEYS.has(event.keycode):
		do_action(ACTION_KEYS[event.keycode])
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * 0.005
		pitch = clamp(pitch + event.relative.y * 0.005, -0.2, 1.2)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_distance = max(2.5, cam_distance - 0.6)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_distance = min(16.0, cam_distance + 0.6)

# ---------------------------------------------------------------- movement / water

func _surface() -> float:
	return water.position.y if (water != null and water.visible) else -10000.0

func _physics_process(delta: float) -> void:
	_t += delta
	var gpos := global_position
	var ground := Terrain.height(gpos.x, gpos.z)
	var surf := _surface()
	var depth := surf - ground
	wading = depth > WADE_FROM and depth <= SWIM_FROM
	swimming = depth > SWIM_FROM and not drowning
	var wet := depth > WADE_FROM
	if wet and not _was_wet:
		splashed.emit(Vector3(gpos.x, surf, gpos.z), clamp(velocity.length() / 5.0, 0.3, 1.2))
	_was_wet = wet

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if (movement_enabled and not drowning) else Vector2.ZERO
	var basis_yaw := Basis(Vector3.UP, yaw)
	var dir := (basis_yaw * Vector3(input.x, 0, input.y)).normalized() if input.length() > 0.01 else Vector3.ZERO
	var running := Input.is_action_pressed("sprint")
	var speed := run_speed if running else walk_speed
	if swimming:
		speed = SWIM_SPEED * (1.4 if running else 1.0)
	elif wading:
		speed *= 0.65

	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	diving = swimming and movement_enabled and (Input.is_key_pressed(KEY_C) or Input.is_key_pressed(KEY_CTRL))
	# Treading water in the deep tires you out: after a few seconds you start to sink, so head for the shore.
	if swimming and depth > 2.4:
		deep_t += delta
	else:
		deep_t = max(0.0, deep_t - delta * 2.5)
	if swimming:
		floor_snap_length = 0.0
		var sink: float = clamp((deep_t - 5.0) * 0.45, 0.0, 3.5)
		var want_y: float = max(ground + 0.05, surf - 4.5) if diving else max(ground + 0.05, surf - 1.25 - sink)  # chest at the surface
		velocity.y = clamp((want_y - gpos.y) * 3.0, -2.5, 2.5)
	else:
		floor_snap_length = 0.7
		if not is_on_floor():
			velocity.y -= _gravity * delta * (0.55 if wading else 1.0)
		elif velocity.y < 0.0:
			velocity.y = 0.0
	move_and_slide()

	if _action_until > 0.0:
		_action_until -= delta
		if _action_until <= 0.0:
			_current_anim = ""

	_update_pose(dir, speed, running, delta)
	_update_breath(surf, delta)
	if (wading or swimming) and dir != Vector3.ZERO:
		_ripple_t -= delta
		if _ripple_t <= 0.0:
			_ripple_t = 0.35
			ripple.emit(Vector3(global_position.x, surf, global_position.z))

	if is_on_floor() and not wet and not drowning:
		_safe_t -= delta
		if _safe_t <= 0.0:
			_safe_t = 0.5
			last_safe = global_position

	if not movement_enabled and drift and _forced == "":
		yaw -= delta * 0.035
	_update_camera(delta, surf)

func _update_pose(dir: Vector3, speed: float, running: bool, delta: float) -> void:
	var tilt := 0.0
	if dir != Vector3.ZERO and movement_enabled:          # walking off ends a gesture or story pose, never a slide
		if _forced != "":
			release_anim()
		elif _action_until > 0.0 and _current_anim != "jump":
			_action_until = 0.0
			_current_anim = ""
	if dir != Vector3.ZERO:
		var target := atan2(dir.x, dir.z)
		pivot.rotation.y = lerp_angle(pivot.rotation.y, target, clamp(delta * 12.0, 0.0, 1.0))
		if swimming:
			tilt = deg_to_rad(72.0)
			_play("walk")
			if anim:
				anim.speed_scale = 1.7 if not diving else 1.3
		else:
			_play("run" if (running and not wading) else "walk")
			if anim:
				anim.speed_scale = 1.15 if (running and not wading) else 1.6
	else:
		if swimming:
			tilt = deg_to_rad(8.0)
		_play("idle")
		if anim:
			anim.speed_scale = 1.0
	if _forced != "" and anim:
		anim.speed_scale = 1.0
	if diving:
		tilt = deg_to_rad(80.0)
	pivot.rotation.x = lerp_angle(pivot.rotation.x, tilt, clamp(delta * 5.0, 0.0, 1.0))
	pivot.position.y = 0.9 + (sin(_t * 2.2) * 0.05 if swimming else 0.0)

func _update_breath(surf: float, delta: float) -> void:
	var head_under := swimming and (global_position.y + 1.55 < surf)
	if head_under:
		breath = max(0.0, breath - delta / 14.0)
	else:
		breath = min(1.0, breath + delta / 2.5)
	if breath <= 0.0 and not drowning:
		drowning = true
		movement_enabled = false
		drowned.emit()

## Called by the chapter after the "swept under" fade: back to the last safe shore with a full breath.
func respawn() -> void:
	global_position = last_safe + Vector3(0, 0.3, 0)
	velocity = Vector3.ZERO
	breath = 1.0
	drowning = false
	swimming = false
	movement_enabled = true
	pivot.rotation.x = 0.0

func _update_camera(delta: float, surf: float) -> void:
	var focus := global_position + Vector3(0, 1.5 if not swimming else 0.9, 0)
	var offset := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * cam_distance
	var target_pos := focus + offset
	var ray := PhysicsRayQueryParameters3D.create(focus, target_pos)          # walls and houses: stop short of them, never inside
	ray.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		var near: Vector3 = hit["position"]
		if focus.distance_to(near) < 3.0:          # no room behind: look down from above instead of into the back of a head
			target_pos = focus + Vector3(sin(yaw) * 1.6, cam_distance * 1.15, cos(yaw) * 1.6)
		else:
			target_pos = near + (focus - near).normalized() * 0.35
	# Keep the camera above the terrain so it never dips under the ground / grass.
	target_pos.y = max(target_pos.y, Terrain.height(target_pos.x, target_pos.z) + 0.7)
	cam.global_position = cam.global_position.lerp(target_pos, clamp(delta * 10.0, 0.0, 1.0))
	cam.look_at(focus, Vector3.UP)
	var under := cam.global_position.y < surf and water != null and water.visible
	if under != cam_under:
		cam_under = under
		underwater_changed.emit(under)
