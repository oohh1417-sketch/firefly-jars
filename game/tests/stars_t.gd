extends Node
## Stars (1.1.0): 3 = won with no hint or undo, 2 = used 1 or 2, 1 = more. The best try per level is kept,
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
	# 1. the rule
	for c in [[0, 3], [1, 2], [2, 2], [3, 1], [4, 1], [12, 1]]:
		if load("res://scripts/main.gd").stars_for(c[0]) != c[1]: bad.append("stars_for %d" % c[0])
	# 2. saving: only better results count, junk is cleaned, cloud copies keep each level's best
	S.stars = {}
	if not S.set_stars(7, 2): bad.append("first stars not new")
	if S.set_stars(7, 1) or S.stars_of(7) != 2: bad.append("stars went down")
	if S.set_stars(7, 2): bad.append("same stars counted as new best")
	if not S.set_stars(7, 3) or S.stars_of(7) != 3: bad.append("stars did not go up")
	if S.set_stars(0, 3): bad.append("level 0 got stars")
	var fx: Dictionary = S._fix_stars({"3": 9, 4: 2, "x": 3, "-2": 1, "5": 0, "6": "2"})
	if fx != {"3": 3, "4": 2, "6": 2}: bad.append("fix_stars %s" % fx)
	S.stars = {"1": 1, "2": 3}
	var d: Dictionary = S.to_dict()
	d.stars = {"1": 3, "2": 1, "9": 2}
	S.merge_cloud(d)
	if S.stars != {"1": 3, "2": 3, "9": 2}: bad.append("merge %s" % S.stars)
	S.load_game()
	if S.stars != {"1": 3, "2": 3, "9": 2}: bad.append("save/load %s" % S.stars)
	# 3. playing: a mix of finished levels, some from before stars existed (no stars yet)
	S.level = 26; S.best_level = 26; S.map_ch = 3; S.coins = 500; S.hints = 9; S.lives = 5; S.ads_removed = true
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	S.stars = {}
	for lv in range(1, 26):
		if lv % 4 != 0: S.stars[str(lv)] = [3, 2, 1, 3, 3, 2][lv % 6]
	S.save_game()
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	# the newest level, clean: 3 stars
	main._start_level()
	var n := await _play(0, 0)
	if n != 3 or S.stars_of(26) != 3: bad.append("clean win %d saved %d" % [n, S.stars_of(26)])
	await _shot("stars_win3")
	# replays of a level with no stars yet: 1 undo = 2, 2 hints = 2, 3 helps = 1
	for c in [[8, 1, 0, 2], [12, 0, 2, 2], [16, 2, 1, 1], [20, 3, 0, 1]]:
		await _tap_stone(c[0])
		if main.play_lv != c[0]: bad.append("replay %d did not start" % c[0]); continue
		n = await _play(c[1], c[2])
		if n != c[3] or S.stars_of(c[0]) != c[3]: bad.append("lv %d: %d undo %d hint -> shown %d saved %d" % [c[0], c[1], c[2], n, S.stars_of(c[0])])
		if c[0] == 16: await _shot("stars_win1")
	# a worse replay never lowers stars; a better one raises them and says "New best!"
	await _tap_stone(8)
	n = await _play(3, 0)
	if n != 1 or S.stars_of(8) != 2: bad.append("worse replay shown %d saved %d" % [n, S.stars_of(8)])
	await _tap_stone(8)
	n = await _play(0, 0)
	if n != 3 or S.stars_of(8) != 3 or not "New best!" in main.win_label.text: bad.append("better replay %d %d %s" % [n, S.stars_of(8), main.win_label.text])
	await _shot("stars_newbest")
	# an extra jar counts as a help: the mended cracked jar and the helpers' rescue jar (video or coins),
	# and it still counts after a Restart, because the jar stays
	await _tap_stone(4)
	await _ready_board()
	main._start_repair()
	await get_tree().create_timer(4.0).timeout
	if main.board.extra_state != "fixed": bad.append("mend did not finish: %s" % main.board.extra_state)
	n = await _play(0, 0)
	if n != 2: bad.append("mended jar win -> %d" % n)
	await _tap_stone(24)
	await _ready_board()
	main._grant_rescue("ad")
	await get_tree().create_timer(4.0).timeout
	main._load_state(Puzzle.copy(main.start_state), true)
	n = await _play(0, 0)
	if n != 2: bad.append("rescue jar + restart win -> %d" % n)
	if main._rescue != "done": bad.append("rescue state %s" % main._rescue)
	await _tap_stone(4)
	await _ready_board()
	main._start_repair()
	await get_tree().create_timer(4.0).timeout
	n = await _play(2, 0)
	if n != 1: bad.append("mended jar + 2 undos -> %d" % n)
	# the next level starts fresh: no jar help carried over
	main.next_btn.pressed.emit()
	await get_tree().create_timer(0.8).timeout
	if main._helps != 0: bad.append("helps carried to next level: %d" % main._helps)
	# Restart wipes the helps used so far
	await _tap_stone(20)
	await _ready_board()
	main._helps = 5
	main._load_state(Puzzle.copy(main.start_state), true)
	n = await _play(0, 0)
	if n != 3: bad.append("restart kept helps: %d" % n)
	# the map shows stars under every finished stone, none under the current or locked ones
	main._show_menu()
	main._show_map("menu")
	await get_tree().create_timer(0.5).timeout
	var mv = main.map_view
	mv._anim = {}
	mv.scroll = mv._centre(mv.geom(), 22)
	await get_tree().create_timer(0.5).timeout
	await _shot("stars_map")
	mv.scroll = mv._centre(mv.geom(), 6)
	await get_tree().create_timer(0.5).timeout
	await _shot("stars_map_ch1")
	print("STARS bad=", bad)
	get_tree().quit()
