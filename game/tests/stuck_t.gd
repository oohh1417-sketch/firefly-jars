extends Node
## Stuck ("No moves left") card and the rescue jar the helpers carry in. Also a stress test of the
## dead-end check against the full solver on random playthroughs.
var shots := OS.get_environment("SHOTS") != ""
func _shot(name: String) -> void:
	if not shots:
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/claude-0/work/%s.png" % name)

func _stuck_state(extra_jar := false) -> Dictionary:
	var s := {"jars": [[0, 1, 0, 1], [1, 0, 1, 0], [2, 3, 2, 3], [3, 2, 3, 2]], "only": [-1, -1, -1, -1], "locks": [0, 0, 0, 0]}
	if extra_jar:
		s.jars.append([1, 0, 1, 0]); s.only.append(-1); s.locks.append(0)
	return s

func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = 7; S.coins = 0; S.hints = 3; S.lives = 5; S.ads_removed = false
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "tutorial": true, "streak": true, "lives": true}
	var bad := []
	# 1) stress: the dead-end check never says "stuck" when the full solver can still win
	var t0 := Time.get_ticks_msec()
	var checks := 0
	var stuck_n := 0
	var max_ms := 0
	for lv in range(1, 121):
		var st: Dictionary = Puzzle.generate(lv)
		if Puzzle.is_stuck(st):
			bad.append("level %d starts stuck" % lv)
		for run in 3:
			var s := Puzzle.copy(st)
			for m in 60:
				var a := Time.get_ticks_msec()
				var stuck := Puzzle.is_stuck(s)
				max_ms = maxi(max_ms, Time.get_ticks_msec() - a)
				checks += 1
				if stuck:
					stuck_n += 1
					if Puzzle.solve(s) != null:
						bad.append("false stuck at level %d" % lv)
					break
				var ms := []
				for i in s.jars.size():
					if s.jars[i].is_empty() or Puzzle.is_jar_done(s.jars[i]):
						continue
					for j in s.jars.size():
						if Puzzle.can_pour(s, i, j):
							ms.append([i, j])
				var mv = ms[randi() % ms.size()]
				Puzzle.pour(s, mv[0], mv[1])
				if Puzzle.is_solved(s):
					break
	print("STRESS checks=%d stuck=%d max_ms=%d total_ms=%d" % [checks, stuck_n, max_ms, Time.get_ticks_msec() - t0])
	if stuck_n < 50: bad.append("too few stuck positions found: %d" % stuck_n)
	# 2) the card on a normal level
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(7.0).timeout
	main._start_level()
	await get_tree().create_timer(1.5).timeout
	while main.tip_layer.visible: main._show_next_tip()
	main.board.extra_state = ""
	main.start_state = _stuck_state()
	main._load_state(Puzzle.copy(main.start_state), false)
	await get_tree().create_timer(0.3).timeout
	main._on_jar_tapped(0)
	if main.stuck_layer == null or not main.stuck_layer.visible: bad.append("no stuck card"); print("STUCK bad=", bad); get_tree().quit(); return
	if not main.stuck_ad_btn.visible: bad.append("no video button")
	if not main.stuck_coin_btn.disabled: bad.append("coin button on with 0 coins")
	if main.stuck_undo_btn.visible: bad.append("undo shown with no history")
	if main.stuck_retry_btn.text != "Restart": bad.append("retry text " + main.stuck_retry_btn.text)
	if main.stuck_title.text != "No moves left" or main.stuck_keep_btn.visible: bad.append("no-pours card should say No moves left, without Keep playing")
	await _shot("stuck_card")
	main.stuck_ad_btn.pressed.emit()   # test builds: the video "plays" at once
	if main._rescue != "carrying": bad.append("rescue not started " + main._rescue)
	if main.state.jars.size() != 5: bad.append("no jar added %d" % main.state.jars.size())
	if main.stuck_layer.visible: bad.append("card still open")
	await get_tree().create_timer(0.6).timeout
	await _shot("stuck_carry")
	if not main.board.is_busy(): bad.append("taps not blocked while carrying")
	await get_tree().create_timer(1.6).timeout
	await _shot("stuck_after")
	if main._rescue != "done": bad.append("rescue not done")
	if main._is_stuck(): bad.append("still stuck after the jar")
	# pour into the new jar; undo keeps the jar
	main._on_jar_tapped(0); main._on_jar_tapped(4)
	await get_tree().create_timer(1.0).timeout
	if main.state.jars[4].size() != 1: bad.append("pour into new jar failed %s" % str(main.state.jars[4]))
	main._undo()
	await get_tree().create_timer(0.8).timeout
	if main.state.jars.size() != 5 or not main.state.jars[4].is_empty(): bad.append("undo lost the jar")
	# stuck again: no second jar, only undo / restart
	main.state = _stuck_state(true); main.board.set_state(main.state, false); main._stuck_key = ""
	main.history.append({"snap": Puzzle.copy(main.state), "a": 0, "b": 1, "n": 1})
	main._on_jar_tapped(0)
	if not main.stuck_layer.visible: bad.append("no 2nd stuck card")
	if main.stuck_ad_btn.visible: bad.append("2nd rescue offered")
	if not main.stuck_undo_btn.visible: bad.append("no undo on 2nd card")
	await _shot("stuck_card2")
	main.history.clear()
	main.stuck_retry_btn.pressed.emit()
	await get_tree().create_timer(1.0).timeout
	if main.state.jars.size() != 5: bad.append("restart lost the rescue jar %d" % main.state.jars.size())
	if S.lives != 5: bad.append("normal restart cost a heart")
	# 3) Hard level: restart from the card costs a heart
	S.level = 15
	main._start_level()
	await get_tree().create_timer(1.5).timeout
	while main.tip_layer.visible: main._show_next_tip()
	main.board.extra_state = ""
	main._rescue = ""
	main.state = _stuck_state(); main.board.set_state(main.state, false); main._stuck_key = ""; main.moves = 3
	main._on_jar_tapped(1)
	if not main.stuck_layer.visible: bad.append("no hard stuck card")
	if main.stuck_retry_btn.text != "Try again (−1 heart)": bad.append("hard retry text " + main.stuck_retry_btn.text)
	main.stuck_retry_btn.pressed.emit()
	if S.lives != 4: bad.append("hard retry lives %d" % S.lives)
	# 4) coins path
	await get_tree().create_timer(1.0).timeout
	S.coins = 500
	main._rescue = ""
	main.state = _stuck_state(); main.board.set_state(main.state, false); main._stuck_key = ""; main.moves = 3
	main._on_jar_tapped(1)
	if main.stuck_coin_btn.disabled: bad.append("coin button off with 500")
	main.stuck_coin_btn.pressed.emit()
	if S.coins != 300 or main.state.jars.size() != 5: bad.append("coins rescue coins=%d jars=%d" % [S.coins, main.state.jars.size()])
	# 5) a dead end with pours left (they only go round in circles): found after the last pour lands
	await get_tree().create_timer(2.0).timeout
	main._rescue = "done"
	# found by a random playthrough: pouring jar 3 into the empty jar 2 leaves pours, but no way to win
	main.state = {"jars": [[2,2,5,2],[0,6,3,3],[],[4,1,5,0],[0,1,6,6],[3,0,3],[1,1],[4,4,6],[5,2,5,4]], "only": [-1,-1,-1,-1,-1,-1,-1,-1,-1], "locks": [0,0,0,0,0,0,0,0,0]}
	main.board.set_state(main.state, false); main._stuck_key = ""
	var before_dead := Puzzle.is_stuck(main.state)
	main._on_jar_tapped(3); main._on_jar_tapped(2)
	await get_tree().create_timer(2.0).timeout
	print("DEAD jars=", main.state.jars, " stuck_before=", before_dead, " any_pours=", Puzzle.any_pours(main.state), " dead=", Puzzle.dead_end(main.state))
	if Puzzle.any_pours(main.state) and Puzzle.dead_end(main.state) and not main.stuck_layer.visible: bad.append("dead end with pours left: no card")
	# with pours left the card says "Dead end" (not "No moves left") and lets the player keep pouring
	if main.stuck_title.text != "Dead end": bad.append("dead-end title " + main.stuck_title.text)
	if not main.stuck_keep_btn.visible: bad.append("no Keep playing on a dead end")
	await _shot("stuck_dead_end")
	main.stuck_keep_btn.pressed.emit()
	if main.stuck_layer.visible: bad.append("Keep playing left the card open")
	var pours_before: int = main.moves
	var mv: Array = []
	for i in main.state.jars.size():
		for j in main.state.jars.size():
			if mv.is_empty() and not Puzzle.is_jar_done(main.state.jars[i]) and Puzzle.can_pour(main.state, i, j): mv = [i, j]
	main._on_jar_tapped(mv[0]); main._on_jar_tapped(mv[1])
	await get_tree().create_timer(2.0).timeout
	if main.stuck_layer.visible: bad.append("card came back after Keep playing")
	if main.moves == pours_before: bad.append("could not pour after Keep playing")
	main.stuck_layer.hide()
	# 6) Arabic card
	await get_tree().create_timer(2.0).timeout
	I18n.apply("ar")
	main.state = _stuck_state(true); main.board.set_state(main.state, false); main._stuck_key = ""
	main._on_jar_tapped(1)
	await get_tree().create_timer(0.5).timeout
	await _shot("stuck_card_ar")
	print("STUCK bad=", bad)
	get_tree().quit()
