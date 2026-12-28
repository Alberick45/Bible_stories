extends SceneTree
## Fast guard (a few seconds): every script under res://scripts must parse and compile, and every scene must load.
## Run:  godot --headless --path godot -s res://tests/lint.gd      (exit code 1 = something is broken)

var _bad := 0

func _walk(dir: String, ext: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_walk(dir.path_join(d), ext, out)

func _initialize() -> void:
	var scripts: Array = []
	_walk("res://scripts", ".gd", scripts)
	for p in scripts:
		if p == "res://scripts/game_state.gd":     # the autoload is already live (the engine fails the run itself if it is broken)
			continue
		var s: Variant = load(p)
		if not (s is GDScript) or (s as GDScript).reload() != OK:     # reload() recompiles and reports parse/type errors
			print("LINT FAIL (script): ", p)
			_bad += 1
	# Typing rules (see CLAUDE.md): no untyped `var x = ...` / `const X = ...` (use `:=`, `: Type =` or `: Variant =`), and every func declares `->`.
	var untyped_var := RegEx.create_from_string("^\\s*(static\\s+)?(var\\s+[A-Za-z_0-9]+|const\\s+[A-Za-z_0-9]+)\\s*=[^=]")
	var no_return := RegEx.create_from_string("^\\s*(static\\s+)?func\\s+[A-Za-z_0-9]+\\(.*\\)\\s*:\\s*(#.*)?$")
	for p in scripts:
		var ln := 0
		for line in FileAccess.get_file_as_string(p).split("\n"):
			ln += 1
			if untyped_var.search(line) != null or no_return.search(line) != null:
				print("LINT FAIL (typing): %s:%d  %s" % [p, ln, line.strip_edges()])
				_bad += 1
	var scenes: Array = []
	_walk("res://scenes", ".tscn", scenes)
	for p in scenes:
		if not (load(p) is PackedScene):
			print("LINT FAIL (scene): ", p)
			_bad += 1
	var story: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	if not (story is Dictionary):
		print("LINT FAIL: data/story.json is not valid JSON")
		_bad += 1
	var idx: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/index.json"))
	if not (idx is Dictionary):
		print("LINT FAIL: assets/models/index.json is not valid JSON")
		_bad += 1
	elif idx is Dictionary:
		for k in (idx as Dictionary):
			if not FileAccess.file_exists("res://assets/models/" + str((idx as Dictionary)[k])):
				print("LINT FAIL: model index points at a missing file: ", k)
				_bad += 1
	var trivia: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/trivia.json"))
	if not (trivia is Dictionary):
		print("LINT FAIL: data/trivia.json is not valid JSON")
		_bad += 1
	elif story is Dictionary:
		for id in (story as Dictionary)["order"]:
			var qs: Variant = (trivia as Dictionary).get(id)
			if not (qs is Array) or (qs as Array).is_empty():
				print("LINT FAIL: no trivia for chapter ", id)
				_bad += 1
				continue
			for q in qs:
				var seen: Dictionary = {}
				if q is Array and (q as Array).size() == 6:
					for a in (q as Array).slice(1, 5):
						seen[a] = true
				if seen.size() != 4:
					print("LINT FAIL: trivia needs a question, four different answers and a reference: ", id, " ", q)
					_bad += 1
	print("lint: %d scripts, %d scenes, %d problems" % [scripts.size(), scenes.size(), _bad])
	quit(1 if _bad > 0 else 0)
