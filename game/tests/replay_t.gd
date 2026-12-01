extends Node
## Replaying finished levels from the map: any older stone can be tapped, the replay is free
## (no hearts needed or lost), gives no prizes, and never moves the player's progress.
var S
var main
var bad := []

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/claude-0/work/%s.png" % name)

func _tap_stone(lv: int) -> void:
	main._show_map("menu")
	await get_tree().create_timer(0.3).timeout
	var mv = main.map_view
	mv._anim = {}
	var G: Dictionary = mv.geom()
	mv.scroll = mv._centre(G, lv)
	var p: Vector2 = mv.stop_pos(G, lv) - Vector2(0, mv.scroll)
	var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true; ev.position = p
	mv._gui_input(ev)
	ev = ev.duplicate(); ev.pressed = false
	mv._gui_input(ev)
	await get_tree().create_timer(0.6).timeout
	if main.tip_layer.visible: main._show_next_tip()

func _ready_board() -> void:
	for k in 60:
		if main.tip_layer.visible: main._show_next_tip()
		if not main.board.is_busy() and not main.tip_layer.visible: return
		await get_tree().create_timer(0.1).timeout

func _solve() -> void:
	await _ready_board()
	var path = Puzzle.shortest_path(main.state)
	if path == null: path = Puzzle.solve(main.state)
	for m in path:
		await _ready_board()
		main._on_jar_tapped(m[0]); main._on_jar_tapped(m[1])
	await get_tree().create_timer(5.0).timeout
	if not Puzzle.is_solved(main.state): bad.append("solve failed lv %d moves %d busy %s" % [main.play_lv, main.moves, main.board.is_busy()])

func _snap() -> Dictionary:
	return {"level": S.level, "coins": S.coins, "hints": S.hints, "skill": S.skill, "lives": S.lives_now(), "best": S.best_level}

func _same(a: Dictionary, why: String) -> void:
	var b := _snap()
	if a != b: bad.append("%s: %s -> %s" % [why, a, b])

func _ready():
	S = get_tree().root.get_node("Save")
	S.level = 45; S.best_level = 45; S.map_ch = 5; S.coins = 300; S.hints = 3; S.skill = 4; S.lives = 0; S.lives_at = Time.get_unix_time_from_system(); S.ads_removed = true
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	var s0 := _snap()
	# 1. one stone in every chapter, including Hard (x5) and Extreme (x0) ones, with no hearts left
	for lv in [1, 3, 12, 15, 20, 27, 30, 35, 40, 44]:
		await _tap_stone(lv)
		if main.map_layer.visible or main.menu_layer.visible or main.mode != "level" or main.play_lv != lv:
			bad.append("tap %d did not start it (play_lv=%d)" % [lv, main.play_lv])
		if main.nolives_layer and main.nolives_layer.visible:
			bad.append("replay %d asked for a heart" % lv); main.nolives_layer.hide()
		if main.level_label.text != "Level %d" % lv: bad.append("label %d: %s" % [lv, main.level_label.text])
		if lv == 15: await _shot("gdreplay_hard")
		await _solve()
		if not main.win_layer.visible: bad.append("replay %d not won" % lv)
		if main.win_coins_row.visible: bad.append("replay %d shows coins" % lv)
		if lv == 40: await _shot("gdreplay_win")
		_same(s0, "after replay %d" % lv)
		main._show_menu()
		if main.play_sub.text != "Level 45 · Hard": bad.append("menu sub %s" % main.play_sub.text)
	# 2. Hard replay: leaving and running out of moves cost no heart
	S.lives = 2; S.lives_at = Time.get_unix_time_from_system()
	s0 = _snap()
	await _tap_stone(25)
	main.moves = 3
	if main._leaving_costs_life(): bad.append("leaving a replay costs a heart")
	if main._stuck_costs_life(): bad.append("stuck on a replay costs a heart")
	main._restart()
	if main.leave_layer and main.leave_layer.visible: bad.append("restart card on replay")
	main.moves_max = 1; main.moves = 1
	main._show_out_of_moves()
	if main._out_retry.text != "Try again": bad.append("retry text %s" % main._out_retry.text)
	await _shot("gdreplay_out")
	main._out_retry.pressed.emit()
	await get_tree().create_timer(0.3).timeout
	_same(s0, "hard replay leave/retry")
	# 3. Next level after a replay plays the one after it; after the newest-but-one it's the real level
	await _tap_stone(43)
	await _solve()
	main.next_btn.pressed.emit()
	await get_tree().create_timer(0.8).timeout
	if main.play_lv != 44 or main.menu_layer.visible: bad.append("next after 43 -> %d" % main.play_lv)
	await _solve()
	main.next_btn.pressed.emit()
	await get_tree().create_timer(0.8).timeout
	if main.play_lv != 45: bad.append("next after 44 -> %d" % main.play_lv)
	if main._replay(): bad.append("45 counted as replay")
	_same(s0, "next chain")
	# 4. the real level still pays and moves on (Hard 45, a heart is there)
	main.moves = 3
	if not main._leaving_costs_life(): bad.append("real hard level leave is free")
	main._load_state(Puzzle.copy(main.start_state), true)
	await get_tree().create_timer(0.6).timeout
	await _solve()
	if S.level != 46: bad.append("real win level %d" % S.level)
	if S.coins <= s0.coins: bad.append("real win no coins")
	# 5. locked stones do nothing, and the map Play button plays the newest level
	main._show_menu()
	await _tap_stone(48)
	if not main.map_layer.visible: bad.append("locked stone 48 started a level")
	main._map_play()
	await get_tree().create_timer(0.6).timeout
	if main.play_lv != 46: bad.append("map play -> %d" % main.play_lv)
	print("REPLAY bad=", bad)
	get_tree().quit()
