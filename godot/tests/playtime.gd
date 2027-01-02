extends SceneTree
## Checks the play-time rules of scripts/playtime.gd. Run:  godot --headless --path godot -s res://tests/playtime.gd

var _bad := 0

func _want(what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		print("PLAYTIME FAIL: ", what, "  got ", got, "  expected ", expected)
		_bad += 1

func _initialize() -> void:
	var scores: GDScript = load("res://scripts/scores.gd")
	scores.path = "user://playtime_test.cfg"
	DirAccess.remove_absolute("user://playtime_test.cfg")
	var pt: GDScript = load("res://scripts/playtime.gd")
	var lim := {"day": 30, "session": 10, "break": 10, "bedtime": 20}
	var c := {"day": 0, "session": 0, "rest_until": 0, "extra": 0}
	_want("fresh", pt.verdict(c, lim, 1000, 10), "")
	c["session"] = 480
	c["day"] = 480
	_want("two minutes left", pt.verdict(c, lim, 1000, 10), "warn")
	c["session"] = 600
	_want("sitting over", pt.verdict(c, lim, 1000, 10), "break")
	c["session"] = 0
	c["rest_until"] = 1300
	_want("still resting", pt.verdict(c, lim, 1000, 10), "break")
	_want("rested", pt.verdict(c, lim, 1300, 10), "")
	c["day"] = 1800
	_want("day over", pt.verdict(c, lim, 1300, 10), "day")
	c["extra"] = 900
	_want("a grown-up gave more", pt.verdict(c, lim, 1300, 10), "")
	c["extra"] = 0
	c["day"] = 0
	_want("bedtime", pt.verdict(c, lim, 1300, 20), "bed")
	_want("early morning", pt.verdict(c, lim, 1300, 2), "bed")
	_want("no limits", pt.verdict({"day": 99999, "session": 99999}, {"day": 0, "session": 0}, 0, 23), "")
	scores.save_time("time:#0", {"date": "2000-01-01", "day": 500, "session": 500, "seen": 100, "rest_until": 0, "stars": 3})
	var fresh: Dictionary = pt.clock(0, "2000-01-02", 200)
	_want("a new day starts at nothing", fresh["day"], 0)
	_want("stars are kept", fresh["stars"], 3)
	_want("time away counts as rest", pt.clock(0, "2000-01-01", 100 + 3600)["session"], 0)
	_want("a quick restart does not", pt.clock(0, "2000-01-01", 130)["session"], 500)
	var missions: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/missions.json"))
	for band: String in pt.DEFAULTS:
		_want("missions for " + band, (missions as Dictionary).has(band), true)
	print("playtime: ", _bad, " problems")
	quit(1 if _bad > 0 else 0)
