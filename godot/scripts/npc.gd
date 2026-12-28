extends Node3D
## A story character (Eve, ...) using the same Mixamo rig as the player. Follows the player at a distance and idles / walks.

const Terrain := preload("res://scripts/terrain.gd")
const Rig := preload("res://scripts/rig.gd")

var model: Node3D
var anim: AnimationPlayer
var target: Node3D            # who to follow / face
var follow := false
var follow_dist := 3.2
var _current := ""
var _once_until := 0.0
var base_scale := Vector3.ONE

static func spawn(parent: Node3D, path: String, pos: Vector3, clothes := {}) -> Node3D:
	var n := Node3D.new()
	n.set_script(load("res://scripts/npc.gd"))
	parent.add_child(n)
	n.position = pos
	n.call("_load", path, clothes)
	return n

func _load(path: String, clothes := {}) -> void:
	var packed: Variant = load(Rig.resolve(path))
	if packed == null:
		return
	model = packed.instantiate()
	add_child(model)
	Rig.fit(model, 1.72)
	if not clothes.is_empty():
		Rig.dress(model, clothes)
	base_scale = model.scale
	anim = Rig.animator(model, ["idle", "walk", "run", "talk", "wave", "pray", "angry", "punch", "dying", "sleep", "standup"])
	play("idle")

signal arrived

var _dest := Vector3.ZERO
var _going := false
var _held := false
var _walk_speed := 2.4

## Walk (no teleport) to a point on the ground; emits `arrived` when there.
func walk_to(p: Vector3, speed := 2.4) -> void:
	_dest = p
	_walk_speed = speed
	_going = true
	_held = false
	follow = false
	_once_until = 0.0

## Play a clip once and stay in its last pose (e.g. falling, lying down) until release().
func hold(name: String) -> void:
	if anim and anim.has_animation(name):
		_held = true
		_going = false
		_once_until = 0.0
		_current = ""
		anim.play(name, 0.2)
		_current = name

func release() -> void:
	_held = false
	_current = ""

func play(name: String) -> void:
	if anim and name != _current and anim.has_animation(name):
		anim.play(name, 0.25)
		_current = name

## A gesture that returns to idle by itself.
func gesture(name: String) -> void:
	if anim and anim.has_animation(name):
		_once_until = anim.get_animation(name).length
		_current = ""
		anim.play(name, 0.2)
		_current = name

func face(p: Vector3, delta: float, rate := 6.0) -> void:
	var d := p - global_position
	if Vector2(d.x, d.z).length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), clamp(delta * rate, 0.0, 1.0))

func _process(delta: float) -> void:
	if model == null or not visible:
		return
	if _held:
		return
	if _going:
		var to2 := _dest - global_position
		to2.y = 0
		if to2.length() < 0.35:
			_going = false
			play("idle")
			anim.speed_scale = 1.0
			arrived.emit()
		else:
			var nxt2 := global_position + to2.normalized() * _walk_speed * delta
			nxt2.y = Terrain.height(nxt2.x, nxt2.z)
			global_position = nxt2
			face(_dest, delta, 8.0)
			play("walk")
			anim.speed_scale = 1.5 * _walk_speed / 2.4
		return
	if _once_until > 0.0:
		_once_until -= delta
		if target != null:
			face(target.global_position, delta, 8.0)
		if _once_until <= 0.0:
			_current = ""
		return
	if target == null or not follow:
		if target:
			face(target.global_position, delta)
		play("idle")
		return
	var to := target.global_position - global_position
	to.y = 0
	var dist := to.length()
	if dist > follow_dist:
		var spd := 2.6 if dist < 9.0 else 5.5
		var nxt := global_position + to.normalized() * spd * delta
		nxt.y = Terrain.height(nxt.x, nxt.z)
		global_position = nxt
		face(target.global_position, delta, 8.0)
		play("walk" if spd < 4.0 else "run")
		anim.speed_scale = 1.5 if spd < 4.0 else 1.1
	else:
		face(target.global_position, delta)
		play("idle")
		anim.speed_scale = 1.0
