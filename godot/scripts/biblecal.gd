extends RefCounted
## The calendar of the Bible: twelve lunar months counted from Abib (Nisan), odd months of 30 days and even months of 29 (354 days a year; in real life a leap
## month was added about every third year). Dates come from data/calendar.json. GameState keeps the current date; the sky clock advances it.

const PATH := "res://data/calendar.json"
const YEAR_DAYS := 354
const SYNODIC := 29.53

static var _data: Dictionary = {}

static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			var v: Variant = JSON.parse_string(f.get_as_text())
			if v is Dictionary:
				_data = v
	return _data

static func months() -> Array:
	return data().get("months", [])

static func month_name(m: int) -> String:
	var arr := months()
	return String(arr[(m - 1) % arr.size()]) if not arr.is_empty() else str(m)

static func month_note(m: int) -> String:
	var arr: Array = data().get("month_notes", [])
	return String(arr[(m - 1) % arr.size()]) if not arr.is_empty() else ""

static func month_len(m: int) -> int:
	return 30 if m % 2 == 1 else 29

static func to_abs(y: int, m: int, d: int) -> int:
	var days := y * YEAR_DAYS
	for i in range(1, m):
		days += month_len(i)
	return days + d

static func from_abs(a: int) -> Array:
	var y := (a - 1) / YEAR_DAYS
	var rem := a - y * YEAR_DAYS
	var m := 1
	while m < 12 and rem > month_len(m):
		rem -= month_len(m)
		m += 1
	return [y, m, rem]

static func anchor(id: String) -> Array:
	var c: Dictionary = data().get("chapters", {})
	return c.get(id, [])

static func marks(id: String) -> Array:
	var c: Dictionary = data().get("marks", {})
	return c.get(id, [])

static func rests(id: String) -> bool:
	var arr: Array = data().get("no_rest", [])
	return not arr.has(id)

## "3 Abib"; the first seven days of the world are "Day N of Creation".
static func short_date(y: int, m: int, d: int) -> String:
	if y == 1 and m == 7 and d <= 7:
		return "Day %d of Creation" % d
	return "%d %s" % [d, month_name(m)]

static func long_date(y: int, m: int, d: int) -> String:
	if y == 1 and m == 7 and d <= 7:
		return "Day %d of Creation" % d
	return "%d %s, year ~%d" % [d, month_name(m), y]

## 0 (new moon) .. 1 (full): months begin with the new moon, so the 14th/15th is full.
static func moon_light(d: int) -> float:
	return 0.5 - 0.5 * cos(TAU * float(d - 1) / SYNODIC)

static func moon_name(d: int) -> String:
	if d <= 2 or d >= 29:
		return "New moon"
	if d < 7:
		return "Waxing crescent"
	if d < 10:
		return "First quarter"
	if d < 13:
		return "Waxing gibbous"
	if d <= 16:
		return "Full moon"
	if d < 20:
		return "Waning gibbous"
	if d < 24:
		return "Last quarter"
	return "Waning crescent"

## What the sky does in each month of the land of the Bible: dry summers, early rains in Bul, cold wet winter, latter rains in Adar and Abib.
static func weather_pool(m: int) -> Array:
	match m:
		1: return ["clear", "clear", "clear", "cloudy", "mist", "rain"]
		2, 3: return ["clear", "clear", "clear", "clear", "mist"]
		4, 5: return ["clear", "clear", "clear", "clear", "clear", "mist"]
		6: return ["clear", "clear", "clear", "mist"]
		7: return ["clear", "clear", "cloudy", "mist"]
		8: return ["clear", "cloudy", "cloudy", "rain", "mist"]
		9, 10: return ["cloudy", "rain", "rain", "clear", "storm", "mist"]
		11: return ["cloudy", "rain", "clear", "mist", "storm"]
		_: return ["cloudy", "rain", "clear", "clear", "mist"]
