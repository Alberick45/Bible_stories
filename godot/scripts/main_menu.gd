extends Control
## The title screen: a dusk landscape with drifting embers, a gold title, big game-style buttons, and a chapter picker of cards.

const DragScroll := preload("res://scripts/drag_scroll.gd")
const UiSfx := preload("res://scripts/ui_sfx.gd")
const Quiz := preload("res://scripts/quiz.gd")
const Ages := preload("res://scripts/ages.gd")
const Gfx := preload("res://scripts/gfx.gd")
const Lang := preload("res://scripts/lang.gd")
const LanguageScreen := preload("res://scripts/language_screen.gd")
const Profiles := preload("res://scripts/profiles.gd")
const Scores := preload("res://scripts/scores.gd")
const Online := preload("res://scripts/online.gd")
const GOLD := Color(0.96, 0.78, 0.36)
const INK := Color(0.07, 0.05, 0.09)

var _bg: Control
var _main: Control
var _picker: Control
var _credits: Control
var _trivia: Control
var _trivia_box: VBoxContainer
var _trivia_view := 0          # bumped on every change of view, so a late server reply is dropped
var _grid: GridContainer
var _scroll: ScrollContainer
var _t := 0.0
var _par := Vector2.ZERO
var _stars: Array = []
var _dust: CPUParticles2D
var _resume_btn: Button
var _age_btn: Button
var _corner: Button = null          # the current player's picture, top right
var _voice_btn: Button
var _resume_id := ""

func _ready() -> void:
	randomize()
	for i in 70:
		_stars.append(Vector3(randf(), randf() * 0.55, randf() * TAU))
	_bg = Control.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.draw.connect(_paint)
	add_child(_bg)
	_dust = CPUParticles2D.new()
	_dust.amount = 70
	_dust.lifetime = 9.0
	_dust.preprocess = 9.0
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.direction = Vector2(0.15, -1)
	_dust.spread = 25.0
	_dust.gravity = Vector2.ZERO
	_dust.initial_velocity_min = 8.0
	_dust.initial_velocity_max = 28.0
	_dust.scale_amount_min = 1.5
	_dust.scale_amount_max = 4.0
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 0.85, 0.5, 0.0), Color(1, 0.8, 0.45, 0.75), Color(1, 0.7, 0.3, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	_dust.color_ramp = g
	add_child(_dust)
	_build_main()
	_build_picker()
	_build_credits()
	_build_trivia()
	resized.connect(_on_resized)
	_on_resized()
	_resume_id = _find_resume()
	_refresh_resume()
	if GameState.show_coming_soon:
		GameState.show_coming_soon = false
		_show_banner()
	if GameState.profile_asked:          # back from a chapter: the same player, their progress and picture
		_load_progress()
		_add_corner()
	if not GameState.profile_asked:          # each time the game starts: who is playing?
		GameState.profile_asked = true
		_show_players()
	if GameState.came_from_intro:      # the light of the opening melts into the title
		GameState.came_from_intro = false
		var veil := ColorRect.new()
		veil.color = Color(1.0, 0.95, 0.8, 1.0)
		veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(veil)
		var tw := create_tween()
		tw.tween_property(veil, "color:a", 0.0, 1.4)
		tw.tween_callback(veil.queue_free)

func _process(delta: float) -> void:
	_t += delta
	var s := size
	var m := get_local_mouse_position()
	var want := Vector2(clamp(m.x / max(s.x, 1.0) * 2.0 - 1.0, -1.0, 1.0), clamp(m.y / max(s.y, 1.0) * 2.0 - 1.0, -1.0, 1.0))
	_par = _par.lerp(want, clamp(delta * 2.5, 0.0, 1.0))
	_bg.queue_redraw()

func _on_resized() -> void:
	_dust.position = Vector2(size.x * 0.5, size.y + 10.0)
	_dust.emission_rect_extents = Vector2(size.x * 0.5, 4.0)
	if _grid:
		_grid.columns = 1 if size.x < 900.0 else 2

# ---------------------------------------------------------------- backdrop

func _hill(base: float, amp: float, freq: float, phase: float, par: float) -> PackedVector2Array:
	var s := size
	var pts := PackedVector2Array()
	var ox := -_par.x * par
	var oy := -_par.y * par * 0.4
	var x := -40.0
	while x <= s.x + 60.0:
		var u: float = x / max(s.x, 1.0)
		pts.append(Vector2(x + ox, s.y * base + oy + sin(u * freq + phase) * amp + sin(u * freq * 2.3 + phase * 1.7) * amp * 0.35))
		x += 24.0
	pts.append(Vector2(s.x + 80.0, s.y + 80.0))
	pts.append(Vector2(-60.0, s.y + 80.0))
	return pts

func _paint() -> void:
	var s := size
	var top := Color(0.04, 0.05, 0.16)
	var mid := Color(0.30, 0.15, 0.36)
	var low := Color(0.93, 0.55, 0.30)
	_bg.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, s.y * 0.5), Vector2(0, s.y * 0.5)]), PackedColorArray([top, top, mid, mid]))
	_bg.draw_polygon(PackedVector2Array([Vector2(0, s.y * 0.5), Vector2(s.x, s.y * 0.5), Vector2(s.x, s.y * 0.8), Vector2(0, s.y * 0.8)]), PackedColorArray([mid, mid, low, low]))
	for st in _stars:
		var a: float = 0.25 + 0.6 * (0.5 + 0.5 * sin(_t * 1.3 + st.z))
		_bg.draw_circle(Vector2(st.x * s.x - _par.x * 6.0, st.y * s.y), 1.3, Color(1, 0.95, 0.85, a * (1.0 - st.y * 1.2)))
	# the low sun, with slow rays
	var sun := Vector2(s.x * 0.70 - _par.x * 14.0, s.y * 0.66 - _par.y * 5.0)
	for i in 9:
		var ang := _t * 0.03 + i * TAU / 9.0
		var w := 0.09
		var pts := PackedVector2Array([sun, sun + Vector2(cos(ang - w), sin(ang - w)) * s.x, sun + Vector2(cos(ang + w), sin(ang + w)) * s.x])
		_bg.draw_colored_polygon(pts, Color(1.0, 0.8, 0.5, 0.035))
	for i in 14:
		_bg.draw_circle(sun, 190.0 - i * 12.0, Color(1.0, 0.72, 0.38, 0.05 + i * 0.012))
	_bg.draw_circle(sun, 46.0, Color(1.0, 0.93, 0.7))
	# layered hills, farthest first
	_bg.draw_colored_polygon(_hill(0.70, 26.0, 5.0, 0.4, 8.0), Color(0.34, 0.2, 0.34))
	_bg.draw_colored_polygon(_hill(0.77, 34.0, 4.0, 2.1, 18.0), Color(0.2, 0.12, 0.24))
	_bg.draw_colored_polygon(_hill(0.87, 30.0, 3.3, 4.0, 34.0), Color(0.09, 0.06, 0.13))
	# silhouettes on the front ridge: tents, a lone tree and a camel caravan
	var fx := -_par.x * 34.0
	var ridge := s.y * 0.87 - _par.y * 34.0 * 0.4
	var dark := Color(0.05, 0.035, 0.08)
	for tx in [0.14, 0.2]:
		var p := Vector2(s.x * tx + fx, ridge + 14.0)
		_bg.draw_colored_polygon(PackedVector2Array([p + Vector2(-34, 0), p + Vector2(0, -44), p + Vector2(34, 0)]), dark)
	var tp := Vector2(s.x * 0.86 + fx, ridge + 14.0)
	_bg.draw_rect(Rect2(tp + Vector2(-4, -78), Vector2(8, 80)), dark)
	for i in 5:
		_bg.draw_circle(tp + Vector2(-34 + i * 17, -88 + (i % 2) * 10), 24.0, dark)
	for i in 4:
		var cp := Vector2(s.x * (0.45 + i * 0.045) + fx, ridge + 6.0)
		_bg.draw_rect(Rect2(cp + Vector2(-14, -22), Vector2(28, 14)), dark)
		_bg.draw_circle(cp + Vector2(-2, -26), 8.0, dark)
		_bg.draw_rect(Rect2(cp + Vector2(10, -38), Vector2(5, 20)), dark)
		_bg.draw_circle(cp + Vector2(14, -40), 5.0, dark)
		for l in [-10, -4, 4, 10]:
			_bg.draw_rect(Rect2(cp + Vector2(l - 1, -8), Vector2(3, 14)), dark)
	# vignette
	for i in 6:
		var a := 0.07 * (6 - i)
		_bg.draw_rect(Rect2(0, 0, s.x, 12.0 * (i + 1)), Color(0, 0, 0, a * 0.5))
		_bg.draw_rect(Rect2(0, s.y - 12.0 * (i + 1), s.x, 12.0 * (i + 1)), Color(0, 0, 0, a))

# ---------------------------------------------------------------- styling

func _box(bg: Color, border: Color, bw := 2, radius := 8, pad := 14) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 3)
	return sb

func _style(b: Button, primary := false) -> void:
	var n := _box(Color(0.85, 0.6, 0.16, 0.96), Color(1.0, 0.88, 0.5), 2) if primary else _box(Color(0.09, 0.07, 0.12, 0.82), Color(GOLD, 0.45), 2)
	var h := _box(Color(1.0, 0.74, 0.25, 1.0), Color(1, 0.95, 0.7), 3) if primary else _box(Color(0.2, 0.14, 0.1, 0.92), Color(1.0, 0.85, 0.45), 3)
	var p := _box(Color(0.6, 0.4, 0.1, 1.0), Color(1, 0.9, 0.6), 2) if primary else _box(Color(0.06, 0.04, 0.07, 0.95), GOLD, 2)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	var fc := INK if primary else Color(0.97, 0.92, 0.8)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fc)
	b.add_theme_font_size_override("font_size", 24 if primary else 21)
	b.custom_minimum_size = Vector2(0, 62 if primary else 50)
	b.mouse_entered.connect(func():
		UiSfx.play(self, "hover")
		create_tween().tween_property(b, "scale", Vector2(1.035, 1.035), 0.12))
	b.mouse_exited.connect(func(): create_tween().tween_property(b, "scale", Vector2.ONE, 0.12))
	b.resized.connect(func(): b.pivot_offset = b.size * 0.5)

func _button(text: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = text
	_style(b, primary)
	b.pressed.connect(func():
		UiSfx.play(self, "click", -4.0)
		cb.call())
	return b

# ---------------------------------------------------------------- title screen

func _build_main() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_main = center
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(660, 0)
	box.add_theme_constant_override("separation", 7)
	center.add_child(box)
	var cross := Control.new()
	cross.custom_minimum_size = Vector2(0, 80)
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cross.draw.connect(func():
		var c := Vector2(cross.size.x * 0.5, 44.0)
		var pulse := 0.6 + 0.4 * sin(_t * 1.8)
		for i in 6:
			cross.draw_circle(c, 40.0 - i * 5.0, Color(1.0, 0.8, 0.4, 0.035 * pulse + i * 0.012))
		cross.draw_rect(Rect2(c + Vector2(-5, -34), Vector2(10, 70)), GOLD)
		cross.draw_rect(Rect2(c + Vector2(-20, -17), Vector2(40, 10)), GOLD))
	_bg.draw.connect(cross.queue_redraw)
	cross.visible = get_viewport_rect().size.y >= 660.0          # no room for it on a phone
	box.add_child(cross)
	var title := Label.new()
	title.text = "THE BIBLE GAME"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 66)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.02))
	title.add_theme_constant_override("outline_size", 12)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	title.add_theme_constant_override("shadow_offset_y", 5)
	box.add_child(title)
	var sub := Label.new()
	sub.text = "THE OLD AND NEW TESTAMENTS"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.95, 0.85, 0.7, 0.85))
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	sub.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 2)
	box.add_child(gap)
	_resume_btn = _button("BEGIN THE JOURNEY", _on_resume, true)
	box.add_child(_resume_btn)
	box.add_child(_button("CHAPTERS", _open_picker))
	_age_btn = _button(_player_text(), _show_players)
	box.add_child(_age_btn)
	var pairs := GridContainer.new()
	pairs.columns = 2
	pairs.add_theme_constant_override("h_separation", 8)
	pairs.add_theme_constant_override("v_separation", 8)
	box.add_child(pairs)
	pairs.add_child(_half(_button("BIBLE TRIVIA", _open_trivia)))
	_voice_btn = _button("", _toggle_voice)
	pairs.add_child(_half(_voice_btn))
	_refresh_voice()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	pairs.add_child(_half(row))
	var shown := _button(Gfx.label(), func() -> void: pass)
	shown.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lower := _button("−", func() -> void:
		Gfx.change(-1)
		shown.text = Gfx.label())
	var higher := _button("+", func() -> void:
		Gfx.change(1)
		shown.text = Gfx.label())
	for b: Button in [lower, shown, higher]:
		row.add_child(b)
	lower.custom_minimum_size.x = 56.0
	higher.custom_minimum_size.x = 56.0
	pairs.add_child(_half(_button(Lang.label(), func() -> void:
		var screen: CanvasLayer = LanguageScreen.new()
		screen.set("closable", true)
		screen.connect("chosen", func() -> void: get_tree().reload_current_scene())
		add_child(screen))))
	pairs.add_child(_half(_button("FOR PARENTS", func() -> void:
		var screen: CanvasLayer = (load("res://scripts/playtime_screen.gd") as GDScript).new()
		add_child(screen)
		screen.call("show_parents"))))
	pairs.add_child(_half(_button("CREDITS", _open_credits)))
	pairs.add_child(_half(_button("REPLAY INTRO", func(): get_tree().change_scene_to_file("res://scenes/intro.tscn"))))
	if not OS.has_feature("web"):
		pairs.add_child(_half(_button("QUIT", func(): get_tree().quit())))
	var foot := Label.new()
	foot.text = tr("%d chapters  ·  %d completed") % [GameState.released.size(), GameState.completed.size()]
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_size_override("font_size", 14)
	foot.add_theme_color_override("font_color", Color(0.9, 0.82, 0.7, 0.7))
	box.add_child(foot)

## Lets a control take half a row of the title screen.
func _half(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

func _find_resume() -> String:
	for id in GameState.released:
		if not GameState.completed.has(id):
			return id
	return GameState.released[0] if GameState.released.size() > 0 else ""

func _refresh_resume() -> void:
	if _resume_id == "":
		return
	if GameState.completed.is_empty():
		_resume_btn.text = "BEGIN THE JOURNEY"
	else:
		_resume_btn.text = tr("CONTINUE  •  %s") % tr(String(_split_title(_resume_id)[0]))

func _on_resume() -> void:
	if _resume_id != "":
		GameState.start_chapter(_resume_id)

func _toggle_voice() -> void:
	GameState.tts_enabled = not GameState.tts_enabled
	_refresh_voice()

func _refresh_voice() -> void:
	_voice_btn.text = tr("SYSTEM VOICE:  %s") % tr("ON" if GameState.tts_enabled else "OFF")

func _split_title(id: String) -> Array:
	var t: String = GameState.title_of(id)
	var parts := t.split(" — ")
	return [parts[0], parts[1] if parts.size() > 1 else ""]

# ---------------------------------------------------------------- chapter picker

func _build_picker() -> void:
	_picker = Control.new()
	_picker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picker.visible = false
	add_child(_picker)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.06, 0.82)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picker.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	_picker.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 20)
	col.add_child(head)
	var back := _button("←  BACK", _close_picker)
	back.custom_minimum_size = Vector2(150, 50)
	head.add_child(back)
	var h := Label.new()
	h.text = "THE BIBLE  ·  CHOOSE A CHAPTER"
	h.add_theme_font_size_override("font_size", 38)
	h.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	h.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.02))
	h.add_theme_constant_override("outline_size", 8)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(h)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(150, 0)
	head.add_child(spacer)
	var shelf := ScrollContainer.new()
	shelf.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shelf.custom_minimum_size = Vector2(0, 62)
	col.add_child(shelf)
	var books := HBoxContainer.new()
	books.add_theme_constant_override("separation", 8)
	shelf.add_child(books)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 14)
	_scroll.add_child(_grid)
	var n := 0
	for id in GameState.order:
		n += 1
		_grid.add_child(_card(id, n))
	for book in GameState.coming_soon_books:
		var bk: Dictionary = book
		n += 1
		_grid.add_child(_soon_card(String(bk.get("title", "")), String(bk.get("ref", "")), String(bk.get("note", "Planned")), n))
	var first := _book_starts(GameState.order)
	for book: String in first:
		var at: int = first[book]
		books.add_child(_book_button(book, func() -> void: _scroll.scroll_vertical = int((_grid.get_child(at) as Control).position.y)))

## The book each chapter belongs to (from its reference), with the index of the first chapter of each.
func _book_starts(ids: Array) -> Dictionary:
	var re := RegEx.create_from_string("^([1-3] )?[A-Za-z]+( of [A-Z][a-z]+)?")
	var out := {}
	for i in ids.size():
		var found := re.search(String(_split_title(String(ids[i]))[1]))
		if found != null and not out.has(found.get_string()):
			out[found.get_string()] = i
	return out

func _book_button(text: String, jump: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 21)
	b.custom_minimum_size = Vector2(0, 48)
	b.pressed.connect(jump)
	return b

## A greyed-out card for something that is not playable yet.
func _soon_card(title: String, ref: String, note: String, n: int) -> Control:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 88)
	card.add_theme_stylebox_override("panel", _box(Color(0.07, 0.06, 0.09, 0.7), Color(GOLD, 0.15), 2, 10, 12))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var num := Label.new()
	num.text = str(n)
	num.custom_minimum_size = Vector2(58, 0)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.add_theme_font_size_override("font_size", 40)
	num.add_theme_color_override("font_color", Color(0.5, 0.45, 0.4))
	row.add_child(num)
	var txt := VBoxContainer.new()
	txt.alignment = BoxContainer.ALIGNMENT_CENTER
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(txt)
	var t := Label.new()
	t.text = title if ref == "" else "%s — %s" % [title, ref]
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	t.add_theme_font_size_override("font_size", 23)
	t.add_theme_color_override("font_color", Color(0.6, 0.57, 0.52))
	txt.add_child(t)
	var r := Label.new()
	r.text = note
	r.add_theme_font_size_override("font_size", 15)
	r.add_theme_color_override("font_color", Color(0.55, 0.5, 0.45, 0.85))
	txt.add_child(r)
	var mark := Label.new()
	mark.text = "SOON"
	mark.add_theme_font_size_override("font_size", 14)
	mark.add_theme_color_override("font_color", Color(GOLD, 0.7))
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(mark)
	return card

func _card(id: String, n: int) -> Control:
	var done: bool = GameState.completed.has(id)
	var parts := _split_title(id)
	if not GameState.is_released(id):
		return _soon_card(String(parts[0]), String(parts[1]), "Written, scenes in production", n)
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 100)
	var normal := _box(Color(0.09, 0.07, 0.12, 0.86), Color(GOLD, 0.7 if done else 0.3), 2, 10, 12)
	var hover := _box(Color(0.22, 0.15, 0.09, 0.95), Color(1.0, 0.86, 0.45), 3, 10, 12)
	card.add_theme_stylebox_override("panel", normal)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var num := Label.new()
	num.text = str(n)
	num.custom_minimum_size = Vector2(58, 0)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.add_theme_font_size_override("font_size", 40)
	num.add_theme_color_override("font_color", GOLD if not done else Color(0.6, 0.9, 0.55))
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(num)
	var txt := VBoxContainer.new()
	txt.alignment = BoxContainer.ALIGNMENT_CENTER
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(txt)
	var t := Label.new()
	t.text = parts[0]
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_size_override("font_size", 27)
	t.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(t)
	var r := Label.new()
	r.text = parts[1]
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_theme_font_size_override("font_size", 19)
	r.add_theme_color_override("font_color", Color(0.85, 0.75, 0.6, 0.85))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(r)
	var mark := Label.new()
	mark.text = "✓" if done else ("▶" if id == _find_resume() else "")
	mark.add_theme_font_size_override("font_size", 30)
	mark.add_theme_color_override("font_color", Color(0.6, 0.9, 0.55) if done else GOLD)
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(mark)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.mouse_entered.connect(func():
		card.add_theme_stylebox_override("panel", hover)
		UiSfx.play(self, "hover"))
	card.mouse_exited.connect(func(): card.add_theme_stylebox_override("panel", normal))
	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not DragScroll.dragged and Rect2(Vector2.ZERO, card.size).has_point(ev.position):
			UiSfx.play(self, "click", -4.0)
			GameState.start_chapter(id))
	return card

func _open_picker() -> void:
	_picker.modulate.a = 0.0
	_picker.visible = true
	_main.visible = false
	create_tween().tween_property(_picker, "modulate:a", 1.0, 0.18)
	var fid := _find_resume()
	var idx: int = GameState.order.find(fid)
	if idx >= 0 and _grid.get_child_count() > idx:
		_scroll.ensure_control_visible.call_deferred(_grid.get_child(idx))

func _close_picker() -> void:
	_picker.visible = false
	_main.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and (_picker.visible or _credits.visible or _trivia.visible):
		_close_picker()
		_close_credits()
		_close_trivia()

# ---------------------------------------------------------------- bible trivia

func _build_trivia() -> void:
	_trivia = Control.new()
	_trivia.set_anchors_preset(Control.PRESET_FULL_RECT)
	_trivia.visible = false
	add_child(_trivia)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.06, 0.9)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_trivia.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	_trivia.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	for spec in [["←  BACK", _close_trivia], ["CHAPTER QUIZZES", _show_quiz_list], ["LEADERBOARD", _show_leaderboard]]:
		var b := _button(String(spec[0]), spec[1])
		b.custom_minimum_size = Vector2(210, 50)
		head.add_child(b)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	_trivia_box = VBoxContainer.new()
	_trivia_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trivia_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_trivia_box)

func _open_trivia() -> void:
	_trivia.visible = true
	_main.visible = false
	_show_quiz_list()

func _close_trivia() -> void:
	_trivia.visible = false
	_main.visible = not (_picker.visible or _credits.visible)

func _clear_trivia() -> void:
	_trivia_view += 1
	for c in _trivia_box.get_children():
		_trivia_box.remove_child(c)
		c.queue_free()

func _trivia_line(text: String, size: int) -> void:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	_trivia_box.add_child(l)

func _show_quiz_list() -> void:
	_clear_trivia()
	var books := HFlowContainer.new()
	_trivia_box.add_child(books)
	var starts := _book_starts(GameState.released)
	var rows := {}               # chapter index -> its button, for the book jumps
	var scroll := _trivia_box.get_parent() as ScrollContainer
	var index := -1
	for id in GameState.released:
		index += 1
		var total := Quiz.questions_for(id).size()
		if total == 0:
			continue
		var best := Scores.best(id)
		var row := _button("%s      %s" % [GameState.shown_title(id), tr("best %d / %d") % [best, total] if best >= 0 else tr("not played")], _start_quiz.bind(String(id)))
		rows[index] = row
		_trivia_box.add_child(row)
	for book: String in starts:
		if rows.has(starts[book]):
			var row: Control = rows[starts[book]]
			books.add_child(_book_button(book, func() -> void: scroll.scroll_vertical = int(row.position.y)))

func _start_quiz(id: String) -> void:
	var q: CanvasLayer = Quiz.open(self, id)
	if q != null:
		await q.closed
		_show_quiz_list()

func _show_leaderboard() -> void:
	_clear_trivia()
	_trivia_line("Best players in the world", 28)
	var world := VBoxContainer.new()
	_trivia_box.add_child(world)
	if Ages.online_allowed():
		_fill_world(world, _trivia_view)
	else:
		var note := Label.new()
		note.text = "The worldwide board is for ages 13 and up."
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		world.add_child(note)
	_trivia_line("Best players on this computer", 28)
	var rows := Scores.table()
	if rows.is_empty():
		_trivia_line("No scores yet. Finish a quiz to appear here.", 18)
	for i in mini(rows.size(), 20):
		var r: Dictionary = rows[i]
		_trivia_line("%d.   %s   -   %d points   (%d %s)" % [i + 1, r["name"], r["total"], r["chapters"], "chapter" if r["chapters"] == 1 else "chapters"], 22)
	var who := LineEdit.new()
	who.max_length = 16
	who.text = Scores.player_name()
	who.placeholder_text = "Who is playing? Type a nickname (not your real name) and press Enter"
	who.alignment = HORIZONTAL_ALIGNMENT_CENTER
	who.text_submitted.connect(func(t: String) -> void:
		Scores.set_player_name(t)
		_show_leaderboard())
	_trivia_box.add_child(who)

func _fill_world(world: VBoxContainer, view: int) -> void:
	var note := Label.new()
	note.text = "Loading..."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	world.add_child(note)
	await Online.sync(get_tree())
	var rows: Variant = await Online.top(get_tree())
	if view != _trivia_view:
		return
	if not (rows is Array):
		note.text = "Could not reach the worldwide leaderboard. Check your internet connection."
		return
	note.text = "No scores yet. Be the first!" if (rows as Array).is_empty() else ""
	note.visible = note.text != ""
	for i in (rows as Array).size():
		var r: Dictionary = rows[i]
		var l := Label.new()
		l.text = "%d.   %s   -   %d points" % [i + 1, r["name"], int(r["total"])]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 22)
		l.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
		world.add_child(l)

# ---------------------------------------------------------------- who is playing

func _player_text() -> String:
	var p := Scores.profile(Scores.active())
	return tr("WHO IS PLAYING?") if p.is_empty() else tr("PLAYER: %s") % Profiles.describe(p).to_upper()

func _show_players() -> void:
	var before := Scores.active()
	var chooser := Profiles.open(self)
	await chooser.closed
	_age_btn.text = _player_text()
	_load_progress()
	_add_corner()

func _add_corner() -> void:
	if _corner != null:
		_corner.queue_free()
	var me := Scores.profile(Scores.active())
	if me.is_empty():
		return
	_corner = Button.new()
	_corner.flat = true
	_corner.tooltip_text = "Switch player"
	_corner.custom_minimum_size = Vector2(84, 84)
	_corner.add_child(Profiles.circle(String(me["avatar"]), 84))
	_corner.pressed.connect(_show_players)
	add_child(_corner)
	_corner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 20)

## Each player has their own finished chapters, kept between visits.
func _load_progress() -> void:
	if Scores.active() > 0:
		GameState.completed = Scores.completed()
	_resume_id = _find_resume()
	_refresh_resume()

## Shown once after the last playable chapter: the rest of the story is coming soon.
func _show_banner() -> void:
	var layer := ColorRect.new()
	layer.color = Color(0.03, 0.02, 0.06, 0.88)
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(c)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(620, 0)
	v.add_theme_constant_override("separation", 22)
	c.add_child(v)
	var h := Label.new()
	h.text = "MORE CHAPTERS COMING SOON"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_size_override("font_size", 40)
	h.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	h.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.02))
	h.add_theme_constant_override("outline_size", 8)
	v.add_child(h)
	var m := Label.new()
	m.text = GameState.banner
	m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m.add_theme_font_size_override("font_size", 22)
	m.add_theme_color_override("font_color", Color(0.96, 0.92, 0.82))
	v.add_child(m)
	v.add_child(_button("CONTINUE", layer.queue_free, true))

# ---------------------------------------------------------------- credits

const CREDITS_BB := """[center][font_size=34][color=#ffe08a]CREDITS[/color][/font_size][/center]

[b]3D models[/b]
• [url=https://poly.pizza/u/molochdadev]Animals by molochdadev[/url] via [url=https://poly.pizza]Poly Pizza[/url] — [b][url=https://creativecommons.org/licenses/by/3.0/]CC BY 3.0[/url][/b], converted, scaled and given game behaviour by us (sheep, goat, lion, zebra, giraffe, elephant, bear, ostrich, antelope, buffalo, rhino, tiger, the Eden serpent and more)
• [url=https://quaternius.com]Quaternius[/url] — Animated Animals, Stylized Nature MegaKit, Medieval Village MegaKit, Book and Open Book, Universal Base Characters, crops, food and items — [b]CC0[/b]
• [url=https://kenney.nl]Kenney[/url] — Nature Kit and Fantasy Town Kit — [b]CC0[/b]

[b]Characters and animation[/b]
• People built with [url=https://static.makehumancommunity.org]MakeHuman / MPFB[/url] assets — [b]CC0[/b]
• Asante Twi scripture: Biblica® Wɔnhia ɛho kwamma nwoma Asante Twi Nkwa Asɛm™, copyright © 1996, 2020 Biblica, Inc., [url=https://creativecommons.org/licenses/by-sa/4.0/]CC BY-SA 4.0[/url], text from [url=https://ebible.org]eBible.org[/url], unaltered
• French (Louis Segond 1910), Spanish (Reina-Valera 1909) and Portuguese (Bíblia Portuguesa Mundial) scripture: public domain, from eBible.org
• Motion clips from [url=https://www.mixamo.com]Mixamo[/url] (Adobe), used under Mixamo's terms for games and projects

[b]Engine[/b]
• Made with [url=https://godotengine.org]Godot Engine[/url] (MIT licence, © Juan Linietsky, Ariel Manzur and Godot Engine contributors)

[b]Voices[/b]
• Narration: [url=https://github.com/hexgrad/kokoro]Kokoro-82M[/url] neural text-to-speech (Apache 2.0). The voices are synthetic; no real person's voice is imitated.

[b]Scripture[/b]
• King James Version (public domain)

[center][color=#bba98a]Made with Godot Engine 4[/color][/center]"""

func _build_credits() -> void:
	_credits = Control.new()
	_credits.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits.visible = false
	add_child(_credits)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.06, 0.88)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	_credits.add_child(margin)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	margin.add_child(vb)
	# The BACK button sits in a fixed bar at the top so it can never scroll out of view; the text scrolls below it.
	var bar := HBoxContainer.new()
	vb.add_child(bar)
	var back := _button("←  BACK", _close_credits)
	back.custom_minimum_size = Vector2(170, 48)
	bar.add_child(back)
	var hint := Label.new()
	hint.text = "Scroll for more  ·  Esc to go back"
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.9, 0.82, 0.7, 0.7))
	bar.add_child(hint)
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _box(Color(0.09, 0.07, 0.12, 0.9), Color(GOLD, 0.35), 2, 12, 22))
	vb.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rt.text = CREDITS_BB
	rt.add_theme_font_size_override("normal_font_size", 18)
	rt.add_theme_font_size_override("bold_font_size", 18)
	rt.add_theme_color_override("default_color", Color(0.95, 0.9, 0.8))
	rt.add_theme_constant_override("line_separation", 5)
	rt.meta_clicked.connect(func(m: Variant) -> void:
		# only ever open web links we wrote ourselves
		if str(m).begins_with("https://"):
			OS.shell_open(str(m)))
	scroll.add_child(rt)

func _open_credits() -> void:
	_credits.modulate.a = 0.0
	_credits.visible = true
	_main.visible = false
	create_tween().tween_property(_credits, "modulate:a", 1.0, 0.18)

func _close_credits() -> void:
	_credits.visible = false
	_main.visible = true
