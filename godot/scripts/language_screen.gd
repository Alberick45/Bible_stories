extends CanvasLayer
## "Choose your language": shown once, at the first start, and again from the menu's language button. Each language is named
## in its own words (no flags), and the one that matches the device is highlighted.

const Lang := preload("res://scripts/lang.gd")
const VoicePacks := preload("res://scripts/voicepacks.gd")
const GOLD := Color(0.96, 0.78, 0.36)

signal chosen

var closable := false          # opened from the menu: Esc or "back" leaves things as they were

func _ready() -> void:
	layer = 20
	var back := ColorRect.new()
	back.color = Color(0.04, 0.03, 0.08, 0.97)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(middle)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	middle.add_child(box)
	_line(box, "Choose your language", 40, GOLD)
	_line(box, "Choisis ta langue  ·  Elige tu idioma  ·  Escolha seu idioma", 18, Color(1, 1, 1, 0.7))
	var device := OS.get_locale_language()
	if device == "ak":          # Akan devices get Asante Twi
		device = "tw"
	var likely := Lang.current() if closable else (device if Lang.CODES.has(device) else "en")
	for i in Lang.CODES.size():
		var b := Button.new()
		b.text = Lang.NAMES[i]
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.custom_minimum_size = Vector2(420, 54)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(_pick.bind(i))
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		row.add_child(b)
		if not VoicePacks.info(Lang.CODES[i]).is_empty():
			row.add_child(_voice_button(Lang.CODES[i]))
		box.add_child(row)
		if Lang.CODES[i] == likely:
			b.grab_focus.call_deferred()
	_line(box, "You can change this later in the main menu.", 15, Color(1, 1, 1, 0.55))

## Download, progress and removal of one language's recorded voice.
func _voice_button(code: String) -> Button:
	var v := Button.new()
	v.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	v.custom_minimum_size = Vector2(300, 54)
	v.add_theme_font_size_override("font_size", 18)
	var words := func() -> void:
		var job := VoicePacks.busy(code)
		v.disabled = job != null
		if job != null:
			v.text = tr("Downloading voice… %d%%") % int(job.call("percent"))
		elif VoicePacks.installed(code):
			v.text = tr("Voice installed · remove")
		else:
			v.text = tr("Download voice (%d MB)") % int(round(float(VoicePacks.info(code)["size"]) / 1000000.0))
	var watch := func(job: Node) -> void:
		job.connect("finished", func(ok: bool) -> void:
			if not is_instance_valid(v):
				return
			words.call()
			if not ok:
				v.text = tr("Download failed · try again"))
	v.pressed.connect(func() -> void:
		_ask_grown_up(func() -> void:
			if VoicePacks.installed(code):
				VoicePacks.remove(code)
			else:
				watch.call(VoicePacks.download(get_tree(), code))
			words.call()))
	var tick := Timer.new()
	tick.wait_time = 0.5
	tick.autostart = true
	tick.timeout.connect(func() -> void:
		if VoicePacks.busy(code) != null:
			words.call())
	v.add_child(tick)
	if VoicePacks.busy(code) != null:
		watch.call(VoicePacks.busy(code))
	words.call()
	return v

## The same check as "For parents": downloads are a grown-up's choice (they use data and space).
func _ask_grown_up(then: Callable) -> void:
	var gate: CanvasLayer = (load("res://scripts/playtime_screen.gd") as GDScript).new()
	add_child(gate)
	gate.call("ask", then)

func _line(box: VBoxContainer, text: String, size: int, colour: Color) -> void:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	box.add_child(l)

func _pick(index: int) -> void:
	Lang.choose(index)
	chosen.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if closable and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		queue_free()
