extends SceneTree
## Every age band must get games in every chapter, every round must be solvable, and a chapter must still reach its ending
## with the breaks switched on.   Run:  godot --headless --path godot -s res://tests/games.gd      (exit code 1 = broken)

func _initialize() -> void:
	await process_frame
	var gs: Node = root.get_node("GameState")
	gs._ready()
	var Scores: GDScript = load("res://scripts/scores.gd")
	var Ages: GDScript = load("res://scripts/ages.gd")
	var Games: GDScript = load("res://scripts/minigames.gd")
	Scores.path = "user://games_test.cfg"
	load("res://scripts/online.gd").url = ""
	DirAccess.remove_absolute(Scores.path)
	var failed: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for band: String in Ages.ORDER:
		for id: String in gs.order:
			for finale: bool in [false, true]:
				if finale and (Ages.BANDS[band]["finale"] as Array).is_empty():
					continue
				var rounds: Array = Games.plan(id, band, finale, rng.randi_range(0, 9), rng)
				if rounds.is_empty():
					failed.append("%s %s: no games (finale=%s)" % [band, id, finale])
				for r: Dictionary in rounds:
					if r["type"] == "choice" and (not (r["options"] as Array).has(r["answer"]) or (r["options"] as Array).size() < 2):
						failed.append("%s %s: bad choices for %s" % [band, id, r["prompt"]])
		print(band, ": rounds made for ", gs.order.size(), " chapters")
	# Put every kind of game on screen once and solve it.
	for kind: String in ["spot", "count", "match", "spell", "missing", "who", "order", "book", "trivia"]:
		var rounds: Array = Games.make(kind, "daniel1" if kind != "who" else "lions", "teens", rng)
		if rounds.is_empty():
			failed.append("no rounds for " + kind)
			continue
		var game: CanvasLayer = (Games as GDScript).new()
		game.rounds = rounds
		game.pause = 0.0
		root.add_child(game)
		var over: Array = [false]
		game.closed.connect(func() -> void: over[0] = true)
		game.call("_show")
		for i in 40:
			if over[0]:
				break
			await process_frame
			game.solve()
		if not over[0]:
			failed.append("could not solve " + kind)
		print(kind, ": solved=", over[0])
	# A family's profiles: names or "Unknown N", each with its own age and scores.
	var first: int = Scores.add_profile("", "lambs")
	var ama: int = Scores.add_profile("Ama [1]", "teens")
	var third: int = Scores.add_profile("  ", "explorers")
	var names: Array = Scores.profiles().map(func(p: Dictionary) -> String: return p["name"])
	Scores.set_active(ama)
	Scores.record("lions", 3)
	Scores.set_player_name("Lion Fan")
	var ok: bool = names == ["Unknown 1", "Ama 1", "Unknown 2"] and Scores.age() == "teens" and Scores.best("lions") == 3 and Scores.player_name() == "Lion Fan"
	Scores.set_active(first)
	ok = ok and Scores.age() == "lambs" and Scores.best("lions") == -1 and Scores.player_name() == "" and third != ama
	if not ok:
		failed.append("profiles: %s" % [names])
	print("profiles: ", names, " ok=", ok)
	Scores.set_active(ama)
	Scores.mark_completed("lions")
	Scores.rename_profile(ama, "Ama B")
	Scores.set_avatar(ama, "dove")
	ok = Scores.completed().has("lions") and Scores.profile(ama)["name"] == "Ama B" and Scores.profile(ama)["avatar"] == "dove"
	Scores.set_active(first)
	ok = ok and Scores.completed().is_empty()
	Scores.remove_profile(ama)
	ok = ok and Scores.profile(ama).is_empty() and Scores.profiles().size() == 2 and Scores.table().is_empty()
	Scores.set_active(ama)
	ok = ok and Scores.completed().is_empty()
	if not ok:
		failed.append("profiles: rename, progress or delete")
	print("profile rename, progress, delete ok=", ok)
	# The screens themselves: list, add, edit, delete.
	var screen: CanvasLayer = load("res://scripts/profiles.gd").open(root)
	for step: Array in [["_show_new_age"], ["_show_new_name", "sprouts"], ["_show_edit", first], ["_show_age", first], ["_show_delete", first], ["_show_list"]]:
		screen.callv(step[0], step.slice(1))
		await process_frame
	screen.queue_free()
	DirAccess.remove_absolute(Scores.path)
	# One chapter per band, start to finish, with the breaks on.
	for band: String in Ages.ORDER:
		Scores.set_age(band)
		gs.current_chapter = "lions"
		var ch: Node = (load("res://scenes/chapter.tscn") as PackedScene).instantiate()
		root.add_child(ch)
		await create_timer(1.6).timeout
		ch.hud.card_finished.emit()
		var waited := 0.0
		while ch.beat_index < 0 and waited < 8.0:
			await process_frame
			waited += 0.016
		var steps := 0
		var breaks := 0
		while ch.beat_index < ch.beats.size() and steps < 600 and not ch._ending:
			if ch.game != null:
				breaks += 1
				while ch.game != null:
					ch.game.solve()
					await process_frame
			elif ch.beat_index >= 0 and ch.beats[ch.beat_index]["type"] == "interactive":
				for m in ch.goal_markers.duplicate():
					ch._on_marker_entered(ch.player, m)
				await create_timer(2.4).timeout
			else:
				ch.hud.advance_requested.emit()
				await process_frame
			steps += 1
		print(band, ": chapter ending=", ch._ending, " breaks=", breaks)
		if not ch._ending or breaks == 0:
			failed.append(band + ": chapter run")
		ch.queue_free()
		await process_frame
	DirAccess.remove_absolute(Scores.path)
	if failed.size() > 0:
		print("GAMES FAIL: ", failed.slice(0, 40))
	quit(1 if failed.size() > 0 else 0)
