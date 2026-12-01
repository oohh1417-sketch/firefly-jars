extends Node
## Stress test for the chapters 7 to 10 worlds: plays every level from FROM to TO for real
## (taps, pours, lids, wins), crosses each chapter boundary, opens the map and menu, mends a
## cracked jar in every world and checks the board stays consistent.
## Run: xvfb-run godot --path game res://tests/run_worlds.tscn   (FROM / TO / SPEED env, defaults 58 / 104 / 4)
var issues: Array = []

func _env_i(k: String, d: int) -> int:
	var v := OS.get_environment(k)
	return int(v) if v != "" else d

func _check(main, tag: String) -> void:
	for i in main.state.jars.size():
		if main.board.flies[i].size() != main.state.jars[i].size():
			issues.append("%s jar %d flies %d vs %d" % [tag, i, main.board.flies[i].size(), main.state.jars[i].size()])
	for i in main.board.corks.keys():
		if not Puzzle.is_jar_done(main.state.jars[i]):
			issues.append("%s lid on unfinished jar %d" % [tag, i])

func _ready():
	var S = get_tree().root.get_node("Save")
	var from := _env_i("FROM", 58)
	var to := _env_i("TO", 104)
	Engine.time_scale = float(_env_i("SPEED", 4))
	S.level = from
	S.map_ch = Art.chapter_of(from).num
	S.lives = 5
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	var worlds_seen := {}
	while S.level <= to:
		var lv: int = S.level
		var ch := Art.chapter_of(lv)
		var want: String = Art.THEMES[ch.theme].name
		S.lives = 5
		main.menu_layer.hide()
		main._show_map("menu")
		await get_tree().create_timer(2.5).timeout
		main.map_layer.hide()
		main._start_level()
		await get_tree().create_timer(1.6).timeout
		if Regions.cur().name != want:
			issues.append("L%d drawing %s, want %s" % [lv, Regions.cur().name, want])
		if not worlds_seen.has(want):
			worlds_seen[want] = true
			main._start_repair()   # the world's helpers mend the cracked jar
			await get_tree().create_timer(3.5).timeout
		main.board.selected = -1
		main.board.hint_move = []
		main.moves_max = 0
		# some random taps and undos first
		for k in 12:
			main._on_jar_tapped(randi() % main.state.jars.size())
			await get_tree().create_timer(0.15).timeout
			if randf() < 0.3:
				main._undo()
		await get_tree().create_timer(1.0).timeout
		_check(main, "L%d after random" % lv)
		main.board.selected = -1
		main.moves_max = 0
		var path = Puzzle.solve(main.state)
		if path == null:
			main._restart()
			await get_tree().create_timer(1.5).timeout
			main.moves_max = 0
			path = Puzzle.solve(main.state)
		if path == null:
			issues.append("L%d no solution" % lv)
			S.level += 1
			continue
		for m in path:
			while main.board.is_busy():   # a tap during a pour is ignored by the game, so wait (slow test machines)
				await get_tree().process_frame
			main._on_jar_tapped(m[0])
			main._on_jar_tapped(m[1])
			await get_tree().create_timer(0.7).timeout
		_check(main, "L%d solved" % lv)
		await get_tree().create_timer(4.0).timeout
		if S.level != lv + 1:
			issues.append("L%d did not advance (now %d, win card %s, solved %s)" % [lv, S.level, main.win_layer.visible, Puzzle.is_solved(main.state)])
			S.level = lv + 1
		main.win_layer.hide()
		print("level %d ok (%s, %s)" % [lv, ch.name, want])
	main._show_menu()
	await get_tree().create_timer(3.0).timeout
	print("WORLDS seen: ", worlds_seen.keys())
	print("WORLDS issues: ", issues)
	get_tree().quit()
