extends Node
## 1.1.0 ends at level 100: nothing past it can be seen or played. Stars (1.1.0): 3 = won with no hint or undo, 2 = used 1 or 2, 1 = more. The best try per level is kept,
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
	S.level = 100; S.best_level = 100; S.map_ch = 10; S.coins = 500; S.hints = 9; S.lives = 5; S.ads_removed = true
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	S.save_game()
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	if main.map_view.geom().n != 10: bad.append("map has %d chapters" % main.map_view.geom().n)
	# win the last level: progress moves to 101 but the card says more is coming, and Next goes back to the menu
	main._start_level()
	if main.play_lv != 100: bad.append("start -> %d" % main.play_lv)
	await _play(0, 0)
	if S.level != 101: bad.append("level after 100: %d" % S.level)
	if not "More levels coming soon" in main.win_label.text: bad.append("win text %s" % main.win_label.text)
	main.next_btn.pressed.emit()
	await get_tree().create_timer(1.5).timeout
	if main.map_layer.visible and main.map_view._banner.size() > 0: bad.append("chapter 11 celebrated")
	if not main.menu_layer.visible or main.board.visible and main.menu_layer.visible == false: bad.append("not back on the menu")
	if main.play_lv > 100: bad.append("level %d played" % main.play_lv)
	if main.play_sub.text != "More levels coming soon": bad.append("menu sub %s" % main.play_sub.text)
	if Art.region != Art.chapter_of(100).theme: bad.append("menu world %s" % Art.region)
	await _shot("cap_menu")
	# the Play button and the map's Play: no level 101, just the news
	main._start_level()
	await get_tree().create_timer(0.5).timeout
	if main.play_lv > 100 or not main.menu_layer.visible: bad.append("Play started %d" % main.play_lv)
	main._show_map("menu")
	await get_tree().create_timer(0.5).timeout
	main._map_play()
	await get_tree().create_timer(0.5).timeout
	if main.play_lv > 100 or main.mode == "level" and not main.menu_layer.visible: bad.append("map Play started %d" % main.play_lv)
	# the map ends at chapter 10 with a coming-soon line; stones past 100 don't exist; 100 still replays
	main._show_map("menu")
	await get_tree().create_timer(0.4).timeout
	var mv = main.map_view
	mv._anim = {}
	mv.scroll = mv._clamp(mv.geom(), -9999.0)
	await get_tree().create_timer(0.5).timeout
	await _shot("cap_map_top")
	await _tap_stone(101)
	if not main.map_layer.visible: bad.append("stone 101 started")
	await _tap_stone(100)
	if main.play_lv != 100 or not main._replay(): bad.append("replay 100 -> %d" % main.play_lv)
	await _play(0, 0)
	main.next_btn.pressed.emit()
	await get_tree().create_timer(1.5).timeout
	if main.play_lv > 100: bad.append("next after replay 100 -> %d" % main.play_lv)
	print("CAP bad=", bad)
	get_tree().quit()
