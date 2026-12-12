extends Node3D
## Behaviour for procedural animals: wander on the terrain, swing legs, birds circle and flap.

const Terrain := preload("res://scripts/terrain.gd")

var species := ""
var display_name := ""
var legs: Array = []
var wings: Array = []
var is_bird := false
var speed := 1.3
var radius := 14.0
var home := Vector3.ZERO
var discovered := false
var beacon: Node3D
var _target := Vector3.ZERO
var _timer := 0.0
var _walking := false
var _t := 0.0
var _phase := 0.0
var _bird_alt := 9.0
var flap := 1.0  # wing-beat rate factor (eagles are slow, ravens quick)
var scripted := false     # a chapter drives this bird along its own path (e.g. Noah's dove); only the wings are animated here
var _last_pos := Vector3.ZERO
var march_to := Vector3.ZERO   # set by a chapter to walk the animal somewhere (e.g. up the Ark's ramp)
var marching := false
var follow_target: Node3D = null   # a chapter sets this so the animal trails behind someone (e.g. donkeys behind Judah); stops at follow_dist
var follow_dist := 4.0
var anim: AnimationPlayer      # set for animals built from a rigged model (Quaternius); procedural ones swing `legs` instead
var _anim_cur := ""
var body: Node3D               # a static (unrigged) model: bobbed and swayed while walking
const Models := preload("res://scripts/models.gd")

## Animals are solid: a box around the model so the player (and the story's people) cannot walk through them.
func _add_collision() -> void:
	var bb := Models.bounds(self)
	if bb.size.x < 0.05 or bb.size.y < 0.05:
		return
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(clampf(bb.size.x, 0.4, 3.0), clampf(bb.size.y, 0.4, 5.0), clampf(bb.size.z, 0.5, 4.0))
	cs.shape = bs
	cs.position = bb.position + bb.size * 0.5
	sb.add_child(cs)
	add_child(sb)

func use_model_anim(ap: AnimationPlayer) -> void:
	anim = ap
	for n in ["AnimalArmature|Idle", "AnimalArmature|Walk", "AnimalArmature|Gallop"]:
		if ap.has_animation(n):
			ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR

func _model_anim() -> void:
	var want := "AnimalArmature|Idle"
	if _walking:
		want = "AnimalArmature|Gallop" if marching else "AnimalArmature|Walk"
	if want != _anim_cur and anim.has_animation(want):
		_anim_cur = want
		anim.play(want, 0.25)
		anim.speed_scale = clamp(speed / 1.4, 0.6, 1.6) if _walking else 1.0

## Walk to `p` at a brisk pace, then shrink away (animals boarding the Ark).
func march(p: Vector3) -> void:
	march_to = p
	marching = true
	_walking = true

func _ready() -> void:
	home = global_position
	_phase = randf() * TAU
	_bird_alt = randf_range(4.0, 8.5)
	_pick()
	if not is_bird:
		_add_collision()

func _pick() -> void:
	for i in 8:
		var a := randf() * TAU
		var r := randf() * radius
		var p := home + Vector3(cos(a) * r, 0, sin(a) * r)
		if Terrain.height(p.x, p.z) > Terrain.WATER_LEVEL + 0.5 or not Terrain.relief > 0.6:
			_target = p
			break
	_walking = randf() > 0.3
	_timer = randf_range(3.0, 7.0)

func _process(delta: float) -> void:
	_t += delta
	if is_bird:
		_fly(delta)
		return
	_timer -= delta
	if _timer <= 0.0 and not marching and follow_target == null:
		_pick()
	var p := global_position
	var trail := 1.0
	if marching:
		_target = march_to
		_walking = true
	elif follow_target != null:
		var away := follow_target.global_position - p
		away.y = 0.0
		var gap := away.length()
		if gap > follow_dist:
			_target = follow_target.global_position - away.normalized() * (follow_dist * 0.8)
			_walking = true
			trail = 2.6 if gap > follow_dist + 6.0 else 1.6
		else:
			_walking = false
	if _walking:
		var to := _target - p
		to.y = 0
		if to.length() > (2.0 if marching else 0.6):
			var dir := to.normalized()
			p += dir * speed * (2.4 if marching else trail) * delta
			rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(delta * 4.0, 0.0, 1.0))
		elif marching:
			marching = false
			_walking = false
			set_process(false)
			create_tween().tween_property(self, "scale", Vector3.ONE * 0.01, 0.8)
			get_tree().create_timer(0.9).timeout.connect(func(): visible = false)
		else:
			_walking = false
	p.y = Terrain.height(p.x, p.z)
	global_position = p
	if anim:
		_model_anim()
	if body:
		var amt := 1.0 if _walking else 0.0
		body.position.y = lerpf(body.position.y, absf(sin(_t * speed * 4.0)) * 0.05 * amt, clampf(delta * 8.0, 0.0, 1.0))
		body.rotation.z = lerpf(body.rotation.z, sin(_t * speed * 2.0) * 0.045 * amt, clampf(delta * 8.0, 0.0, 1.0))
	for i in legs.size():
		var l: Node3D = legs[i]
		var swing := sin(_t * speed * 4.5 + (PI if i % 3 != 0 else 0.0)) * 0.55 if _walking else 0.0
		l.rotation.x = lerp(l.rotation.x, swing, clamp(delta * 10.0, 0.0, 1.0))

func _fly(delta: float) -> void:
	if scripted:
		var dd := global_position - _last_pos
		if dd.length_squared() > 0.0001:
			rotation.y = lerp_angle(rotation.y, atan2(dd.x, dd.z), clamp(delta * 6.0, 0.0, 1.0))
		_last_pos = global_position
		for i in wings.size():
			var sw: Node3D = wings[i]
			sw.rotation.z = sin(_t * 11.0 * flap + _phase) * 0.7 * (1.0 if i == 0 else -1.0)
		return
	var a := _t * 0.4 + _phase
	var r := radius * (0.55 + 0.45 * absf(sin(_phase)))
	var p := home + Vector3(cos(a) * r, 0, sin(a) * r)
	p.y = maxf(Terrain.height(p.x, p.z), Terrain.WATER_LEVEL) + _bird_alt + sin(_t * 0.7 + _phase) * 1.5
	var dir := (p - global_position)
	if dir.length() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clamp(delta * 3.0, 0.0, 1.0))
	global_position = p
	for i in wings.size():
		var w: Node3D = wings[i]
		w.rotation.z = sin(_t * 11.0 * flap + _phase) * 0.7 * (1.0 if i == 0 else -1.0)

