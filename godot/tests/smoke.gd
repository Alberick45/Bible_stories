extends SceneTree
## Plays every chapter headlessly from the first beat to the ending, completing each goal. Takes a few minutes.
## Run:  godot --headless --path godot -s res://tests/smoke.gd      (exit code 1 = a chapter could not be finished)
## Also grep its output for "SCRIPT ERROR" / "Parse Error": the engine prints those without failing the run.

func _initialize() -> void:
	await process_frame
	var gs: Node = root.get_node("GameState")
	gs._ready()
	var failed: Array = []
	# Play one quiz through, choosing the right answer each time, with a throwaway score file.
	var Scores: GDScript = load("res://scripts/scores.gd")
	var Quiz: GDScript = load("res://scripts/quiz.gd")
	Scores.path = "user://trivia_test.cfg"
	load("res://scripts/online.gd").url = ""          # tests never touch the real leaderboard
	DirAccess.remove_absolute(Scores.path)
	var quiz: CanvasLayer = Quiz.open(root, "creation", true)
	quiz._show_question()
	while quiz.index < quiz.questions.size():
		quiz._answer(quiz._right)
		quiz._advance()
	var total: int = quiz.questions.size()
	quiz._name_edit.text = "Tester [x]"
	quiz.close()
	if Scores.best("creation") != total or Scores.table().size() != 1 or Scores.player_name() != "Tester x":
		failed.append("trivia quiz (score not saved)")
	DirAccess.remove_absolute(Scores.path)
	var only: Array = Array(OS.get_cmdline_user_args())      # optional: chapter ids after `--` to test just those
	for id in gs.order:
		if only.size() > 0 and not only.has(id):
			continue
		gs.current_chapter = id
		var ch: Node = (load("res://scenes/chapter.tscn") as PackedScene).instantiate()
		root.add_child(ch)
		await create_timer(1.6).timeout
		ch.hud.card_finished.emit()
		var waited := 0.0
		while ch.beat_index < 0 and waited < 8.0:
			await process_frame
			waited += 0.016
		var steps := 0
		while ch.beat_index < ch.beats.size() and steps < 400 and not ch._ending:
			var b: Variant = ch.beats[ch.beat_index] if ch.beat_index >= 0 else null
			if b != null and b["type"] == "interactive":
				if ch.ask_names and not ch.quest_animals.is_empty():   # type one name through the box, as a player would
					var first: Node3D = ch._naming if ch._naming != null else ch.quest_animals[0]   # one may already have wandered up
					if ch._naming == null:
						ch._meet(first)
					ch.hud._name_edit.text = "  Testbeast "
					ch.hud._submit_name()
					if first.display_name != "Testbeast":
						failed.append(id + " (typed name not used)")
				for a in ch.quest_animals.duplicate():
					ch._discover(a)
				for m in ch.goal_markers.duplicate():
					ch._on_marker_entered(ch.player, m)
				await create_timer(2.4).timeout
			else:
				ch.hud.advance_requested.emit()
				await process_frame
			steps += 1
		print(id, ": beats ", ch.beat_index, "/", ch.beats.size(), " ending=", ch._ending, " steps=", steps)
		if not ch._ending:
			failed.append(id)
		ch.queue_free()
		await process_frame
	if failed.size() > 0:
		print("SMOKE FAIL: ", failed)
	quit(1 if failed.size() > 0 else 0)
