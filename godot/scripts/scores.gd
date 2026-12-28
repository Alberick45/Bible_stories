extends RefCounted
## Trivia scores kept on this computer: each player's best score per chapter. The only file the game writes, in its own
## user:// folder. Nothing is sent anywhere.

static var path := "user://trivia.cfg"    # the tests point this somewhere else

static func _load() -> ConfigFile:
	var c := ConfigFile.new()
	c.load(path)          # a missing file just means no scores yet
	return c

static func player_name() -> String:
	return String(_load().get_value("player", "name", ""))

## Names become config section names, so strip the characters that would break the file.
static func set_player_name(given: String) -> void:
	var c := _load()
	var clean := given.replace("[", "").replace("]", "").replace("\n", " ").strip_edges().left(16)
	# Scores earned before anyone gave a name belong to whoever gives it first.
	if clean != "" and clean != "Player" and String(c.get_value("player", "name", "")) == "" and c.has_section("score:Player"):
		for k in c.get_section_keys("score:Player"):
			c.set_value("score:" + clean, k, maxi(int(c.get_value("score:Player", k)), int(c.get_value("score:" + clean, k, 0))))
		c.erase_section("score:Player")
	c.set_value("player", "name", clean)
	c.save(path)

static func _section() -> String:
	var n := player_name()
	return "score:" + (n if n != "" else "Player")

## Remember `score` for this chapter if it beats the player's best.
static func record(chapter: String, score: int) -> void:
	var c := _load()
	var s := _section()
	if score > int(c.get_value(s, chapter, -1)):
		c.set_value(s, chapter, score)
		c.save(path)

## This player's best for a chapter, or -1 if never played.
static func best(chapter: String) -> int:
	return int(_load().get_value(_section(), chapter, -1))

## [{name, total, chapters}] with the highest total first.
static func table() -> Array:
	var c := _load()
	var out: Array = []
	for s in c.get_sections():
		if not s.begins_with("score:"):
			continue
		var total := 0
		for k in c.get_section_keys(s):
			total += int(c.get_value(s, k))
		out.append({"name": s.trim_prefix("score:"), "total": total, "chapters": c.get_section_keys(s).size()})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["total"]) > int(b["total"]))
	return out
