extends CanvasLayer
## "Who is playing?" Round profile pictures, as on a family's TV or console: tap yours to play, "+" to add someone, and
## Manage to rename, change picture or age, or delete. Asked each time the game starts.
## Profile names stay on this computer (scores.gd). The worldwide board uses a separate nickname, asked for after a quiz.

signal closed

const Ages := preload("res://scripts/ages.gd")
const Scores := preload("res://scripts/scores.gd")
const MiniGames := preload("res://scripts/minigames.gd")
const GOLD := Color(1.0, 0.88, 0.5)
const SIDE := 150

## The pictures to choose from: the game's own animals, each on its own colour.
const AVATARS: Array[String] = ["lion", "sheep", "elephant", "giraffe", "camel", "zebra", "dove", "horse", "bear", "fox", "deer", "goat"]
const COLOURS: Array[String] = ["3b6fd4", "c2477a", "2f9e6e", "b8651f", "7a52c7", "c23b3b", "1f8fa8", "5c8a2a", "a14fa0", "b5891c", "4a5ab0", "2a7f5f"]

var _box: VBoxContainer
var _managing := false

static func open(parent: Node) -> CanvasLayer:
	var p: CanvasLayer = (load("res://scripts/profiles.gd") as GDScript).new()
	parent.add_child(p)
	p.call("_show_list")
	return p

static func describe(profile: Dictionary) -> String:
	return "%s  ·  %s" % [profile.get("name", ""), Ages.label(String(profile.get("age", "")))]

static func colour_of(animal: String) -> Color:
	return Color(COLOURS[maxi(AVATARS.find(animal), 0) % COLOURS.size()])

## A round picture: a disc of colour with the animal standing on it. With no animal it is the empty "+" circle.
static func circle(animal: String, side: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(side, side)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var mid := c.size * 0.5
		var r := side * 0.48
		if animal == "":
			c.draw_circle(mid, r, Color(1, 1, 1, 0.06))
			for i in 24:
				c.draw_arc(mid, r, TAU * i / 24.0, TAU * (i + 0.6) / 24.0, 6, GOLD, 3.0, true)
			c.draw_line(mid - Vector2(r * 0.4, 0), mid + Vector2(r * 0.4, 0), GOLD, side * 0.06, true)
			c.draw_line(mid - Vector2(0, r * 0.4), mid + Vector2(0, r * 0.4), GOLD, side * 0.06, true)
		else:
			c.draw_circle(mid, r, colour_of(animal))
			c.draw_arc(mid, r, 0.0, TAU, 64, Color(1, 1, 1, 0.55), 3.0, true))
	if animal != "":
		var inner := int(side * 0.74)          # small enough that its corners stay inside the disc
		var pic := MiniGames.picture(animal, inner)
		pic.position = Vector2.ONE * (side - inner) * 0.5
		pic.size = Vector2.ONE * inner
		c.add_child(pic)
	return c

func _init() -> void:
	layer = 30

func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.03, 0.08, 1.0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	_box = VBoxContainer.new()
	_box.custom_minimum_size = Vector2(900, 0)
	_box.add_theme_constant_override("separation", 14)
	center.add_child(_box)

func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()

func _label(parent: Node, text: String, size: int, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	parent.add_child(l)
	return l

func _button(parent: Node, text: String, cb: Callable, width := 420, height := 48) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, height)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 19)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _row() -> HFlowContainer:
	var f := HFlowContainer.new()
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("h_separation", 24)
	f.add_theme_constant_override("v_separation", 18)
	_box.add_child(f)
	return f

## A circle you can tap, with up to two lines under it.
func _tile(parent: Node, animal: String, title: String, under: String, cb: Callable, side := SIDE) -> Button:
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(side + 30, 0)
	parent.add_child(column)
	var b := Button.new()
	b.flat = true
	b.custom_minimum_size = Vector2(side, side)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(cb)
	b.add_child(circle(animal, side))
	column.add_child(b)
	if title != "":
		_label(column, title, 21, Color.WHITE)
	if under != "":
		_label(column, under, 14, Color(1, 1, 1, 0.65))
	return b

# ---------------------------------------------------------------- the circles

func _show_list() -> void:
	_clear()
	var all := Scores.profiles()
	if all.is_empty():
		_managing = false
	_label(_box, "Manage profiles" if _managing else "Who is playing?", 42, GOLD)
	var row := _row()
	var active := Scores.active()
	for p: Dictionary in all:
		var key := int(p["key"])
		var age := Ages.info(String(p["age"]))
		var under := "%s · %s" % [age.get("name", ""), age.get("ages", "")]
		var b := _tile(row, String(p["avatar"]), String(p["name"]), under,
			_show_edit.bind(key) if _managing else _pick.bind(key))
		if _managing:
			_label(b, "✎", 40, Color.WHITE).position = Vector2(SIDE - 40, SIDE - 52)
		elif key == active:
			b.grab_focus.call_deferred()
	if not _managing:
		_tile(row, "", "Add new profile", "", _show_new_age)
	if not all.is_empty():
		_button(_box, "Done" if _managing else "Manage profiles", func() -> void:
			_managing = not _managing
			_show_list(), 240, 40)

func _pick(key: int) -> void:
	Scores.set_active(key)
	_done()

func _done() -> void:
	queue_free()
	closed.emit()

# ---------------------------------------------------------------- a new player: age, then name and picture

func _show_new_age() -> void:
	_clear()
	_label(_box, "How old is the new player?", 36, GOLD)
	_ages(_show_new_name)
	_button(_box, "Back", _show_list, 200, 40)

func _show_new_name(band: String) -> void:
	_clear()
	_label(_box, "Pick a name and a picture", 36, GOLD)
	var chosen: Array = [AVATARS[Scores.profiles().size() % AVATARS.size()]]
	var edit := _name_box("")
	_label(_box, "The name is optional.", 15, Color(1, 1, 1, 0.65))
	_avatars(String(chosen[0]), func(animal: String) -> void: chosen[0] = animal)
	var start := _button(_box, "Start", func() -> void:
		Scores.add_profile(edit.text, band, String(chosen[0]))
		_done(), 420, 60)
	edit.text_submitted.connect(func(_t: String) -> void: start.pressed.emit())
	_button(_box, "Back", _show_new_age, 200, 40)
	edit.grab_focus()

func _name_box(text: String) -> LineEdit:
	var edit := LineEdit.new()
	edit.max_length = 16
	edit.text = text
	edit.placeholder_text = "Name"
	edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	edit.custom_minimum_size = Vector2(420, 48)
	edit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	edit.add_theme_font_size_override("font_size", 24)
	_box.add_child(edit)
	return edit

func _ages(chosen: Callable, current := "") -> void:
	for id: String in Ages.ORDER:
		var b := Ages.info(id)
		var btn := _button(_box, "%s  ·  %s\n%s" % [b["name"], b["ages"], b["about"]], chosen.bind(id), 560, 62)
		if id == current:
			btn.grab_focus.call_deferred()
	_label(_box, "The youngest play on a grown-up's lap: doctors advise very little screen time under 2.", 14, Color(1, 1, 1, 0.6))

## Twelve small circles; the chosen one is ringed with gold.
func _avatars(current: String, chosen: Callable) -> void:
	var row := _row()
	row.add_theme_constant_override("h_separation", 6)
	var rings: Array = []
	var now: Array = [current]
	for animal: String in AVATARS:
		var b := _tile(row, animal, "", "", func() -> void:
			now[0] = animal
			chosen.call(animal)
			for ring: Control in rings:
				ring.queue_redraw(), 96)
		var ring := Control.new()
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.draw.connect(func() -> void:
			if now[0] == animal:
				ring.draw_arc(Vector2(48, 48), 47.0, 0.0, TAU, 64, GOLD, 5.0, true))
		b.add_child(ring)
		rings.append(ring)

# ---------------------------------------------------------------- managing one profile

func _show_edit(key: int) -> void:
	_clear()
	var p := Scores.profile(key)
	_label(_box, "Edit profile", 36, GOLD)
	var chosen: Array = [String(p["avatar"])]
	var edit := _name_box(String(p["name"]))
	_avatars(String(chosen[0]), func(animal: String) -> void: chosen[0] = animal)
	var save := func() -> void:
		Scores.rename_profile(key, edit.text)
		Scores.set_avatar(key, String(chosen[0]))
	_button(_box, "Save", func() -> void:
		save.call()
		_show_list(), 420, 56)
	var age := Ages.info(String(p["age"]))
	_button(_box, tr("Change age  (now %s)") % age.get("ages", ""), func() -> void:
		save.call()
		_show_age(key))
	_button(_box, "Delete profile", _show_delete.bind(key)).add_theme_color_override("font_color", Color(1.0, 0.5, 0.45))
	_button(_box, "Cancel", _show_list, 200, 40)

func _show_age(key: int) -> void:
	_clear()
	var p := Scores.profile(key)
	_label(_box, tr("How old is %s?") % p.get("name", ""), 36, GOLD)
	_ages(func(band: String) -> void:
		Scores.set_profile_age(key, band)
		_show_list(), String(p.get("age", "")))
	_button(_box, "Back", _show_edit.bind(key), 200, 40)

func _show_delete(key: int) -> void:
	_clear()
	var p := Scores.profile(key)
	_label(_box, tr("Delete %s?") % p.get("name", ""), 40, Color(1.0, 0.6, 0.5))
	var row := _row()
	_tile(row, String(p["avatar"]), "", "", _show_edit.bind(key))
	_label(_box, "Their finished chapters and scores on this computer will be gone for good.", 19, Color.WHITE)
	_button(_box, "Keep the profile", _show_edit.bind(key), 420, 56).grab_focus.call_deferred()
	_button(_box, "Delete", func() -> void:
		Scores.remove_profile(key)
		_show_list()).add_theme_color_override("font_color", Color(1.0, 0.5, 0.45))
