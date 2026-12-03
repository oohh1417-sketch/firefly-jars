extends Node
## TestFlight-only unlock (remove with Save.TEST_ALL_LEVELS). Stars (1.1.0): 3 = won with no hint or undo, 2 = used 1 or 2, 1 = more. The best try per level is kept,
## shown on the win card and under each finished stone on the map. Replays can raise stars, never lower them.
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
	for k in 80:
		if main.tip_layer.visible: main._show_next_tip()
		if main.out_layer and main.out_layer.visible: return
		if not main.board.is_busy() and not main.tip_layer.visible: return
		await get_tree().create_timer(0.1).timeout

## Solve the level on the board after `undos` undo(s) and `hints` hint(s). Returns the stars shown.
func _play(undos: int, hints: int) -> int:
	await _ready_board()
	for u in undos:
		var path = Puzzle.shortest_path(main.state)
		if path == null: path = Puzzle.solve(main.state)
		main._on_jar_tapped(path[0][0]); main._on_jar_tapped(path[0][1])
		await _ready_board()
		main._undo()
		await _ready_board()
	for h in hints:
		S.hints = maxi(S.hints, 1)
		main._use_hint()
		await _ready_board()
	await _ready_board()
	var path = Puzzle.shortest_path(main.state)
	if path == null: path = Puzzle.solve(main.state)
	for m in path:
		await _ready_board()
		main._on_jar_tapped(m[0]); main._on_jar_tapped(m[1])
	for k in 80:
		if main.win_layer.visible: break
		await get_tree().create_timer(0.1).timeout
	if not main.win_layer.visible:
		bad.append("lv %d not won (undos %d hints %d)" % [main.play_lv, undos, hints])
		return -1
	await get_tree().create_timer(1.4).timeout
	return main.win_stars.count if main.win_stars.visible else 0

func _ready():
	S = get_tree().root.get_node("Save")
	S.level = 26; S.best_level = 26; S.map_ch = 3; S.coins = 500; S.hints = 9; S.lives = 0; S.lives_at = Time.get_unix_time_from_system(); S.ads_removed = true
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	S.stars = {}
	S.save_game()
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	var snap := {"level": S.level, "best": S.best_level, "coins": S.coins, "map_ch": S.map_ch}
	# TestFlight unlock: one level from every chapter 1-10 (incl. Hard and Extreme) plays as a free replay
	for lv in [5, 17, 30, 34, 48, 55, 63, 72, 89, 100]:
		await _tap_stone(lv)
		if main.play_lv != lv or main.map_layer.visible: bad.append("stone %d did not start (play_lv %d)" % [lv, main.play_lv]); continue
		if not main._replay(): bad.append("%d not a free replay" % lv)
		if main.nolives_layer and main.nolives_layer.visible: bad.append("%d asked for a heart" % lv)
		var n := await _play(0, 0)
		if n != 3 or S.stars_of(lv) != 3: bad.append("lv %d stars %d" % [lv, n])
		if lv == 63: await _shot("unlock_63")
	var now := {"level": S.level, "best": S.best_level, "coins": S.coins, "map_ch": S.map_ch}
	if now != snap: bad.append("progress changed %s -> %s" % [snap, now])
	await _tap_stone(101)
	if not main.map_layer.visible: bad.append("level 101 started")
	main._map_play()
	await get_tree().create_timer(0.6).timeout
	if main.play_lv != 26 or main._replay(): bad.append("Play button -> %d" % main.play_lv)
	print("UNLOCK bad=", bad)
	get_tree().quit()
