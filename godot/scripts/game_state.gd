extends Node
## Autoload: loads story.json (exported from the web version) and tracks progress.

const PHONE_SCALE := 1.25
const STORY_PATH := "res://data/story.json"
const RELEASE_PATH := "res://data/release.json"

const CHAPTER_TITLES := {
	"creation": "Creation — Genesis 1",
	"eden": "The Garden of Eden — Genesis 2–3",
	"cainabel": "Cain & Abel — Genesis 4",
	"noah": "Noah & the Flood — Genesis 6–9",
	"babel": "Tower of Babel — Genesis 11",
	"abram": "Abram's Call — Genesis 12, 15",
	"hagar": "Hagar & Ishmael — Genesis 16, 21",
	"sodom": "Sodom & Gomorrah — Genesis 18–19",
	"moriah": "Mount Moriah — Genesis 22",
	"rebekah": "A Wife for Isaac — Genesis 24",
	"esau": "Jacob & Esau — Genesis 25, 27",
	"laban": "Jacob, Laban, Leah & Rachel — Genesis 29–30",
	"peniel": "The Return & Peniel — Genesis 31–33",
	"joseph": "Joseph's Dream — Genesis 37",
	"bethel": "Jacob at Bethel — Genesis 28",
	"potiphar": "Joseph in Potiphar's House — Genesis 39",
	"cupbearer": "The Cupbearer & the Baker — Genesis 40",
	"pharaoh": "Pharaoh's Dreams — Genesis 41",
	"famine": "The Famine & the Brothers — Genesis 42",
	"cup": "Benjamin & the Silver Cup — Genesis 43–44",
	"israel": "I Am Joseph — Genesis 45–50",
	"bondage": "Bondage & the Basket — Exodus 1–2",
	"bush": "The Burning Bush — Exodus 3–4",
	"plagues": "The Plagues of Egypt — Exodus 5–10",
	"passover": "Passover & the Exodus — Exodus 11–13",
	"redsea": "The Red Sea — Exodus 14–15",
	"wilderness": "Manna & the Rock — Exodus 15–17",
	"sinai": "Mount Sinai — Exodus 19–20, 24",
	"calf": "The Golden Calf — Exodus 32–34",
	"tabernacle": "The Tabernacle — Exodus 25–40",
}

var order: Array = []
var released: Array = []              # chapter ids players can open (the rest show as "coming soon")
var coming_soon_books: Array = []     # [{title, ref, note}] shown after the last released chapter
var banner: String = ""
var show_coming_soon: bool = false
var chapters: Dictionary = {}
var scripture: Dictionary = {}
var interludes: Dictionary = {}
var titles: Dictionary = {}           # titles of the chapters whose titles come with the story data
var looks: Dictionary = {}            # how those chapters look: {theme, player, shirt, hour, trees, fauna, relief}
var current_chapter: String = ""
var completed: Dictionary = {}  # chapter_id -> true
var tts_enabled: bool = false
var came_from_intro := false
var profile_asked := false     # "Who is playing?" is asked once each time the game is started

# ---- the calendar (see biblecal.gd): the current date in the story, carried from one chapter to the next
const BibleCal := preload("res://scripts/biblecal.gd")
var cal_y := 1
var cal_m := 7
var cal_d := 1
var cal_set := false
var cal_flow := false         # true while moving straight on to the next chapter in the story
var cal_chapter_days := 1     # which day of this chapter it is
var day_minutes := 10         # real minutes for a full day and night (5, 10 or 20)

func _ready() -> void:
	preload("res://scripts/cursors.gd").apply(get_tree())
	if OS.has_feature("mobile") or "--phone" in OS.get_cmdline_user_args():          # bigger words and buttons on a hand-held screen
		get_tree().root.content_scale_factor = PHONE_SCALE
	preload("res://scripts/lang.gd").apply()
	if not has_node("DragScroll"):          # swipe anywhere on a list
		var swipes: Node = (load("res://scripts/drag_scroll.gd") as GDScript).new()
		swipes.name = "DragScroll"
		add_child(swipes)
	if not has_node("Playtime"):          # daily limits and breaks
		var playtime: Node = (load("res://scripts/playtime.gd") as GDScript).new()
		playtime.name = "Playtime"
		add_child(playtime)
	var f :=FileAccess.open(STORY_PATH, FileAccess.READ)
	if f == null:
		push_error("Missing %s — run `node tools/export_story.mjs`" % STORY_PATH)
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	order = data["order"]
	chapters = data["chapters"]
	scripture = data.get("scripture", {})
	interludes = data.get("interludes", {})
	titles = data.get("titles", {})
	looks = data.get("looks", {})
	_load_release()

## data/release.json says which chapters players can open and what is "coming soon". No file means everything is released.
func _load_release() -> void:
	released = order.duplicate()
	var rf := FileAccess.open(RELEASE_PATH, FileAccess.READ)
	if rf == null:
		return
	var rdata: Variant = JSON.parse_string(rf.get_as_text())
	if rdata is Dictionary:
		var rd: Dictionary = rdata
		released = rd.get("released", released)
		banner = String(rd.get("banner", ""))
		coming_soon_books = rd.get("coming_soon_books", [])

func is_released(id: String) -> bool:
	return released.has(id)

func next_released_after(id: String) -> String:
	var i := order.find(id)
	if i >= 0 and i + 1 < order.size() and is_released(order[i + 1]):
		return order[i + 1]
	return ""

func title_of(id: String) -> String:
	return CHAPTER_TITLES.get(id, titles.get(id, id.capitalize()))

## The heading as the player reads it; `title_of` stays in English for the code that picks books out of it.
func shown_title(id: String) -> String:
	var parts := title_of(id).split(" — ")
	for i in parts.size():
		parts[i] = tr(parts[i])
	return " — ".join(parts)

func cal_abs() -> int:
	return BibleCal.to_abs(cal_y, cal_m, cal_d)

## Called when a chapter begins: moves the date to the chapter's own date and returns how many days passed since the last chapter (0 if none).
func cal_enter(id: String) -> int:
	var a: Array = BibleCal.anchor(id)
	if a.is_empty():
		a = looks.get(id, {}).get("date", [])          # later books bring their own (approximate) dates
	if a.is_empty():
		return 0
	var gap := 0
	if cal_set and cal_flow:
		gap = BibleCal.to_abs(int(a[0]), int(a[1]), int(a[2])) - cal_abs()
	cal_y = int(a[0])
	cal_m = int(a[1])
	cal_d = int(a[2])
	cal_set = true
	cal_flow = false
	cal_chapter_days = 1
	return maxi(gap, 0)

func cal_advance(n: int) -> void:
	var a := BibleCal.from_abs(cal_abs() + n)
	cal_y = int(a[0])
	cal_m = int(a[1])
	cal_d = int(a[2])
	cal_chapter_days += n

func start_chapter(id: String) -> void:
	current_chapter = id
	get_tree().change_scene_to_file("res://scenes/chapter.tscn")

func finish_chapter() -> void:
	completed[current_chapter] = true
	preload("res://scripts/scores.gd").mark_completed(current_chapter)
	var nxt := next_released_after(current_chapter)
	if nxt != "":
		cal_flow = true
		start_chapter(nxt)
	else:
		show_coming_soon = banner != ""       # the menu shows the "more chapters are coming soon" message once
		to_menu()

func to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
