extends RefCounted
## Trivia scores kept on this computer: each player's best score per chapter. The only file the game writes, in its own
## user:// folder. Only online.gd sends any of it anywhere.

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
	# Letters, numbers, spaces, _ and - only (the leaderboard server accepts the same), and at least two of them.
	var clean := RegEx.create_from_string("[^\\p{L}\\p{N} _-]").sub(given, "", true).strip_edges().left(16).strip_edges()
	if clean.length() == 1:
		clean = ""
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

## A random id for the current nickname, so that two people with the same nickname stay separate online.
static func player_id() -> String:
	var c := _load()
	var id := String(c.get_value("ids", player_name(), ""))
	if id == "":
		id = Crypto.new().generate_random_bytes(16).hex_encode()
		c.set_value("ids", player_name(), id)
		c.save(path)
	return id

## This player's best scores, {chapter: score}.
static func mine() -> Dictionary:
	var c := _load()
	var out := {}
	if c.has_section(_section()):
		for k in c.get_section_keys(_section()):
			out[k] = int(c.get_value(_section(), k))
	return out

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
