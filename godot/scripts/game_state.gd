extends Node
## Autoload: loads story.json (exported from the web version) and tracks progress.

const STORY_PATH := "res://data/story.json"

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
}

var order: Array = []
var chapters: Dictionary = {}
var scripture: Dictionary = {}
var interludes: Dictionary = {}
var current_chapter: String = ""
var completed: Dictionary = {}  # chapter_id -> true
var tts_enabled: bool = false
var came_from_intro := false

func _ready() -> void:
	preload("res://scripts/cursors.gd").apply(get_tree())
	var f :=FileAccess.open(STORY_PATH, FileAccess.READ)
	if f == null:
		push_error("Missing %s — run `node tools/export_story.mjs`" % STORY_PATH)
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	order = data["order"]
	chapters = data["chapters"]
	scripture = data.get("scripture", {})
	interludes = data.get("interludes", {})

func title_of(id: String) -> String:
	return CHAPTER_TITLES.get(id, id.capitalize())

func start_chapter(id: String) -> void:
	current_chapter = id
	get_tree().change_scene_to_file("res://scenes/chapter.tscn")

func finish_chapter() -> void:
	completed[current_chapter] = true
	var i := order.find(current_chapter)
	if i >= 0 and i + 1 < order.size():
		start_chapter(order[i + 1])
	else:
		to_menu()

func to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
