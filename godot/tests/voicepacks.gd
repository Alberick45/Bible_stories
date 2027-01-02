extends SceneTree
## Checks the downloaded-voice rules of scripts/voicepacks.gd without going online.
## Run:  godot --headless --path godot -s res://tests/voicepacks.gd

var _bad := 0

func _want(what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		print("VOICEPACK FAIL: ", what, "  got ", got, "  expected ", expected)
		_bad += 1

func _initialize() -> void:
	var packs: GDScript = load("res://scripts/voicepacks.gd")
	packs.folder = "user://voices_test"
	DirAccess.make_dir_recursive_absolute(packs.folder)
	packs.remove("fr")
	var sample := ""          # any recording the game ships with, used as a stand-in
	for f in DirAccess.get_files_at("res://assets/voice"):
		if f.ends_with(".ogg"):
			sample = f
			break
	var part := "user://voices_test/fr.zip.part"
	var zip := ZIPPacker.new()
	zip.open(part)
	zip.start_file("line.ogg")
	zip.write_file(FileAccess.get_file_as_bytes("res://assets/voice/" + sample))
	zip.close_file()
	zip.close()
	var sum := FileAccess.get_sha256(part)
	_want("a wrong file is refused", packs.accept("fr", part, "0".repeat(64)), false)
	_want("and thrown away", FileAccess.file_exists(part), false)
	_want("nothing installed", packs.installed("fr"), false)
	zip.open(part)
	zip.start_file("line.ogg")
	zip.write_file(FileAccess.get_file_as_bytes("res://assets/voice/" + sample))
	zip.close_file()
	zip.close()
	sum = FileAccess.get_sha256(part)
	_want("the right file is kept", packs.accept("fr", part, sum), true)
	_want("installed", packs.installed("fr"), true)
	var line: AudioStream = packs.stream("fr", "line.ogg")
	_want("a line plays", line != null and line.get_length() > 0.0, true)
	_want("a missing line is silent", packs.stream("fr", "nothing.ogg"), null)
	_want("a language without a pack is silent", packs.stream("es", "line.ogg"), null)
	packs.remove("fr")
	_want("removed", packs.installed("fr"), false)
	print("voicepacks: ", _bad, " problems")
	quit(1 if _bad > 0 else 0)
