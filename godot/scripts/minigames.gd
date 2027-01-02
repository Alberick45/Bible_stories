extends CanvasLayer
## Short games made from whatever chapter is being played, so every chapter (and every new one) has them with no extra writing.
## Kinds: spot, count, match (pictures); spell, missing (words); who, order, book (verses); trivia. Ages pick among them (ages.gd).
## There are no timers and no way to fail: a wrong answer makes a soft sound and you try again. There is always a Skip button.

signal closed

const Ages := preload("res://scripts/ages.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Quiz := preload("res://scripts/quiz.gd")
const UiSfx := preload("res://scripts/ui_sfx.gd")
const Feedback := preload("res://scripts/feedback.gd")
const GOLD := Color(0.96, 0.78, 0.36)

## Animals with a clear picture, easiest to tell apart first.
const PICTURES: Array[String] = ["lion", "sheep", "cow", "elephant", "giraffe", "dove", "horse", "camel", "zebra", "goat", "bear", "fox", "deer", "wolf", "eagle", "donkey"]
const NAMES := {"sheep": "sheep", "cow": "cow", "deer": "deer", "rabbit": "rabbit", "donkey": "donkey"}
const WORDS: Array[String] = ["ark", "god", "sea", "son", "man", "king", "lamb", "dove", "lion", "star", "fire", "tree", "rain", "wall", "well", "harp", "city", "boat", "rock", "road",
	"angel", "bread", "water", "stone", "house", "light", "earth", "heart", "sword", "crown", "river", "sheep", "camel", "altar", "peace", "faith", "night", "field",
	"temple", "garden", "heaven", "mother", "father", "people", "prayer", "scroll", "famine", "spirit", "mountain", "shepherd", "prophet", "brother", "children", "covenant"]
const SPEAKERS: Array[String] = ["God", "Moses", "David", "Joshua", "Elijah", "Ruth", "Daniel", "Solomon", "Esther", "Isaiah", "Jeremiah", "Job"]
const BOOKS: Array[String] = ["Genesis", "Exodus", "Numbers", "Joshua", "Judges", "Ruth", "1 Samuel", "2 Samuel", "1 Kings", "2 Kings", "Esther", "Job", "Psalms", "Proverbs", "Isaiah", "Jeremiah", "Ezekiel", "Daniel", "Hosea", "Joel", "Amos", "Jonah", "Micah", "Zechariah", "Malachi", "Matthew", "Mark", "Luke", "John", "Acts", "Romans", "1 Corinthians", "2 Corinthians", "Galatians", "Ephesians", "Philippians", "Colossians", "1 Thessalonians", "2 Thessalonians", "1 Timothy", "2 Timothy", "Titus", "Philemon", "Hebrews", "James", "1 Peter", "2 Peter", "1 John", "2 John", "Jude", "Revelation"]

var rounds: Array = []
var index := 0
var _picked: Array = []          # order and match: what has been chosen so far
var _box: VBoxContainer
var _buttons: Array[Button] = []
var _speak := false
var pause := Feedback.SECONDS      # time to enjoy the tick before the next round (the tests set 0)
var _busy := false

# ------------------------------------------------------------------ making the rounds (no screen needed: the tests call these)

static func _shuffled(list: Array, rng: RandomNumberGenerator) -> Array:
	var out := list.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = out[i]
		out[i] = out[j]
		out[j] = t
	return out

static func _lines(id: String) -> Array:
	return (GameState.chapters.get(id, []) as Array).filter(func(b: Dictionary) -> bool: return b["type"] == "narrative")

## The animals the chapter's scene brings on, then others to choose between.
static func animals(id: String, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	var path := "res://scripts/chapters/%s.gd" % id
	if ResourceLoader.exists(path):
		var scene: Variant = (load(path) as GDScript).get_script_constant_map().get("SCENE")
		if scene is Dictionary:
			for b: Array in ((scene as Dictionary).get("beasts", {}) as Dictionary).values():
				if PICTURES.has(String(b[0])) and not out.has(String(b[0])):
					out.append(String(b[0]))
	out = _shuffled(out, rng)
	for s: String in _shuffled(PICTURES.slice(0, 12), rng):
		if not out.has(s):
			out.append(s)
	return out

static func animal_name(species: String) -> String:
	return String(NAMES.get(species, species))

## Words from our list that really are in this chapter's narration.
static func words_in(id: String, longest: int, rng: RandomNumberGenerator) -> Array:
	var text := " "
	for b: Dictionary in _lines(id):
		text += String(b["text"]).to_lower() + " "
	var out: Array = []
	for w in WORDS:
		if w.length() <= longest and RegEx.create_from_string("\\b" + w + "\\b").search(text) != null:
			out.append(w)
	return _shuffled(out, rng)

static func _choice(prompt: String, right: String, others: Array, n: int, rng: RandomNumberGenerator) -> Dictionary:
	var options: Array = [right]
	for o: String in others:
		if options.size() >= n:
			break
		if not options.has(o):
			options.append(o)
	return {"type": "choice", "prompt": prompt, "answer": right, "options": _shuffled(options, rng)}

static func _short(text: String, limit: int) -> String:
	if text.length() <= limit:
		return text
	var cut := text.rfind(" ", limit)
	return text.left(cut if cut > 0 else limit) + "..."

static func make(kind: String, id: String, band: String, rng: RandomNumberGenerator) -> Array:
	var b: Dictionary = Ages.BANDS.get(band, Ages.BANDS["adventurers"])
	var n := int(b["rounds"])
	var choices := int(b["choices"])
	var out: Array = []
	match kind:
		"spot":
			var list := animals(id, rng)
			for i in n:
				var right := String(list[i % list.size()])
				var r := _choice("Spot the %s!" % animal_name(right), right, _shuffled(list.filter(func(s: String) -> bool: return s != right), rng), choices, rng)
				r["pictures"] = true
				out.append(r)
		"count":
			var list := animals(id, rng)
			for i in n:
				var many := rng.randi_range(1, 3 if band == "lambs" else 5)
				var species := String(list[i % list.size()])
				var near: Array = []
				for d: int in [1, -1, 2, -2, 3]:
					if many + d >= 1:
						near.append(str(many + d))
				var r := _choice("How many can you count?", str(many), near, choices, rng)
				r["show"] = [species, many]
				out.append(r)
		"match":
			var pairs := 3 if band == "sprouts" else 6
			var list := animals(id, rng).slice(0, pairs)
			out.append({"type": "match", "prompt": "Find the pairs", "cards": _shuffled(list + list, rng)})
		"spell":
			for w: String in words_in(id, 6 if band == "explorers" else 9, rng).slice(0, n):
				out.append({"type": "spell", "prompt": "Spell the word from the story", "answer": w.to_upper(), "letters": _shuffled(Array(w.to_upper().split("")), rng)})
		"missing":
			var words := words_in(id, 10, rng)
			for w: String in words:
				if out.size() >= n:
					break
				var find := RegEx.create_from_string("(?i)\\b" + w + "\\b")
				for line: Dictionary in _shuffled(_lines(id), rng):
					var text := String(line["text"])
					if text.length() <= 170 and find.search(text) != null:
						var gap := find.sub(text, "_____", true)
						out.append(_choice("Which word is missing?\n\n" + gap, w, _shuffled(words + WORDS.slice(0, 12), rng), choices, rng))
						break
		"who":
			var here: Array = []
			var quotes: Array = []
			for line: Dictionary in _lines(id):
				var who := String(line.get("character", "Narrator"))
				if who in ["Narrator", "Woman"]:
					continue
				if not here.has(who):
					here.append(who)
				var text := String(line["text"])
				# a line that names its speaker, or reports who said it, would give the game away
				if not text.containsn(who) and RegEx.create_from_string("(?i)\\b(said|saith|answered)\\b").search(text) == null:
					quotes.append([who, text])
			for q: Array in _shuffled(quotes, rng).slice(0, n):
				out.append(_choice("Who said it?\n\n“%s”" % _short(String(q[1]), 170), String(q[0]), _shuffled(here, rng) + _shuffled(SPEAKERS, rng), choices, rng))
		"order":
			var lines := _lines(id)
			if lines.size() >= 3:
				var count := mini(4 if band == "teens" else 3, lines.size())
				var parts: Array = []
				for i in count:
					parts.append(_short(String((lines[i * lines.size() / count] as Dictionary)["text"]), 90))
				out.append({"type": "order", "prompt": "Put the story in order: what happened first?", "answer": parts, "options": _shuffled(parts, rng)})
		"book":
			var found := RegEx.create_from_string("— ([1-3] )?[A-Za-z]+( of [A-Z][a-z]+)?").search(GameState.title_of(id))
			if found != null:
				var right := found.get_string().trim_prefix("— ")
				if right == "Psalm":
					right = "Psalms"
				for line: Dictionary in _shuffled(_lines(id), rng).slice(0, n):
					out.append(_choice("Which book is this from?\n\n“%s”" % _short(String(line["text"]), 170), right, _shuffled(BOOKS, rng), choices, rng))
		"trivia":
			for q: Array in _shuffled(Quiz.questions_for(id), rng).slice(0, n):
				out.append(_choice(String(q[0]), String(q[1]), _shuffled(q.slice(2, 5), rng), choices, rng))
	return out

## The rounds of one break (turn = how many breaks there have been in this chapter) or of the chapter's finale.
static func plan(id: String, band: String, finale: bool, turn: int, rng: RandomNumberGenerator) -> Array:
	var b: Dictionary = Ages.BANDS.get(band, {})
	if b.is_empty():
		return []
	var kinds: Array = b["finale"] if finale else b["breaks"]
	if finale:
		var out: Array = []
		for k: String in kinds:
			out.append_array(make(k, id, band, rng))
		return out
	for i in kinds.size():          # this chapter may not have material for a kind (say, nobody speaks): take the next
		var got := make(String(kinds[(turn + i) % kinds.size()]), id, band, rng)
		if not got.is_empty():
			return got.slice(0, 2)
	return make("spot", id, band, rng).slice(0, 2)

# ------------------------------------------------------------------ the screen

## Returns null when there is nothing to play.
static func open(parent: Node, id: String, band: String, finale: bool, turn := 0) -> CanvasLayer:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var list := plan(id, band, finale, turn, rng)
	if list.is_empty():
		return null
	var game: CanvasLayer = (load("res://scripts/minigames.gd") as GDScript).new()
	game.rounds = list
	game._speak = bool(Ages.info(band).get("speak", false))
	parent.add_child(game)
	game.call("_show")
	return game

func _init() -> void:
	layer = 20

func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.06, 0.14, 0.95)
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
	_buttons.clear()
	_picked.clear()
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

func _button(parent: Node, text: String, cb: Callable, size := Vector2(0, 56), font := 24) -> Button:
	var b := Button.new()
	b.text = text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", font)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _row(columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 14)
	_box.add_child(g)
	return g

## A photograph of one of the game's own animals, on a button-sized card.
static func picture(species: String, side: int) -> TextureRect:
	var vp := SubViewport.new()
	vp.size = Vector2i(side, side)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var animal := Fauna.create(species)
	animal.process_mode = Node.PROCESS_MODE_DISABLED          # stand still for the photograph (and do not wander off)
	var pivot := Node3D.new()          # the animal picks its own heading when it appears: turn the stand it is on instead
	pivot.rotation.y = deg_to_rad(65.0)
	vp.add_child(pivot)
	pivot.add_child(animal)
	animal.rotation.y = 0.0
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 25, 0)
	vp.add_child(sun)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	vp.add_child(cam)
	var pic := TextureRect.new()
	pic.custom_minimum_size = Vector2(side, side)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.add_child(vp)
	pic.texture = vp.get_texture()
	pic.ready.connect(func() -> void:
		if is_instance_valid(animal) and animal.is_inside_tree():
			animal.rotation.y = 0.0
		_frame(animal, cam), CONNECT_DEFERRED)
	return pic

## Point the camera so the whole animal is in the picture, whatever its size.
static func _frame(animal: Node3D, cam: Camera3D) -> void:
	if not is_instance_valid(animal) or not animal.is_inside_tree():
		return          # the screen moved on before the picture was framed
	var box := AABB()
	var first := true
	for n: Node in animal.find_children("*", "VisualInstance3D", true, false):
		var v := n as VisualInstance3D
		var part: AABB = v.global_transform * v.get_aabb()
		box = part if first else box.merge(part)
		first = false
	if first:
		box = AABB(Vector3(-0.5, 0, -0.5), Vector3.ONE)
	var centre := box.get_center()
	cam.size = maxf(box.size.y, maxf(box.size.x, box.size.z)) * 1.15
	cam.position = centre + Vector3(0, 0.25, 1.0).normalized() * (cam.size * 3.0)
	cam.look_at(centre)
	# then make it a photograph, not a film: but not before the animal has had a moment to appear
	var view := cam.get_viewport() as SubViewport
	var wait := Timer.new()          # it lives inside the picture, so it goes when the picture goes
	wait.one_shot = true
	wait.wait_time = 0.6
	wait.autostart = true
	wait.timeout.connect(view.set_update_mode.bind(SubViewport.UPDATE_ONCE))
	view.add_child(wait)

func _say(text: String) -> void:
	if not _speak or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if not voices.is_empty():
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(text, voices[0])

func _show() -> void:
	_clear()
	var r: Dictionary = rounds[index]
	var prompt := String(r["prompt"])
	_label(prompt, 40 if prompt.length() < 40 else 30, Color.WHITE)
	_say(prompt)
	match String(r["type"]):
		"choice":
			if r.has("show"):
				var shown := _row(5)
				for i in int(r["show"][1]):
					shown.add_child(picture(String(r["show"][0]), 140))
			var pictures := bool(r.get("pictures", false))
			var grid := _row((r["options"] as Array).size() if pictures or r.has("show") else 2)
			for o: String in r["options"]:
				if pictures:
					var card := _button(grid, "", _choose.bind(o), Vector2(230, 230))
					card.add_child(picture(o, 230))
					card.set_meta("answer", o)
					_buttons.append(card)
				else:
					var choice := _button(grid, o, _choose.bind(o), Vector2(150 if r.has("show") else 443, 100), 30)
					choice.set_meta("answer", o)
					_buttons.append(choice)
		"spell":
			var word := _label("_ ".repeat(String(r["answer"]).length()), 48, GOLD)
			word.name = "Word"
			var tiles := _row((r["letters"] as Array).size())
			for letter: String in r["letters"]:
				var tile := _button(tiles, letter, func() -> void: pass, Vector2(70, 70), 34)
				tile.pressed.connect(_letter.bind(tile, word))
				_buttons.append(tile)
		"order":
			for part: String in r["options"]:
				var line := _button(_box, part, func() -> void: pass, Vector2(860, 66), 25)
				line.pressed.connect(_ordered.bind(line, part))
				_buttons.append(line)
		"match":
			var many := (r["cards"] as Array).size() > 8          # three rows must fit a phone's height
			var cards := _row(3 if (r["cards"] as Array).size() <= 6 else (6 if many else 4))
			for species: String in r["cards"]:
				var card := _button(cards, "?", func() -> void: pass, Vector2(150, 150), 60)
				card.set_meta("answer", species)
				card.pressed.connect(_flip.bind(card))
				_buttons.append(card)
	_button(_box, "Skip", close, Vector2(200, 50), 22).size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func _sound(kind: String) -> void:
	UiSfx.play(self, kind, -6.0)

func _choose(answer: String) -> void:
	var r: Dictionary = rounds[index]
	if answer == String(r["answer"]):
		_next()
		return
	Feedback.mark(self, false)
	for b in _buttons:
		if String(b.get_meta("answer")) == answer:
			Feedback.react(b, false)
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.35)

func _letter(tile: Button, word: Label) -> void:
	var want := String(rounds[index]["answer"])
	if tile.text != want[_picked.size()]:
		Feedback.mark(self, false)
		Feedback.react(tile, false)
		return
	Feedback.react(tile, true)
	_sound("click")
	_picked.append(tile.text)
	tile.disabled = true
	word.text = " ".join(PackedStringArray(_picked)) + " _".repeat(want.length() - _picked.size())
	if _picked.size() == want.length():
		_next()

func _ordered(line: Button, part: String) -> void:
	var want: Array = rounds[index]["answer"]
	if part != String(want[_picked.size()]):
		Feedback.mark(self, false)
		Feedback.react(line, false)
		return
	Feedback.react(line, true)
	_sound("click")
	_picked.append(part)
	line.disabled = true
	line.text = "%d.  %s" % [_picked.size(), part]
	if _picked.size() == want.size():
		_next()

func _flip(card: Button) -> void:
	if card.disabled or card.get_child_count() > 0 or _picked.size() >= 2:
		return
	card.text = ""
	card.add_child(picture(String(card.get_meta("answer")), 150))
	_picked.append(card)
	if _picked.size() < 2:
		return
	var a: Button = _picked[0]
	var b: Button = _picked[1]
	if a.get_meta("answer") == b.get_meta("answer"):
		Feedback.react(a, true)
		Feedback.react(b, true)
		a.disabled = true
		b.disabled = true
		_picked.clear()
		if _buttons.all(func(c: Button) -> bool: return c.disabled):
			_next()
		else:
			Feedback.mark(self, true)
		return
	Feedback.mark(self, false)
	Feedback.react(a, false)
	Feedback.react(b, false)
	var held := index
	await get_tree().create_timer(0.9).timeout
	if held != index or not is_instance_valid(a):
		return
	for c: Button in [a, b]:
		for pic: Node in c.get_children():
			c.remove_child(pic)
			pic.queue_free()
		c.text = "?"
	_picked.clear()

func _next() -> void:
	Feedback.mark(self, true)
	if pause > 0.0:          # hold the finished round on screen; taps wait
		_busy = true
		for b in _buttons:
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		await get_tree().create_timer(pause).timeout
		_busy = false
	index += 1
	if index < rounds.size():
		_show()
		return
	_clear()
	_label("Well done!", 56, GOLD)
	_say("Well done!")
	_sound("cheer")
	_button(_box, "Carry on with the story", close).grab_focus()

## For the tests: play the current round correctly.
func solve() -> void:
	if _busy:
		return
	if index >= rounds.size():
		close()
		return
	var r: Dictionary = rounds[index]
	var held := index
	match String(r["type"]):
		"choice":
			_choose(String(r["answer"]))
		"spell":
			var word := _box.get_node("Word") as Label
			for letter: String in String(r["answer"]).split(""):
				for b in _buttons:
					if held == index and b.text == letter and not b.disabled:
						_letter(b, word)
						break
		"order":
			var options: Array = r["options"]
			for part: String in r["answer"]:
				if held == index:
					_ordered(_buttons[options.find(part)], part)
		"match":
			for a in _buttons.duplicate():
				if held != index or a.disabled:
					continue
				_flip(a)
				for b in _buttons.duplicate():
					if held == index and b != a and not b.disabled and b.get_meta("answer") == a.get_meta("answer"):
						_flip(b)
						break

func close() -> void:
	if is_queued_for_deletion():
		return
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
	queue_free()
	closed.emit()
