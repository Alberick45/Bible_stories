extends RefCounted
## Trivia scores kept on this computer: each player's best score per chapter, and the chosen age band. The only file the game writes, in its own
## user:// folder. Only online.gd sends any of it anywhere.

static var path := "user://trivia.cfg"    # the tests point this somewhere else

static func _load() -> ConfigFile:
	var c := ConfigFile.new()
	c.load(path)          # a missing file just means no scores yet
	return c

# ---- family profiles: each has a name kept on this computer, an age band, its own scores, and maybe an online nickname

## A setting of this computer (graphics level and the like), kept beside the scores.
static func setting(name: String, fallback: int) -> int:
	return int(_load().get_value("settings", name, fallback))

static func set_setting(name: String, value: int) -> void:
	var c := _load()
	c.set_value("settings", name, value)
	c.save(path)

## Play-time records and limits (playtime.gd): one small dictionary per section.
static func time_data(section: String) -> Dictionary:
	var c := _load()
	var out := {}
	if c.has_section(section):
		for k in c.get_section_keys(section):
			out[k] = c.get_value(section, k)
	return out

static func save_time(section: String, data: Dictionary) -> void:
	var c := _load()
	for k: String in data:
		c.set_value(section, k, data[k])
	c.save(path)

## The profile in use, or 0 when there are none.
static func active() -> int:
	return int(_load().get_value("player", "active", 0))

static func set_active(key: int) -> void:
	var c := _load()
	c.set_value("player", "active", key)
	c.save(path)

static func profile(key: int) -> Dictionary:
	var c := _load()
	var s := "profile:%d" % key
	if not c.has_section(s):
		return {}
	return {"key": key, "name": String(c.get_value(s, "name", "")), "age": String(c.get_value(s, "age", "")), "avatar": String(c.get_value(s, "avatar", "lion"))}

static func profiles() -> Array:
	var keys: Array = []
	for s in _load().get_sections():
		if s.begins_with("profile:"):
			keys.append(int(s.trim_prefix("profile:")))
	keys.sort()
	return keys.map(func(k: int) -> Dictionary: return profile(k))

## A name tidied for keeping; someone who gives none is "Unknown 1", "Unknown 2"... (`key` is the profile being named).
static func _profile_name(given: String, key: int) -> String:
	var clean := RegEx.create_from_string("[^\\p{L}\\p{N} _-]").sub(given, "", true).strip_edges().left(16).strip_edges()
	if clean != "":
		return clean
	var taken: Array = profiles().filter(func(p: Dictionary) -> bool: return p["key"] != key).map(func(p: Dictionary) -> String: return p["name"])
	var n := 1
	while taken.has("Unknown %d" % n):
		n += 1
	return "Unknown %d" % n

## Adds a player and makes them the one playing.
static func add_profile(given: String, band: String, avatar := "lion") -> int:
	var c := _load()
	var first := profiles().is_empty()
	var key := 1
	while c.has_section("profile:%d" % key):
		key += 1
	var s := "profile:%d" % key
	c.set_value(s, "name", _profile_name(given, key))
	c.set_value(s, "age", band)
	c.set_value(s, "avatar", avatar)
	if first:          # whatever was scored before there were profiles belongs to the first player
		var old := String(c.get_value("player", "name", ""))
		var from := "score:" + (old if old != "" else "Player")
		if c.has_section(from):
			for k in c.get_section_keys(from):
				c.set_value("score:#%d" % key, k, c.get_value(from, k))
			c.erase_section(from)
		if old != "":
			c.set_value(s, "nick", old)
	c.set_value("player", "active", key)
	c.save(path)
	return key

static func _set_in_profile(key: int, field: String, value: String) -> void:
	var c := _load()
	if c.has_section("profile:%d" % key):
		c.set_value("profile:%d" % key, field, value)
		c.save(path)

static func rename_profile(key: int, given: String) -> void:
	_set_in_profile(key, "name", _profile_name(given, key))

static func set_avatar(key: int, avatar: String) -> void:
	_set_in_profile(key, "avatar", avatar)

static func set_profile_age(key: int, band: String) -> void:
	_set_in_profile(key, "age", band)

## Forgets a player on this computer: the profile, its scores and its finished chapters.
static func remove_profile(key: int) -> void:
	var c := _load()
	for s: String in ["profile:%d" % key, "score:#%d" % key, "done:#%d" % key, "time:#%d" % key, "limits:#%d" % key]:
		if c.has_section(s):
			c.erase_section(s)
	if int(c.get_value("player", "active", 0)) == key:
		c.set_value("player", "active", 0)
	c.save(path)

## The chapters the player in use has finished, {chapter: true}.
static func completed() -> Dictionary:
	var c := _load()
	var s := "done:#%d" % int(c.get_value("player", "active", 0))
	var out := {}
	if c.has_section(s):
		for k in c.get_section_keys(s):
			out[k] = true
	return out

static func mark_completed(chapter: String) -> void:
	var c := _load()
	var key := int(c.get_value("player", "active", 0))
	if key > 0:
		c.set_value("done:#%d" % key, chapter, true)
		c.save(path)

## The age band chosen in the menu (ages.gd). It stays on this computer.
static func age() -> String:
	var c := _load()
	var key := int(c.get_value("player", "active", 0))
	if key > 0:
		return String(c.get_value("profile:%d" % key, "age", ""))
	return String(c.get_value("player", "age", ""))

static func set_age(band: String) -> void:
	var c := _load()
	var key := int(c.get_value("player", "active", 0))
	if key > 0:
		c.set_value("profile:%d" % key, "age", band)
	else:
		c.set_value("player", "age", band)
	c.save(path)

## The nickname for the worldwide board (never the profile name, which may be someone's real name).
static func player_name() -> String:
	var c := _load()
	var key := int(c.get_value("player", "active", 0))
	if key > 0:
		return String(c.get_value("profile:%d" % key, "nick", ""))
	return String(c.get_value("player", "name", ""))

## Names become config section names, so strip the characters that would break the file.
static func set_player_name(given: String) -> void:
	var c := _load()
	# Letters, numbers, spaces, _ and - only (the leaderboard server accepts the same), and at least two of them.
	var clean := RegEx.create_from_string("[^\\p{L}\\p{N} _-]").sub(given, "", true).strip_edges().left(16).strip_edges()
	if clean.length() == 1:
		clean = ""
	var key := int(c.get_value("player", "active", 0))
	if key > 0:                  # a profile keeps its scores whatever its nickname
		c.set_value("profile:%d" % key, "nick", clean)
		c.save(path)
		return
	# Scores earned before anyone gave a name belong to whoever gives it first.
	if clean != "" and clean != "Player" and String(c.get_value("player", "name", "")) == "" and c.has_section("score:Player"):
		for k in c.get_section_keys("score:Player"):
			c.set_value("score:" + clean, k, maxi(int(c.get_value("score:Player", k)), int(c.get_value("score:" + clean, k, 0))))
		c.erase_section("score:Player")
	c.set_value("player", "name", clean)
	c.save(path)

static func _section() -> String:
	var key := active()
	if key > 0:
		return "score:#%d" % key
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
		var who := s.trim_prefix("score:")
		if who.begins_with("#"):
			who = String(c.get_value("profile:" + who.trim_prefix("#"), "name", who))
		out.append({"name": who, "total": total, "chapters": c.get_section_keys(s).size()})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["total"]) > int(b["total"]))
	return out
