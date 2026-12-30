extends RefCounted
## The age bands. The story is the same for everyone; a band decides which mini-games appear, how often, and how hard.
## See docs/AGES.md for the reasons. The chosen band stays on this computer (scores.gd) and is never sent anywhere.
##
## every:  a game break after this many narrated lines (0 = only at the end of a chapter)
## breaks: the games taken in turn at a break      finale: the games played at the end of a chapter
## quiz:   offer the scored trivia quiz at the end     online: may use the worldwide leaderboard (13 and over only)

const Scores := preload("res://scripts/scores.gd")

const ORDER: Array[String] = ["lambs", "sprouts", "explorers", "adventurers", "teens"]
const BANDS := {
	"lambs": {"name": "Little Lambs", "ages": "0–3", "about": "Spot the animal, together with a grown-up.",
		"every": 4, "breaks": ["spot"], "finale": ["spot"], "rounds": 2, "choices": 2, "quiz": false, "online": false, "speak": true},
	"sprouts": {"name": "Sprouts", "ages": "4–5", "about": "Spot, count and match.",
		"every": 5, "breaks": ["spot", "count"], "finale": ["match"], "rounds": 3, "choices": 3, "quiz": false, "online": false, "speak": true},
	"explorers": {"name": "Explorers", "ages": "6–8", "about": "Spelling, missing words and easy questions.",
		"every": 7, "breaks": ["spell", "missing", "match"], "finale": ["trivia"], "rounds": 3, "choices": 3, "quiz": false, "online": false, "speak": true},
	"adventurers": {"name": "Adventurers", "ages": "9–12", "about": "Who said it, story order and trivia.",
		"every": 9, "breaks": ["who", "order", "spell", "missing"], "finale": [], "rounds": 3, "choices": 4, "quiz": true, "online": false, "speak": false},
	"teens": {"name": "Teens and grown-ups", "ages": "13+", "about": "Harder verses, which book, trivia and the leaderboard.",
		"every": 12, "breaks": ["who", "book", "missing", "order"], "finale": [], "rounds": 4, "choices": 4, "quiz": true, "online": true, "speak": false},
}

## The chosen band, or "" when nobody has chosen (the game then behaves as it did before there were bands).
static func current() -> String:
	var id := Scores.age()
	return id if BANDS.has(id) else ""

static func info(id: String = current()) -> Dictionary:
	return BANDS.get(id, {})

static func every() -> int:
	return int(info().get("every", 0))

static func quiz_wanted() -> bool:
	return bool(info().get("quiz", true))

static func online_allowed() -> bool:
	return bool(info().get("online", true))

static func label(id: String = current()) -> String:
	var b := info(id)
	return "Choose an age" if b.is_empty() else "%s (%s)" % [b["name"], b["ages"]]
