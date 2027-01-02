extends CanvasLayer
## The screens of playtime.gd: "time for a rest" with a mission, "that is all for today", and the grown-ups' settings
## behind a simple check. The game is paused while any of them is up.

signal closed

const Scores := preload("res://scripts/scores.gd")
const Ages := preload("res://scripts/ages.gd")
const GOLD := Color(1.0, 0.88, 0.5)
const DAY_CHOICES: Array[int] = [0, 10, 15, 20, 30, 45, 60, 90, 120, 180]
const SESSION_CHOICES: Array[int] = [0, 5, 10, 15, 20, 30, 45, 60]
const BREAK_CHOICES: Array[int] = [5, 10, 15, 20, 30]
const BED_CHOICES: Array[int] = [0, 18, 19, 20, 21, 22]

var _box: VBoxContainer
var _kind := ""
var _countdown: Label = null
var _was_paused := false
var _mouse := Input.MOUSE_MODE_VISIBLE

func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_was_paused = get_tree().paused
	get_tree().paused = true
	_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.06, 0.16, 1.0)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	_box = VBoxContainer.new()
	_box.custom_minimum_size = Vector2(760, 0)
	_box.add_theme_constant_override("separation", 14)
	center.add_child(_box)

func _process(_delta: float) -> void:
	if _kind == "day" or _kind == "bed":          # left open until morning: a new day has come
		var rules: GDScript = load("res://scripts/playtime.gd")
		var key := Scores.active()
		var t := int(Time.get_unix_time_from_system())
		var clock: Dictionary = rules.clock(key, Time.get_date_string_from_system(), t)
		if rules.verdict(clock, rules.limits(key, Ages.current()), t, int(Time.get_time_dict_from_system()["hour"])) == "":
			_kind = "rested"
			_clear()
			_label("Welcome back!", 52, GOLD)
			_button("Keep playing", _close)
		return
	if _countdown == null or _kind != "break":
		return
	var c := Scores.time_data("time:#%d" % Scores.active())
	var left := int(c.get("rest_until", 0)) - int(Time.get_unix_time_from_system())
	if left <= 0:
		_countdown = null
		_kind = "rested"
		c["session"] = 0
		c["rest_until"] = 0
		c["seen"] = int(Time.get_unix_time_from_system())
		Scores.save_time("time:#%d" % Scores.active(), c)
		_clear()
		_label("Welcome back!", 52, GOLD)
		_button("Keep playing", _close)
		return
	_countdown.text = tr("Back in %d:%02d") % [left / 60, left % 60]

func _close() -> void:
	get_tree().paused = _was_paused
	Input.mouse_mode = _mouse
	closed.emit()
	queue_free()

func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()

func _label(words: String, size: int, colour := Color(0.97, 0.93, 0.84)) -> Label:
	var l := Label.new()
	l.text = words
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(760, 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	_box.add_child(l)
	return l

func _button(words: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = words
	b.custom_minimum_size = Vector2(420, 58)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(cb)
	_box.add_child(b)
	return b

func _mission() -> String:
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/missions.json"))
	if not all is Dictionary:
		return "Stretch, drink some water and look out of the window."
	var list: Array = (all as Dictionary).get(Ages.current(), (all as Dictionary)["explorers"])
	return String(list.pick_random())

## kind: "break", "day" or "bed".
func show_stop(kind: String) -> void:
	_kind = kind
	_clear()
	var titles := {"break": "Time to rest your eyes", "day": "That is all for today", "bed": "It is nearly bedtime"}
	_label(String(titles.get(kind, titles["break"])), 52, GOLD)
	_label("Your place is saved. The story will wait for you." if kind == "break" else "Well played! Come back tomorrow.", 24)
	_label("Your mission away from the screen:", 22, GOLD)
	_label(_mission(), 34)
	var done := _button("I did it!", func() -> void: pass)
	done.pressed.connect(func() -> void:
		var c := Scores.time_data("time:#%d" % Scores.active())
		c["stars"] = int(c.get("stars", 0)) + 1
		Scores.save_time("time:#%d" % Scores.active(), c)
		done.disabled = true
		done.text = tr("Well done!  Stars: %d") % int(c["stars"]))
	_countdown = _label("", 30) if kind == "break" else null
	_button("Grown-ups", func() -> void: _gate(show_settings))
	if not OS.has_feature("web"):
		_button("Close the game", func() -> void: get_tree().quit())

## The menu's way in.
func show_parents() -> void:
	_kind = "parents"
	_gate(show_settings)

## Runs `then` once a grown-up has passed the check.
func ask(then: Callable) -> void:
	_kind = "parents"
	_gate(func() -> void:
		_close()
		then.call())

## Only a grown-up should get further: their own PIN if they set one, otherwise a sum.
func _gate(then: Callable) -> void:
	var back := _kind
	_countdown = null
	_clear()
	_label("For grown-ups", 44, GOLD)
	var pin := String(Scores.time_data("parent").get("pin", ""))
	var a := randi_range(12, 19)
	var b := randi_range(6, 9)
	_label("Enter your PIN" if pin != "" else tr("What is %d times %d?") % [a, b], 30)
	var entry := LineEdit.new()
	entry.alignment = HORIZONTAL_ALIGNMENT_CENTER
	entry.secret = pin != ""
	entry.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	entry.max_length = 6
	entry.custom_minimum_size = Vector2(260, 60)
	entry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	entry.add_theme_font_size_override("font_size", 30)
	_box.add_child(entry)
	var note := _label("", 20, Color(1.0, 0.6, 0.5))
	var check := func() -> void:
		var typed := entry.text.strip_edges()
		if (pin != "" and typed.sha256_text() == pin) or (pin == "" and typed == str(a * b)):
			then.call()
		else:
			entry.clear()
			note.text = tr("That is not it. Ask a grown-up.")
	entry.text_submitted.connect(func(_t: String) -> void: check.call())
	_button("OK", check)
	_button("Back", func() -> void:
		if back == "parents":
			_close()
		else:
			show_stop(back))
	entry.grab_focus()

func _choice(words: String, key: int, field: String, choices: Array[int], value: int, shown: Callable) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	_box.add_child(row)
	var name := Label.new()
	name.text = words
	name.custom_minimum_size = Vector2(330, 0)
	name.add_theme_font_size_override("font_size", 24)
	row.add_child(name)
	var pick := OptionButton.new()
	pick.custom_minimum_size = Vector2(240, 52)
	pick.add_theme_font_size_override("font_size", 22)
	for i in choices.size():
		pick.add_item(String(shown.call(choices[i])), i)
		if choices[i] == value:
			pick.selected = i
	pick.item_selected.connect(func(i: int) -> void:
		var own := Scores.time_data("limits:#%d" % key)
		own[field] = choices[i]
		Scores.save_time("limits:#%d" % key, own))
	row.add_child(pick)

func show_settings() -> void:
	var key := Scores.active()
	var band := Ages.current()
	_kind = "parents"
	_countdown = null
	_clear()
	_label("Play time", 44, GOLD)
	var me := Scores.profile(key)
	var c := Scores.time_data("time:#%d" % key)
	var used := int(c.get("day", 0)) if String(c.get("date", "")) == Time.get_date_string_from_system() else 0
	_label(tr("%s  ·  played today: %d min  ·  mission stars: %d") % [String(me.get("name", "Player")), used / 60, int(c.get("stars", 0))], 22)
	var lim: Dictionary = preload("res://scripts/playtime.gd").limits(key, band)
	var minutes := func(m: int) -> String: return tr("No limit") if m == 0 else tr("%d minutes") % m
	_choice("A day's play", key, "day", DAY_CHOICES, int(lim["day"]), minutes)
	_choice("One sitting", key, "session", SESSION_CHOICES, int(lim["session"]), minutes)
	_choice("Rest between sittings", key, "break", BREAK_CHOICES, int(lim["break"]), minutes)
	_choice("No play after", key, "bedtime", BED_CHOICES, int(lim["bedtime"]), func(h: int) -> String: return tr("Any time") if h == 0 else "%d:00" % h)
	_button("Allow 15 more minutes today", func() -> void:
		var t := Scores.time_data("time:#%d" % key)
		var day := int(preload("res://scripts/playtime.gd").limits(key, band)["day"]) * 60
		t["date"] = Time.get_date_string_from_system()
		t["extra"] = maxi(int(t.get("day", 0)) - day, int(t.get("extra", 0))) + 900
		t["session"] = 0
		t["rest_until"] = 0
		Scores.save_time("time:#%d" % key, t)
		_close())
	_button("Set or change the PIN", _new_pin)
	_button("Done", func() -> void:
		var t := Scores.time_data("time:#%d" % key)          # a grown-up was here: any break is over
		t["session"] = 0
		t["rest_until"] = 0
		Scores.save_time("time:#%d" % key, t)
		_close())

func _new_pin() -> void:
	_clear()
	_label("Choose a PIN of 4 to 6 numbers", 34, GOLD)
	_label("Leave it empty to go back to the sum.", 20)
	var entry := LineEdit.new()
	entry.alignment = HORIZONTAL_ALIGNMENT_CENTER
	entry.secret = true
	entry.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	entry.max_length = 6
	entry.custom_minimum_size = Vector2(260, 60)
	entry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	entry.add_theme_font_size_override("font_size", 30)
	_box.add_child(entry)
	_button("Save", func() -> void:
		var typed := entry.text.strip_edges()
		if typed == "" or (typed.length() >= 4 and typed.is_valid_int()):
			Scores.save_time("parent", {"pin": "" if typed == "" else typed.sha256_text()})
			show_settings())
	_button("Back", show_settings)
	entry.grab_focus()
