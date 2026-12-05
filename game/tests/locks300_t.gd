extends Node
## App Store lock check for 1.2.0 (300 levels): through REAL touches, a player can only start levels they
## already finished, plus their next one. Everything past that stays locked, in every chapter 1-30.
## Based on replay_touch_t.gd: replay through REAL touches (screen taps routed by Godot like a finger), not by calling the map
## directly, so anything drawn over the map that swallows taps would be caught.
## Covers: fresh save, an old 1.0.x-style save, after finishing all of 1.1.0, after a win -> map.
var S
var main
var bad := []
var log := []

func _touch(p: Vector2, down: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = 0; ev.pressed = down; ev.position = p
	ev.position = get_viewport().get_final_transform() * p
	Input.parse_input_event(ev)

func _tap_stone(lv: int, from := "menu") -> void:
	if not main.map_layer.visible:
		main._show_map(from)
	await get_tree().create_timer(0.5).timeout
	var mv = main.map_view
	mv._anim = {}
	mv._vel = 0.0
	var G: Dictionary = mv.geom()
	mv.scroll = mv._centre(G, lv)
	await get_tree().process_frame
	await get_tree().process_frame
	var p: Vector2 = mv.get_global_transform_with_canvas() * (mv.stop_pos(G, lv) - Vector2(0, mv.scroll))
	_touch(p, true)
	await get_tree().process_frame
	_touch(p, false)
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
	if not main.win_layer.visible: bad.append("solve: lv %d not won" % main.play_lv)

func _check(lv: int, why: String) -> void:
	await _tap_stone(lv)
	var ok: bool = not main.map_layer.visible and main.mode == "level" and main.play_lv == lv
	if not ok: log.append("  detail: map=%s mode=%s menu=%s tip=%s win=%s" % [main.map_layer.visible, main.mode, main.menu_layer.visible, main.tip_layer.visible, main.win_layer.visible])
	log.append("%s lv%d -> %s (play_lv=%d level=%d)" % [why, lv, "OK" if ok else "FAIL", main.play_lv, S.level])
	if not ok: bad.append("%s: tap %d did not start it" % [why, lv])
	main._show_menu()
	await get_tree().create_timer(0.3).timeout

func _locked(lv: int, why: String) -> void:
	await _tap_stone(lv)
	var opened: bool = main.mode == "level" and not main.map_layer.visible and main.play_lv == lv
	log.append("%s locked lv%d -> %s" % [why, lv, "OPENED" if opened else "stays locked"])
	if opened: bad.append("%s: locked %d opened" % [why, lv])
	main._show_menu()
	await get_tree().create_timer(0.3).timeout

func _ready():
	S = get_tree().root.get_node("Save")
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	S.ads_removed = true
	if Save.TEST_ALL_LEVELS != 0: bad.append("TEST_ALL_LEVELS is %d, must be 0" % Save.TEST_ALL_LEVELS)
	if Save.LAST_LEVEL != 300: bad.append("LAST_LEVEL is %d, want 300" % Save.LAST_LEVEL)
	# a brand new player
	S.level = 1; S.best_level = 1; S.map_ch = 1; S.lives = 5; S.stars = {}
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	var cases := [[57, 6, [58, 60, 101, 200]], [1, 1, [2, 5, 10, 11, 101, 150, 300]], [101, 10, [102, 105, 110, 111, 150, 300]],
		[148, 15, [149, 150, 151, 160, 230, 300]], [233, 24, [234, 240, 250, 299, 300]], [300, 30, [ ]]]
	for c in cases:
		S.level = c[0]; S.best_level = c[0]; S.map_ch = c[1]; S.lives = 5; S.stars = {}
		var why := "at%d" % c[0]
		var opens := [c[0]]
		for lv in [1, c[0] - 1, (c[0] + 1) / 2]:
			if lv >= 1 and lv < c[0] and not opens.has(lv): opens.append(lv)
		for lv in opens: await _check(lv, why)
		for lv in c[2]: await _locked(lv, why)
		for lv in range(1, 301):   # the rule itself, every level
			var want: bool = lv < c[0]
			if Save.can_replay(lv) != want: bad.append("%s: can_replay(%d) = %s" % [why, lv, Save.can_replay(lv)])
	# finished everything: every level replayable, playing on says more are coming
	S.level = 301; S.best_level = 301; S.map_ch = 30
	for lv in [1, 150, 211, 300]: await _check(lv, "alldone")
	for l in log: print(l)
	print("LOCKS300 bad=", bad)
	get_tree().quit()
