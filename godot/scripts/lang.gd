extends RefCounted
## The language the family reads in. Scripture comes from published Bibles (tools/build_languages.py); the menu wording is
## ours (data/lang/ui.json). Both are handed to Godot's TranslationServer, so `tr()` and plain buttons pick them up, and
## anything without a translation stays in English.

const Scores := preload("res://scripts/scores.gd")
const CODES: Array[String] = ["en", "fr", "es", "pt", "tw"]
const NAMES: Array[String] = ["English", "Français", "Español", "Português", "Twi (Asante)"]

static var _loaded: Dictionary = {}

static func current() -> String:
	return CODES[clampi(Scores.setting("language", 0), 0, CODES.size() - 1)]

static func english() -> bool:
	return TranslationServer.get_locale().begins_with("en")

static func label() -> String:
	return String(TranslationServer.translate("LANGUAGE:  %s")) % NAMES[CODES.find(current())]

## Whether anyone has picked a language on this computer yet.
static func asked() -> bool:
	return Scores.setting("language", -1) >= 0

static func choose(index: int) -> void:
	Scores.set_setting("language", index)
	apply()

static func apply() -> void:
	var code := current()
	if code != "en" and not _loaded.has(code):
		var words := Translation.new()
		words.locale = code
		var ui: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lang/ui.json"))
		if ui is Dictionary:
			var table: Dictionary = ui
			var column := ["fr", "es", "pt"].find(code)
			if column >= 0:
				for key: String in table:
					words.add_message(key, String((table[key] as Array)[column]))
		var verses: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lang/%s.json" % code))
		if verses is Dictionary:
			var said: Dictionary = verses
			for key: String in said:
				words.add_message(key, String(said[key]))
		var heads: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lang/titles.json"))
		if heads is Dictionary:          # chapter headings, references and book names
			var listed: Dictionary = heads
			var at := ["fr", "es", "pt", "tw"].find(code)
			for key: String in listed:
				words.add_message(key, String((listed[key] as Array)[at]))
		TranslationServer.add_translation(words)
		_loaded[code] = true
	TranslationServer.set_locale(code)
