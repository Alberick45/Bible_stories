extends RefCounted
## What a right or a wrong answer looks and sounds like, in every game and in the quiz.
## Right: a bright run of notes, a green tick that pops in, and confetti. Wrong: "pa-du-dump", a red cross that shakes.

const UiSfx := preload("res://scripts/ui_sfx.gd")
const GREEN := Color(0.30, 0.82, 0.40)
const RED := Color(0.93, 0.30, 0.27)
const SECONDS := 0.9

## The big mark in the middle of the screen. `parent` is the game's or quiz's layer. It never takes taps and removes itself.
static func mark(parent: Node, ok: bool) -> void:
	UiSfx.play(parent, "right" if ok else "wrong", -5.0)
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)
	var badge := Control.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.position = parent.get_viewport().get_visible_rect().size * 0.5
	holder.add_child(badge)
	badge.draw.connect(func() -> void:
		badge.draw_circle(Vector2.ZERO, 96.0, Color(0, 0, 0, 0.55))
		badge.draw_circle(Vector2.ZERO, 82.0, GREEN if ok else RED)
		if ok:
			badge.draw_polyline(PackedVector2Array([Vector2(-42, 2), Vector2(-12, 34), Vector2(46, -30)]), Color.WHITE, 20.0, true)
		else:
			badge.draw_line(Vector2(-34, -34), Vector2(34, 34), Color.WHITE, 20.0, true)
			badge.draw_line(Vector2(34, -34), Vector2(-34, 34), Color.WHITE, 20.0, true))
	var tw := holder.create_tween()
	if ok:
		_confetti(holder, badge.position)
		badge.scale = Vector2.ONE * 0.2
		tw.tween_property(badge, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(SECONDS - 0.57)
	else:
		var x := badge.position.x
		for offset: float in [-40.0, 34.0, -24.0, 16.0, 0.0]:
			tw.tween_property(badge, "position:x", x + offset, 0.07)
		tw.tween_interval(SECONDS - 0.6)
	tw.tween_property(holder, "modulate:a", 0.0, 0.25)
	tw.tween_callback(holder.queue_free)

static func _confetti(holder: Control, at: Vector2) -> void:
	for colour: Color in [Color("ffd24a"), Color("5ad1ff"), Color("ff6fae"), Color("7ee06a")]:
		var p := CPUParticles2D.new()
		p.position = at
		p.one_shot = true
		p.explosiveness = 0.95
		p.amount = 22
		p.lifetime = SECONDS
		p.direction = Vector2(0, -1)
		p.spread = 180.0
		p.initial_velocity_min = 180.0
		p.initial_velocity_max = 420.0
		p.gravity = Vector2(0, 600)
		p.scale_amount_min = 6.0
		p.scale_amount_max = 11.0
		p.color = colour
		holder.add_child(p)

## The button that was tapped answers too: a happy hop in size, or a shake of the head.
static func react(button: Control, ok: bool) -> void:
	if button == null or not button.is_inside_tree():
		return
	button.pivot_offset = button.size * 0.5
	var tw := button.create_tween()
	if ok:
		tw.tween_property(button, "scale", Vector2.ONE * 1.12, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(button, "scale", Vector2.ONE, 0.16)
	else:
		for angle: float in [-0.08, 0.07, -0.05, 0.03, 0.0]:
			tw.tween_property(button, "rotation", angle, 0.06)
