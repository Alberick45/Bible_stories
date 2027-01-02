extends Node
## Healthy play: a daily limit and play sessions by age, with real-world missions in the breaks. See docs/SCREEN_TIME.md.
## It counts only while the game is in front. Running out of time pauses the game where it is; nothing is lost.
## Everything is kept on this computer (scores.gd) and is never sent anywhere.

const Scores := preload("res://scripts/scores.gd")
const Ages := preload("res://scripts/ages.gd")
const Screen := preload("res://scripts/playtime_screen.gd")

const WARN_SECONDS := 120
## Minutes: a day's play, one sitting, and the rest between sittings.
const DEFAULTS := {
	"lambs": {"day": 15, "session": 5, "break": 15},
	"sprouts": {"day": 30, "session": 10, "break": 10},
	"explorers": {"day": 45, "session": 15, "break": 10},
	"adventurers": {"day": 60, "session": 20, "break": 10},
	"teens": {"day": 120, "session": 30, "break": 5},
}

var _away := false          # the window is hidden or another app is in front
var _carry := 0.0
var _screen: CanvasLayer = null

## The limits for the player in use: the age's own unless a grown-up changed them. 0 means "no limit".
static func limits(key: int, band: String) -> Dictionary:
	var base: Dictionary = DEFAULTS.get(band, {"day": 0, "session": 0, "break": 10})
	var own := Scores.time_data("limits:#%d" % key)
	return {"day": int(own.get("day", base["day"])), "session": int(own.get("session", base["session"])),
		"break": int(own.get("break", base["break"])), "bedtime": int(own.get("bedtime", 0))}

## Today's clock for a player: {date, day (seconds), session (seconds), seen, rest_until, extra (seconds), warned, stars}.
static func clock(key: int, today: String, now: int) -> Dictionary:
	var c := Scores.time_data("time:#%d" % key)
	if String(c.get("date", "")) != today:
		c = {"date": today, "day": 0, "session": 0, "seen": now, "rest_until": 0, "extra": 0, "stars": int(c.get("stars", 0))}
	var rest := int(limits(key, Ages.current()).get("break", 10)) * 60
	if now - int(c.get("seen", now)) >= rest:          # a long enough time away is a break already taken
		c["session"] = 0
		c["rest_until"] = 0
	return c

## What should happen now: "" (play on), "warn", "break", "day" or "bed".
static func verdict(c: Dictionary, lim: Dictionary, now: int, hour: int) -> String:
	var bed := int(lim.get("bedtime", 0))
	if bed > 0 and (hour >= bed or hour < 5) and int(c.get("extra", 0)) <= 0:
		return "bed"
	var day := int(lim.get("day", 0)) * 60
	if day > 0 and int(c["day"]) >= day + int(c.get("extra", 0)):
		return "day"
	if now < int(c.get("rest_until", 0)):
		return "break"
	var sit := int(lim.get("session", 0)) * 60
	if sit > 0 and int(c["session"]) >= sit:
		return "break"
	if (sit > 0 and sit - int(c["session"]) == WARN_SECONDS) or (day > 0 and day + int(c.get("extra", 0)) - int(c["day"]) == WARN_SECONDS):
		return "warn"
	return ""

static func today() -> String:
	return Time.get_date_string_from_system()

static func now() -> int:
	return int(Time.get_unix_time_from_system())

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(DisplayServer.get_name() != "headless")          # the automatic tests play for a long time

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_away = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		_away = false

func _process(delta: float) -> void:
	_carry += delta
	if _carry < 1.0:
		return
	_carry = fmod(_carry, 1.0)
	if _screen != null or _away:
		return
	var band := Ages.current()
	if band == "":          # nobody has chosen an age yet
		return
	var key := Scores.active()
	var t := now()
	var c := clock(key, today(), t)
	var lim := limits(key, band)
	if t >= int(c.get("rest_until", 0)):
		c["day"] = int(c["day"]) + 1
		c["session"] = int(c["session"]) + 1
	c["seen"] = t
	var what := verdict(c, lim, t, int(Time.get_time_dict_from_system()["hour"]))
	if what == "break" and t >= int(c.get("rest_until", 0)):
		c["rest_until"] = t + int(lim["break"]) * 60
	Scores.save_time("time:#%d" % key, c)
	if what == "warn":
		_toast("Two more minutes, then it is time for a rest.")
	elif what != "":
		_stop(what)

func _stop(what: String) -> void:
	_screen = Screen.new()
	add_child(_screen)
	_screen.connect("closed", func() -> void: _screen = null)
	_screen.call("show_stop", what)

func _toast(words: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	var l := Label.new()
	l.text = tr(words)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.16))
	l.add_theme_constant_override("outline_size", 10)
	layer.add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 110.0
	var tw := layer.create_tween()
	tw.tween_interval(7.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(layer.queue_free)
