extends Node
## Every level FROM..TO is won the way a careful player would (shortest solution, no random taps) and
## moves the player on to the next level. Extreme levels have a move limit, so this is the real check
## that each one can be beaten in time. Prints WINALL bad=[...] at the end.
func _ready():
	var S = get_tree().root.get_node("Save")
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	S.ads_removed = true
	var from := int(OS.get_environment("FROM")) if OS.get_environment("FROM") != "" else 101
	var to := int(OS.get_environment("TO")) if OS.get_environment("TO") != "" else 300
	var step := int(OS.get_environment("STEP")) if OS.get_environment("STEP") != "" else 1
	S.level = from; S.best_level = from
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	var bad := []
	var lv := from
	while lv <= to:
		S.level = lv; S.best_level = maxi(S.best_level, lv); S.lives = 5
		main.map_layer.hide(); main.win_layer.hide()
		main._start_level()
		await get_tree().create_timer(1.8).timeout
		for k in 40:
			if main.tip_layer.visible: main._show_next_tip()
			if not main.board.is_busy() and not main.tip_layer.visible: break
			await get_tree().create_timer(0.1).timeout
		var path = Puzzle.shortest_path(main.state)
		if path == null: path = Puzzle.solve(main.state)
		var limit: int = main.moves_max
		if path == null:
			bad.append("L%d no solution" % lv); lv += step; continue
		if limit > 0 and path.size() > limit:
			bad.append("L%d needs %d moves, limit %d" % [lv, path.size(), limit])
		for m in path:
			while main.board.is_busy(): await get_tree().process_frame
			main._on_jar_tapped(m[0]); main._on_jar_tapped(m[1])
			await get_tree().create_timer(0.05).timeout
		for k in 80:
			if S.level == lv + 1: break
			await get_tree().create_timer(0.1).timeout
		if S.level != lv + 1:
			bad.append("L%d not won (level now %d, moves %d, limit %d)" % [lv, S.level, path.size(), limit])
		print("L%d %s moves %d/%d" % [lv, "won" if S.level == lv + 1 else "FAIL", path.size(), limit])
		lv += step
	print("WINALL bad=", bad)
	get_tree().quit()
