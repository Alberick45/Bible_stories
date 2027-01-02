extends CanvasLayer
## HUD mirroring the website: top bar (Timeline Hub, zoom, speed, skip, scripture), narration box with Next,
## goal banner, action bar, day label, scripture scroll, timeline hub and a fade veil.

const Gfx := preload("res://scripts/gfx.gd")

signal advance_requested
signal skip_requested
signal action_requested(name: String)
signal zoom_requested(delta: float)
signal name_entered(given: String)
signal name_cancelled
signal zoom_reset
signal speed_changed(mult: float)
signal weather_pressed
signal time_pressed
signal skipday_pressed
signal auto_toggled(on: bool)
signal card_finished

const GOLD := Color(0.93, 0.8, 0.45)
const SPEAKER_COLORS := {
	"God": Color(1.0, 0.88, 0.45), "Serpent": Color(0.85, 0.4, 0.35), "Eve": Color(0.95, 0.7, 0.8),
	"Adam": Color(0.7, 0.85, 1.0), "Cain": Color(0.9, 0.6, 0.45), "Abel": Color(0.7, 0.9, 0.7),
	"Angel": Color(0.85, 0.95, 1.0),
}
const SPEEDS := [1.0, 1.5, 2.0]

var root: Control
var _panel: PanelContainer
var _speaker: Label
var _text: RichTextLabel
var _next: Button
var _goal: Label
var _title: Label
var _day: Label
var _day_sub: Label
var _topbar: HBoxContainer
var _skip: Button
var _speed_btn: Button
var _zoom_lbl: Button
var _actions: HBoxContainer
var _hint: Label
var _hub: Control
var _hub_scroll: ScrollContainer
var _hub_current: Control
var _scroll: Control
var _scroll_text: RichTextLabel
var _scroll_title: Label
var _veil: ColorRect
const MapView := preload("res://scripts/mapview.gd")
var _mini: Control
var _map_overlay: Control
var _cal_overlay: Control
var _cal_box: VBoxContainer
var _cal_len_btn: Button
var _map_full: Control
var _under: ColorRect
var _dim: ColorRect
var _vignette: TextureRect
var _lives_ctl: Control
var _breath_ctl: Control
var _guide: Control
var _lives := 3
var _breath := 1.0
var _guide_angle := 0.0
var _guide_dist := 0.0
var _info: Label
var _weather_btn: Button
var _time_btn: Button
var _auto_btn: Button
var _card: Control
var _card_ref: Label
var _card_title: Label
var _card_line: Label
var _card_active := false
var auto_on := false
var typing_done := true
var _typing := false
var _tween: Tween
var _speed_i := 0
var speed := 1.0

func _style(bg: Color, border: Color, radius := 8, margin := 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb

func _btn(text: String, cb: Callable, min_w := 0) -> Button:
	var b := Button.new()
	# a phone has no keyboard, so its buttons do not name keys
	b.text = text.get_slice("[", 0).strip_edges() if OS.has_feature("mobile") or "--phone" in OS.get_cmdline_user_args() else text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(min_w, 34)
	b.add_theme_stylebox_override("normal", _style(Color(0.08, 0.07, 0.11, 0.78), Color(0.85, 0.7, 0.35, 0.55), 6, 8))
	b.add_theme_stylebox_override("hover", _style(Color(0.2, 0.16, 0.1, 0.9), GOLD, 6, 8))
	b.add_theme_stylebox_override("pressed", _style(Color(0.35, 0.27, 0.1, 0.95), GOLD, 6, 8))
	b.add_theme_color_override("font_color", Color(0.97, 0.93, 0.82))
	b.pressed.connect(cb)
	return b

func _ready() -> void:
	layer = 10
	var theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Cormorant Garamond", "EB Garamond", "Georgia", "Palatino Linotype", "Times New Roman"])
	theme.default_font = font
	theme.default_font_size = 18
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = theme
	add_child(root)

	# ---- underwater tint + low-breath vignette (under the UI so text stays readable)
	_under = ColorRect.new()
	_under.color = Color(0.03, 0.26, 0.4, 0.0)
	_under.set_anchors_preset(Control.PRESET_FULL_RECT)
	_under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_under)
	_dim = ColorRect.new()  # deep-sleep / dream dimming, under the text so narration stays readable
	_dim.color = Color(0.02, 0.03, 0.12, 0.0)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_dim)
	var grad := Gradient.new()
	grad.set_color(0, Color(0.6, 0.0, 0.0, 0.0))
	grad.set_color(1, Color(0.6, 0.0, 0.0, 0.9))
	grad.set_offset(0, 0.45)
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 256
	_vignette = TextureRect.new()
	_vignette.texture = gt
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.modulate.a = 0.0
	root.add_child(_vignette)

	# ---- top bar
	_topbar = HBoxContainer.new()
	_topbar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_topbar.offset_left = 16
	_topbar.offset_right = -16
	_topbar.offset_top = 12
	_topbar.add_theme_constant_override("separation", 8)
	root.add_child(_topbar)
	_topbar.add_child(_btn("Timeline Hub", _open_hub))
	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 20)
	_title.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_title.add_theme_constant_override("shadow_offset_x", 1)
	_title.add_theme_constant_override("shadow_offset_y", 1)
	_topbar.add_child(_title)
	_topbar.add_child(_btn("-", func(): zoom_requested.emit(1.0), 34))
	_zoom_lbl = _btn("100%", func(): zoom_reset.emit(), 56)
	_topbar.add_child(_zoom_lbl)
	_topbar.add_child(_btn("+", func(): zoom_requested.emit(-1.0), 34))
	_speed_btn = _btn("Speed: 1x", _cycle_speed, 90)
	_topbar.add_child(_speed_btn)
	_topbar.add_child(_btn("Scripture", _open_scroll))
	_skip = _btn("Skip Intro  >>", func(): skip_requested.emit())
	_topbar.add_child(_skip)

	# ---- day label
	_day = Label.new()
	_day.set_anchors_preset(Control.PRESET_CENTER)
	_day.position = Vector2(-300, -120)
	_day.custom_minimum_size = Vector2(600, 0)
	_day.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_day.add_theme_font_size_override("font_size", 64)
	_day.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
	_day.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_day.add_theme_constant_override("shadow_offset_x", 3)
	_day.add_theme_constant_override("shadow_offset_y", 3)
	_day.modulate.a = 0
	root.add_child(_day)
	_day_sub = Label.new()
	_day_sub.set_anchors_preset(Control.PRESET_CENTER)
	_day_sub.position = Vector2(-300, -40)
	_day_sub.custom_minimum_size = Vector2(600, 0)
	_day_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_day_sub.add_theme_font_size_override("font_size", 24)
	_day_sub.add_theme_color_override("font_color", GOLD)
	_day_sub.modulate.a = 0
	root.add_child(_day_sub)

	# ---- goal banner
	_goal = Label.new()
	_goal.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_goal.position = Vector2(-430, 62)
	_goal.custom_minimum_size = Vector2(860, 0)
	_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal.add_theme_font_size_override("font_size", 22)
	_goal.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	_goal.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_goal.add_theme_constant_override("shadow_offset_x", 2)
	_goal.add_theme_constant_override("shadow_offset_y", 2)
	_goal.visible = false
	root.add_child(_goal)

	# ---- narration panel
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 196          # clear of the map in the corner, however tall the box grows
	_panel.offset_right = -50
	_panel.offset_top = -170
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN          # a long verse makes the box taller instead of being cut off
	_panel.offset_bottom = -22
	_panel.add_theme_stylebox_override("panel", _style(Color(0.05, 0.045, 0.08, 0.84), Color(0.85, 0.7, 0.35, 0.65), 10, 18))
	root.add_child(_panel)
	var v := VBoxContainer.new()
	_panel.add_child(v)
	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 18)
	v.add_child(_speaker)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.fit_content = true
	_text.scroll_active = false
	_text.add_theme_font_size_override("normal_font_size", 25)
	_text.add_theme_font_size_override("italics_font_size", 25)
	v.add_child(_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(row)
	_next = _btn("Next  >    [Space]", func(): _on_next(), 170)
	if OS.has_feature("mobile") or "--phone" in OS.get_cmdline_user_args():
		_next.custom_minimum_size = Vector2(230, 56)
		_next.add_theme_font_size_override("font_size", 24)
	row.add_child(_next)

	# ---- action bar + hint (interactive phases)
	_actions = HBoxContainer.new()
	_actions.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_actions.position = Vector2(-250, -70)
	_actions.add_theme_constant_override("separation", 8)
	for a in [["Talk [T]", "talk"], ["Pray [P]", "pray"], ["Jump [J]", "jump"], ["Kick [K]", "kick"], ["Angry [R]", "angry"]]:
		_actions.add_child(_btn(a[0], func(): action_requested.emit(a[1]), 92))
	_actions.visible = false
	root.add_child(_actions)
	_hint = Label.new()
	_hint.text = "Move: WASD / Arrows   |   Run: Shift   |   Look: Right-mouse drag   |   Zoom: Wheel"
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.position = Vector2(-300, -108)
	_hint.custom_minimum_size = Vector2(600, 0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
	_hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_hint.visible = false
	root.add_child(_hint)

	# ---- left stack: weather / time / voice-auto + clock readout
	var stack := VBoxContainer.new()
	stack.position = Vector2(16, 58)
	stack.add_theme_constant_override("separation", 6)
	root.add_child(stack)
	_weather_btn = _btn("Weather: Auto", func(): weather_pressed.emit(), 150)
	_time_btn = _btn("Time: Auto", func(): time_pressed.emit(), 150)
	_auto_btn = _btn("Voice auto: Off", _toggle_auto, 150)
	stack.add_child(_weather_btn)
	stack.add_child(_time_btn)
	stack.add_child(_btn("Next day  >>", func(): skipday_pressed.emit(), 150))
	stack.add_child(_btn("Calendar  [L]", func(): toggle_calendar(), 150))
	stack.add_child(_auto_btn)
	var gfx_row := HBoxContainer.new()
	stack.add_child(gfx_row)
	var shown := _btn(tr("Graphics %d") % Gfx.level(), func() -> void: pass, 82)
	var turn := func(by: int) -> void:
		Gfx.change(by)
		shown.text = tr("Graphics %d") % Gfx.level()
		Gfx.apply(get_parent())
	gfx_row.add_child(_btn("-", turn.bind(-1), 30))
	gfx_row.add_child(shown)
	gfx_row.add_child(_btn("+", turn.bind(1), 30))
	_info = Label.new()
	_info.add_theme_font_size_override("font_size", 15)
	_info.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	_info.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_info.add_theme_constant_override("shadow_offset_x", 1)
	_info.add_theme_constant_override("shadow_offset_y", 1)
	stack.add_child(_info)
	_mini = MapView.new()
	_mini.mode = "mini"
	_mini.custom_minimum_size = Vector2(150, 150)
	_mini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(_mini)
	var mb := _btn("Map  [M]", func(): toggle_map(), 150)
	stack.add_child(mb)

	# ---- lives (top right) and breath bar (top centre, only while in deep water)
	_lives_ctl = Control.new()
	_lives_ctl.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_lives_ctl.position = Vector2(-150, 60)
	_lives_ctl.custom_minimum_size = Vector2(130, 30)
	_lives_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lives_ctl.draw.connect(_draw_lives)
	root.add_child(_lives_ctl)
	_breath_ctl = Control.new()
	_breath_ctl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_breath_ctl.position = Vector2(-120, 150)
	_breath_ctl.custom_minimum_size = Vector2(240, 40)
	_breath_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_breath_ctl.draw.connect(_draw_breath)
	_breath_ctl.visible = false
	root.add_child(_breath_ctl)
	_guide = Control.new()
	_guide.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_guide.position = Vector2(-40, 118)
	_guide.custom_minimum_size = Vector2(80, 70)
	_guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guide.draw.connect(_draw_guide)
	_guide.visible = false
	root.add_child(_guide)

	_build_hub()
	_build_map()
	_build_calendar()
	_build_scroll()
	_build_card()

	_veil = ColorRect.new()
	_veil.color = Color.BLACK
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_veil)
	root.move_child(_card, root.get_child_count() - 1)  # title card sits above the black veil

# ------------------------------------------------------------------ panels

func _overlay(title: String) -> Array:
	var o := Control.new()
	o.set_anchors_preset(Control.PRESET_FULL_RECT)
	o.visible = false
	root.add_child(o)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	o.add_child(dim)
	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.custom_minimum_size = Vector2(640, 0)
	card.position = Vector2(-320, -250)
	card.add_theme_stylebox_override("panel", _style(Color(0.93, 0.88, 0.76, 0.97), Color(0.55, 0.42, 0.2), 6, 26))
	o.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	var h := Label.new()
	h.text = title
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_size_override("font_size", 30)
	h.add_theme_color_override("font_color", Color(0.3, 0.22, 0.12))
	v.add_child(h)
	return [o, v, h]

func _build_hub() -> void:
	var r := _overlay("Timeline of Ages")
	_hub = r[0]
	var v: VBoxContainer = r[1]
	var sub := Label.new()
	sub.text = "Select an era to witness and participate in the biblical narrative:"
	sub.add_theme_color_override("font_color", Color(0.38, 0.3, 0.2))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	# the chapters live in a scrolling list so any number of them fit on screen
	_hub_scroll = ScrollContainer.new()
	_hub_scroll.custom_minimum_size = Vector2(0, 380)
	_hub_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_hub_scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	_hub_scroll.add_child(list)
	var n := 0
	for id in GameState.order:
		n += 1
		var b := _btn("%d.  %s" % [n, GameState.shown_title(id)], func(): GameState.start_chapter(id))
		b.custom_minimum_size = Vector2(0, 40)
		if GameState.completed.has(id):
			b.text = "✓  " + b.text
		if id == GameState.current_chapter:
			b.text = "▶  " + b.text
			_hub_current = b
		list.add_child(b)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.add_child(_btn("Main menu", GameState.to_menu, 120))
	row.add_child(_btn("Close", func(): _hub.visible = false, 120))
	v.add_child(row)

func _build_map() -> void:
	var r := _overlay("Map")
	_map_overlay = r[0]
	var v: VBoxContainer = r[1]
	var card: PanelContainer = _map_overlay.get_child(1)
	_map_full = MapView.new()
	_map_full.mode = "full"
	_map_full.custom_minimum_size = Vector2(460, 460)
	_map_full.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder := CenterContainer.new()
	holder.add_child(_map_full)
	v.add_child(holder)
	for line in ["White arrow: you   |   Gold diamond: goal   |   Square: place", "Pale dot: animal to name   |   Blue dot: person   |   Up = the way you first faced"]:
		var legend := Label.new()
		legend.text = line
		legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		legend.add_theme_font_size_override("font_size", 14)
		legend.add_theme_color_override("font_color", Color(0.3, 0.22, 0.12))
		v.add_child(legend)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_btn("Close  [M]", func(): _map_overlay.visible = false, 140))
	v.add_child(row)
	card.custom_minimum_size = Vector2(540, 0)
	card.size = Vector2(540, 10)   # shrinks to fit its content
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.call_deferred("set_anchors_and_offsets_preset", Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)

## The calendar page: this month as a grid of days (today in gold), the moon, the season, and how long a day lasts.
func _build_calendar() -> void:
	var r := _overlay("Calendar")
	_cal_overlay = r[0]
	_cal_box = r[1]
	var card: PanelContainer = _cal_overlay.get_child(1)
	card.custom_minimum_size = Vector2(620, 0)
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.call_deferred("set_anchors_and_offsets_preset", Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)

func toggle_calendar() -> void:
	_cal_overlay.visible = not _cal_overlay.visible
	if _cal_overlay.visible:
		_refresh_calendar()

func _cal_label(t: String, size := 16, col := Color(0.3, 0.22, 0.12)) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _refresh_calendar() -> void:
	var Cal := GameState.BibleCal
	for i in range(_cal_box.get_child_count() - 1, 0, -1):    # keep the heading (child 0)
		_cal_box.get_child(i).queue_free()
	var y := GameState.cal_y
	var m := GameState.cal_m
	var d := GameState.cal_d
	if y == 1 and m == 7 and d <= 7:
		_cal_box.add_child(_cal_label("The first week: Day %d of Creation" % d, 22))
		_cal_box.add_child(_cal_label("God worked six days and rested on the seventh. A day was counted from evening to morning.", 15))
	else:
		_cal_box.add_child(_cal_label("%s  -  year ~%d of the world" % [Cal.month_name(m), y], 22))
		_cal_box.add_child(_cal_label(Cal.month_note(m), 15))
	var grid := GridContainer.new()
	grid.columns = 10
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	var days := Cal.month_len(m)
	for i in range(1, days + 1):
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(52, 38)
		var bg := Color(0.82, 0.76, 0.62, 0.9)
		var fg := Color(0.3, 0.22, 0.12)
		if i == d:
			bg = Color(0.85, 0.62, 0.15, 1.0)
			fg = Color(1, 1, 1)
		elif i < d:
			bg = Color(0.72, 0.66, 0.52, 0.7)
		cell.add_theme_stylebox_override("panel", _style(bg, Color(0.55, 0.42, 0.2), 4, 3))
		var lbl := _cal_label(str(i), 17, fg)
		var ml: float = Cal.moon_light(i)
		if i == 1:
			lbl.text = "%d
new" % i
		elif i >= 14 and i <= 16 and ml > 0.93:
			lbl.text = "%d
full" % i
		cell.add_child(lbl)
		grid.add_child(cell)
	var holder := CenterContainer.new()
	holder.add_child(grid)
	_cal_box.add_child(holder)
	_cal_box.add_child(_cal_label("Today: %s   |   Day %d of this chapter   |   %s" % [Cal.long_date(y, m, d), GameState.cal_chapter_days, Cal.moon_name(d)], 16))
	_cal_box.add_child(_cal_label("Months follow the moon: the new moon begins each month, so Passover on the 14th falls at the full moon. A leap month was added about every third year.", 13, Color(0.4, 0.3, 0.18)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	_cal_len_btn = _btn("Day length: %d min" % GameState.day_minutes, func():
		GameState.day_minutes = 5 if GameState.day_minutes == 20 else (10 if GameState.day_minutes == 5 else 20)
		_cal_len_btn.text = "Day length: %d min" % GameState.day_minutes, 180)
	row.add_child(_cal_len_btn)
	row.add_child(_btn("Next day  >>", func():
		_cal_overlay.visible = false
		skipday_pressed.emit(), 150))
	row.add_child(_btn("Close  [L]", func(): _cal_overlay.visible = false, 130))
	_cal_box.add_child(row)

func toggle_map() -> void:
	_map_overlay.visible = not _map_overlay.visible

## Give the HUD the painted terrain once; update_map() then feeds positions every few frames.
func setup_map(tex: ImageTexture, half: float) -> void:
	_mini.tex = tex
	_mini.half = half
	_map_full.tex = tex
	_map_full.half = half

func update_map(pos: Vector3, yaw: float, pins: Array) -> void:
	_mini.set_data(pos, yaw, pins)
	if _map_overlay.visible:
		_map_full.set_data(pos, yaw, pins)

func _build_scroll() -> void:
	var r := _overlay("Genesis")
	_scroll = r[0]
	_scroll_title = r[2]
	var v: VBoxContainer = r[1]
	_scroll_text = RichTextLabel.new()
	_scroll_text.bbcode_enabled = true
	_scroll_text.custom_minimum_size = Vector2(0, 360)
	_scroll_text.add_theme_color_override("default_color", Color(0.2, 0.15, 0.08))
	_scroll_text.add_theme_font_size_override("normal_font_size", 21)
	v.add_child(_scroll_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_btn("Close", func(): _scroll.visible = false, 120))
	v.add_child(row)

## Full-screen title card shown between chapters (over the black veil).
func _build_card() -> void:
	_card = Control.new()
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.modulate.a = 0.0
	root.add_child(_card)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.custom_minimum_size = Vector2(900, 0)
	v.position = Vector2(-450, -150)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	_card.add_child(v)
	_card_ref = Label.new()
	_card_ref.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_ref.add_theme_font_size_override("font_size", 22)
	_card_ref.add_theme_color_override("font_color", GOLD)
	v.add_child(_card_ref)
	_card_title = Label.new()
	_card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_title.add_theme_font_size_override("font_size", 68)
	_card_title.add_theme_color_override("font_color", Color(1, 0.95, 0.82))
	v.add_child(_card_title)
	var line := ColorRect.new()
	line.color = Color(0.93, 0.8, 0.45, 0.8)
	line.custom_minimum_size = Vector2(0, 2)
	var wrap := CenterContainer.new()
	var inner := Control.new()
	inner.custom_minimum_size = Vector2(220, 2)
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner.add_child(line)
	wrap.add_child(inner)
	v.add_child(wrap)
	_card_line = Label.new()
	_card_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_line.add_theme_font_size_override("font_size", 26)
	_card_line.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82))
	v.add_child(_card_line)

func show_card(ref: String, title: String, line: String) -> void:
	_card_ref.text = ref.to_upper()
	_card_title.text = title
	_card_line.text = line
	_card_active = true
	_panel.visible = false
	_skip.visible = false
	create_tween().tween_property(_card, "modulate:a", 1.0, 1.6)

func hide_card(seconds := 1.2) -> void:
	_card_active = false
	var t := create_tween()
	t.tween_property(_card, "modulate:a", 0.0, seconds)

func _draw_lives() -> void:
	for i in 3:
		var c := Vector2(20 + i * 38, 15)
		var col := Color(0.9, 0.16, 0.2) if i < _lives else Color(0.25, 0.2, 0.22, 0.7)
		_lives_ctl.draw_circle(c + Vector2(-5.5, -3), 7.0, col)
		_lives_ctl.draw_circle(c + Vector2(5.5, -3), 7.0, col)
		_lives_ctl.draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -1), c + Vector2(12, -1), c + Vector2(0, 14)]), col)

func _draw_breath() -> void:
	var w := 240.0
	_breath_ctl.draw_rect(Rect2(0, 18, w, 14), Color(0, 0, 0, 0.55))
	var col := Color(0.35, 0.8, 1.0).lerp(Color(1.0, 0.2, 0.15), clamp(1.0 - _breath * 2.5, 0.0, 1.0))
	_breath_ctl.draw_rect(Rect2(2, 20, (w - 4) * _breath, 10), col)
	_breath_ctl.draw_rect(Rect2(0, 18, w, 14), Color(1, 1, 1, 0.5), false, 1.0)
	var f := ThemeDB.fallback_font
	_breath_ctl.draw_string(f, Vector2(0, 12), "BREATH   (hold C / Ctrl to dive)" if _breath > 0.5 else "BREATH   - SURFACE!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.85))

func _draw_guide() -> void:
	var c := Vector2(40, 26)
	var a := _guide_angle
	var pts := PackedVector2Array()
	for p in [Vector2(0, -20), Vector2(14, 14), Vector2(0, 6), Vector2(-14, 14)]:
		pts.append(c + (p as Vector2).rotated(a))
	_guide.draw_colored_polygon(pts, Color(1.0, 0.88, 0.45, 0.95))
	var f := ThemeDB.fallback_font
	_guide.draw_string(f, Vector2(0, 66), "%d m" % int(_guide_dist), HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Color(1, 1, 1, 0.9))

## Arrow pointing at the goal (angle is relative to where the camera looks) plus distance.
func set_guide(active: bool, angle := 0.0, dist := 0.0) -> void:
	_guide.visible = active
	_guide_angle = angle
	_guide_dist = dist
	if active:
		_guide.queue_redraw()

func set_lives(n: int) -> void:
	_lives = n
	_lives_ctl.queue_redraw()

func set_breath(ratio: float, show: bool) -> void:
	_breath = ratio
	_breath_ctl.visible = show
	if show:
		_breath_ctl.queue_redraw()
	_vignette.modulate.a = clamp((0.45 - ratio) * 2.0, 0.0, 1.0) if show else 0.0

func set_underwater(on: bool) -> void:
	create_tween().tween_property(_under, "color:a", 0.5 if on else 0.0, 0.25)

## Dim / restore the screen (deep sleep, dreams).
func set_veil(alpha: float, secs: float) -> void:
	create_tween().tween_property(_dim, "color:a", alpha, secs)

func set_info(t: String) -> void:
	_info.text = t

func set_weather_text(t: String) -> void:
	_weather_btn.text = tr("Weather: ") + t

func set_time_text(t: String) -> void:
	_time_btn.text = tr("Time: ") + t

func set_auto(on: bool) -> void:
	auto_on = on
	_auto_btn.text = tr("Voice auto: ") + tr("ON" if on else "OFF")

func _toggle_auto() -> void:
	set_auto(not auto_on)
	auto_toggled.emit(auto_on)

func _open_hub() -> void:
	_hub.visible = true
	if _hub_current:
		_hub_scroll.ensure_control_visible.call_deferred(_hub_current)

func _open_scroll() -> void:
	var s: Dictionary = GameState.scripture.get(GameState.current_chapter, {})
	_scroll_title.text = s.get("title", "Scripture")
	var t := ""
	for verse in s.get("verses", []):
		t += "[color=#a8761c][b]%s[/b][/color]  %s\n\n" % [verse["v"], tr(String(verse["t"]))]
	_scroll_text.text = t if t != "" else "No scripture text for this chapter yet."
	_scroll.visible = true

func _cycle_speed() -> void:
	_speed_i = (_speed_i + 1) % SPEEDS.size()
	speed = SPEEDS[_speed_i]
	_speed_btn.text = tr("Speed: %sx") % str(speed)
	speed_changed.emit(speed)

# ------------------------------------------------------------------ public API

func set_title(t: String) -> void:
	_title.text = t

func set_zoom_text(pct: int) -> void:
	_zoom_lbl.text = "%d%%" % pct

func fade_in(seconds := 1.5) -> Tween:
	var t := create_tween()
	t.tween_property(_veil, "color:a", 0.0, seconds)
	return t

func fade_out(seconds := 1.0) -> Tween:
	var t := create_tween()
	t.tween_property(_veil, "color:a", 1.0, seconds)
	return t

func show_day(title: String, sub := "") -> void:
	_day.text = title
	_day_sub.text = sub
	var t := create_tween()
	t.tween_property(_day, "modulate:a", 1.0, 1.2)
	t.parallel().tween_property(_day_sub, "modulate:a", 1.0, 1.2)
	t.tween_interval(2.4)
	t.tween_property(_day, "modulate:a", 0.0, 1.6)
	t.parallel().tween_property(_day_sub, "modulate:a", 0.0, 1.6)

## Time between two chapters: the number counts up, so the days are seen to pass.
func show_days_pass(gap: int, sub: String) -> void:
	var years := gap >= 700
	var total := float(gap) / 354.0 if years else float(gap)
	_day_sub.text = sub
	var t := create_tween()
	t.tween_property(_day, "modulate:a", 1.0, 0.6)
	t.parallel().tween_property(_day_sub, "modulate:a", 1.0, 0.6)
	t.tween_method(func(v: float) -> void:
		var n := int(round(v))
		if years:
			_day.text = "%d %s LATER" % [n, "YEAR" if n == 1 else "YEARS"]
		else:
			_day.text = "%d %s LATER" % [n, "DAY" if n == 1 else "DAYS"], 0.0, total, minf(2.6, 0.8 + total * 0.05))
	t.tween_interval(1.8)
	t.tween_property(_day, "modulate:a", 0.0, 1.6)
	t.parallel().tween_property(_day_sub, "modulate:a", 0.0, 1.6)

func show_narration(speaker: String, text: String, voice_len := 0.0) -> void:
	_panel.visible = true
	_actions.visible = false
	_hint.visible = false
	_skip.visible = true
	_speaker.text = "" if speaker == "Narrator" else speaker
	_speaker.add_theme_color_override("font_color", SPEAKER_COLORS.get(speaker, GOLD))
	text = tr(text)
	_text.text = ("[i]%s[/i]" % text) if speaker in ["Narrator", "God"] else text
	_text.visible_ratio = 0.0
	_typing = true
	typing_done = false
	if _tween:
		_tween.kill()
	_tween = create_tween()
	# With a recorded voice, reveal the text in step with the speech.
	var dur: float = (voice_len * 0.92 / speed) if voice_len > 0.0 else clamp(text.length() * 0.02 / speed, 0.4, 6.0)
	_tween.tween_property(_text, "visible_ratio", 1.0, max(0.4, dur))
	_tween.finished.connect(func():
		_typing = false
		typing_done = true)
	if voice_len <= 0.0 and GameState.tts_enabled:
		DisplayServer.tts_stop()
		var voices := DisplayServer.tts_get_voices_for_language(TranslationServer.get_locale().left(2))
		if voices.size() > 0:
			DisplayServer.tts_speak(text, voices[0], 80, 1.0, speed)

func hide_narration() -> void:
	_panel.visible = false
	_skip.visible = false

func show_goal(text: String) -> void:
	_goal.text = tr("GOAL: ") + tr(text)
	_goal.visible = true
	_actions.visible = true
	_hint.visible = true

func hide_goal() -> void:
	_goal.visible = false
	_actions.visible = false
	_hint.visible = false

# ---- naming a creature

var _name_box: PanelContainer
var _name_edit: LineEdit

## Open the box where the player types a creature's name. Answers with name_entered or name_cancelled.
func ask_name() -> void:
	if _name_box == null:
		_build_name_box()
	_name_edit.text = ""
	_name_box.visible = true
	_name_edit.grab_focus()

func _build_name_box() -> void:
	_name_box = PanelContainer.new()
	_name_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_name_box.offset_left = -230
	_name_box.offset_right = 230
	_name_box.offset_top = 130  # high up: a phone's keyboard covers the bottom half
	_name_box.add_theme_stylebox_override("panel", _style(Color(0.05, 0.045, 0.08, 0.92), Color(0.85, 0.7, 0.35, 0.65), 10, 18))
	_goal.get_parent().add_child(_name_box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_name_box.add_child(v)
	var q := Label.new()
	q.text = "What will you call this creature?"
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.add_theme_font_size_override("font_size", 22)
	v.add_child(q)
	_name_edit = LineEdit.new()
	_name_edit.max_length = 24
	_name_edit.placeholder_text = "Type a name..."
	_name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_edit.add_theme_font_size_override("font_size", 24)
	_name_edit.text_submitted.connect(func(_t: String) -> void: _submit_name())
	_name_edit.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventKey and (ev as InputEventKey).pressed and (ev as InputEventKey).keycode == KEY_ESCAPE:
			_name_edit.accept_event()
			_cancel_name())
	v.add_child(_name_edit)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	row.add_child(_btn("Later  [Esc]", _cancel_name, 130))
	row.add_child(_btn("Name it  [Enter]", _submit_name, 160))

func _submit_name() -> void:
	var given := _name_edit.text.strip_edges()
	if given == "":
		_name_edit.grab_focus()
		return
	_name_box.visible = false
	name_entered.emit(given)

func _cancel_name() -> void:
	_name_box.visible = false
	name_cancelled.emit()

func _on_next() -> void:
	if _card_active:
		card_finished.emit()
		return
	if _typing:  # first press finishes the typing effect
		_tween.kill()
		_text.visible_ratio = 1.0
		_typing = false
		typing_done = true
	else:
		advance_requested.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_hub.visible = false
		_scroll.visible = false
		_map_overlay.visible = false
		_cal_overlay.visible = false
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_L and not _card_active:
		toggle_calendar()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M and not _card_active:
		toggle_map()
		get_viewport().set_input_as_handled()
		return
	if _hub.visible or _scroll.visible or _map_overlay.visible or _cal_overlay.visible:
		return
	if _card_active:
		if event.is_action_pressed("advance") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION):
			get_viewport().set_input_as_handled()
			card_finished.emit()
		return
	if not _panel.visible:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION
	if event.is_action_pressed("advance") or clicked:
		get_viewport().set_input_as_handled()
		_on_next()
