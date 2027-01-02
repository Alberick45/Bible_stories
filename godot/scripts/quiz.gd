extends CanvasLayer
## A chapter's trivia quiz, drawn over whatever is on screen. Open it with Quiz.open(parent, id); `closed` fires when the player
## is done, after which it removes itself. Questions come from data/trivia.json.

signal closed

const Scores := preload("res://scripts/scores.gd")
const Online := preload("res://scripts/online.gd")
const UiSfx := preload("res://scripts/ui_sfx.gd")
const Ages := preload("res://scripts/ages.gd")
const Feedback := preload("res://scripts/feedback.gd")
const DATA := "res://data/trivia.json"
const GOLD := Color(0.96, 0.78, 0.36)

var chapter := ""
var score := 0
var index := 0
var questions: Array = []
var _right := ""
var _answers: Array[Button] = []
var _box: VBoxContainer
var _name_edit: LineEdit
var _done := false

static func questions_for(id: String) -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if d is Dictionary and (d as Dictionary).get(id) is Array:
		return (d as Dictionary)[id]
	return []

## Returns null when the chapter has no questions. `offer` asks first (used between chapters).
static func open(parent: Node, id: String, offer := false) -> CanvasLayer:
	var qs := questions_for(id)
	if qs.is_empty():
		return null
	var q: CanvasLayer = (load("res://scripts/quiz.gd") as GDScript).new()
	q.chapter = id
	q.questions = qs
	parent.add_child(q)
	if offer:
		q.call("_show_offer")
	else:
		q.call("_show_question")
	return q

func _init() -> void:
	layer = 20

func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.06, 1.0)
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
	_box.custom_minimum_size = Vector2(940, 0)
	_box.add_theme_constant_override("separation", 12)
	center.add_child(_box)

func _clear() -> void:
	_answers.clear()
	_name_edit = null
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()

func _label(text: String, size: int, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	_box.add_child(l)
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(460, 60)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 25)
	_paint(b, Color(0.16, 0.14, 0.26))
	b.pressed.connect(cb)
	_box.add_child(b)
	return b

func _paint(b: Button, colour: Color) -> void:
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = colour.lightened(0.12) if state == "hover" else (colour.darkened(0.2) if state == "pressed" else colour)
		box.set_corner_radius_all(16)
		box.set_content_margin_all(14)
		if state == "focus":
			box.draw_center = false
			box.set_border_width_all(3)
			box.border_color = GOLD
		b.add_theme_stylebox_override(state, box)

func _title() -> void:
	_label(GameState.shown_title(chapter), 18, GOLD)

func _show_offer() -> void:
	_clear()
	_title()
	_label("Test what you remember?", 36, Color.WHITE)
	_label("%d questions on this chapter" % questions.size(), 18, Color(1, 1, 1, 0.7))
	_button("Take the quiz", _show_question).grab_focus()
	_button("Skip", close)

func _show_question() -> void:
	_clear()
	_title()
	var q: Array = questions[index]
	_label("Question %d of %d" % [index + 1, questions.size()], 22, Color(1, 1, 1, 0.6))
	_label(String(q[0]), 36, Color.WHITE)
	_right = String(q[1])
	var options: Array = q.slice(1, 5)
	options.shuffle()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	_box.add_child(grid)
	var colours: Array[Color] = [Color(0.16, 0.30, 0.62), Color(0.55, 0.22, 0.44), Color(0.62, 0.40, 0.10), Color(0.10, 0.44, 0.44)]
	for i in options.size():
		var text := String(options[i])
		var answer := _button(text, _answer.bind(text))
		answer.reparent(grid, false)
		answer.custom_minimum_size = Vector2(462, 112)
		answer.add_theme_font_size_override("font_size", 30)
		_paint(answer, colours[i % colours.size()])
		_answers.append(answer)
	_button("Leave the quiz", close)

func _answer(text: String) -> void:
	var ok := text == _right
	if ok:
		score += 1
	Feedback.mark(self, ok)
	for b in _answers:
		if b.text == text:
			Feedback.react(b, ok)
		b.disabled = true
		# the right answer turns green, a wrong pick red, the rest fade
		_paint(b, Color(0.12, 0.55, 0.22) if b.text == _right else (Color(0.70, 0.18, 0.16) if b.text == text else Color(0.14, 0.13, 0.18)))
		b.add_theme_color_override("font_disabled_color", Color.WHITE if b.text == _right or b.text == text else Color(1, 1, 1, 0.45))
	var leave := _box.get_child(_box.get_child_count() - 1)
	_box.remove_child(leave)
	leave.queue_free()
	_label("%s   %s" % ["Correct!" if ok else "Not quite.", String((questions[index] as Array)[5])], 26,
		Color(0.5, 0.95, 0.5) if ok else Color(1.0, 0.6, 0.5))
	_button("Next" if index + 1 < questions.size() else "See my score", _advance).grab_focus()

func _advance() -> void:
	index += 1
	if index < questions.size():
		_show_question()
	else:
		_show_result()

func _show_result() -> void:
	_clear()
	_title()
	_label("%d / %d" % [score, questions.size()], 64, GOLD)
	_label("Well done!" if score == questions.size() else "Keep walking through the story.", 22, Color.WHITE)
	_done = true
	if score * 5 >= questions.size() * 4:          # four out of five or better
		UiSfx.play(self, "cheer", -5.0)
	if Scores.player_name() == "" and Ages.online_allowed():
		_label("Pick a nickname (not your real name). It appears with your score on the worldwide leaderboard.\nLeave it empty to stay off it.", 16, Color(1, 1, 1, 0.7))
		_name_edit = LineEdit.new()
		_name_edit.max_length = 16
		_name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
		_name_edit.add_theme_font_size_override("font_size", 24)
		_name_edit.text_submitted.connect(func(_t: String) -> void: close())
		_box.add_child(_name_edit)
		_name_edit.grab_focus()
	_button("Continue", close)

## Saves a finished quiz (never a half-answered one) and goes away.
func close() -> void:
	if is_queued_for_deletion():
		return
	if _done:
		if _name_edit != null and _name_edit.text.strip_edges() != "":
			Scores.set_player_name(_name_edit.text)
		Scores.record(chapter, score)
		Online.sync(get_tree())
	queue_free()
	closed.emit()
