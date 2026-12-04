extends Node
## Replay through REAL touches (screen taps routed by Godot like a finger), not by calling the map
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
	log.append("%s lv%d -> %s (play_lv=%d level=%d)" % [why, lv, "OK" if ok else "FAIL", main.play_lv, S.level])
	if not ok: bad.append("%s: tap %d did not start it" % [why, lv])
	main._show_menu()
	await get_tree().create_timer(0.3).timeout

func _ready():
	S = get_tree().root.get_node("Save")
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "tutorial_done": true, "streak": true}
	S.ads_removed = true
	if OS.get_environment("LANG_T") != "": S.language = OS.get_environment("LANG_T")
	S.level = 23; S.best_level = 23; S.map_ch = 3; S.lives = 5
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	for lv in [1, 2, 9, 10, 11, 15, 21, 22]:
		await _check(lv, "level23")
	# a player who reached the end of 1.1.0
	S.level = 101; S.best_level = 101; S.map_ch = 10
	for lv in [1, 50, 55, 99, 100]:
		await _check(lv, "alldone")
	# a 1.0.x player further than 100 (1.0 had 200 levels)
	S.level = 137; S.best_level = 137; S.map_ch = 13
	for lv in [3, 64, 100]:
		await _check(lv, "past100")
	# stars recorded / not recorded mixed
	S.level = 40; S.best_level = 40; S.map_ch = 4; S.stars = {"5": 3}
	for lv in [5, 6, 39]:
		await _check(lv, "stars")
	# levels won during the TestFlight unlock, ahead of real progress (the sister's case)
	S.level = 12; S.best_level = 12; S.map_ch = 2; S.stars = {"3": 3, "30": 2, "55": 3, "100": 1}
	for lv in [3, 11, 30, 55, 100]:
		await _check(lv, "wonAhead")
	for lv in [13, 31, 54, 99]:   # never won, past progress: must stay locked
		await _tap_stone(lv)
		if main.mode == "level" and not main.map_layer.visible and main.play_lv == lv:
			bad.append("locked %d opened" % lv)
		log.append("locked lv%d -> %s" % [lv, "stays locked" if main.map_layer.visible else "OPENED"])
		main._show_menu()
		await get_tree().create_timer(0.3).timeout
	# win a won-ahead level: it is a free replay, progress / coins / hints do not move
	var snap := {"level": S.level, "coins": S.coins, "hints": S.hints, "skill": S.skill, "best": S.best_level}
	await _tap_stone(55)
	if not main._replay(): bad.append("won-ahead 55 is not a replay")
	await _solve()
	var snap2 := {"level": S.level, "coins": S.coins, "hints": S.hints, "skill": S.skill, "best": S.best_level}
	if snap != snap2: bad.append("won-ahead replay changed progress %s -> %s" % [snap, snap2])
	if main.win_coins_row.visible: bad.append("won-ahead replay shows coins")
	log.append("won-ahead win: %s -> %s" % [snap, snap2])
	# "Next level" after it: 56 was never won, so the player's real level (12) comes up
	main.next_btn.pressed.emit()
	await get_tree().create_timer(3.0).timeout
	if main.tip_layer.visible: main._show_next_tip()
	log.append("next after 55 -> play_lv=%d (want 12)" % main.play_lv)
	if main.play_lv != 12: bad.append("next after won-ahead 55 went to %d" % main.play_lv)
	main._show_menu()
	for l in log: print(l)
	print("TOUCH bad=", bad)
	get_tree().quit()
