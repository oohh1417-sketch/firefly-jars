extends Node
## A short gameplay clip for previews. Run with movie maker mode, e.g.
## godot --path game --write-movie /tmp/clip.avi --fixed-fps 30 --resolution 540x1170 res://tests/run_movie.tscn  (LEVEL env)
func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = int(OS.get_environment("LEVEL")) if OS.get_environment("LEVEL") != "" else 63
	S.map_ch = Art.chapter_of(S.level).num
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(3.5).timeout
	main.menu_layer.hide()
	main._show_map("menu")
	await get_tree().create_timer(3.0).timeout
	main.map_layer.hide()
	main._start_level()
	await get_tree().create_timer(2.5).timeout
	main.moves_max = 0
	var path = Puzzle.solve(main.state)
	var k := 0
	for m in path:
		main._on_jar_tapped(m[0])
		await get_tree().create_timer(0.25).timeout
		main._on_jar_tapped(m[1])
		await get_tree().create_timer(0.75).timeout
		k += 1
		if k == 6:
			main._start_repair()
			await get_tree().create_timer(3.5).timeout
	await get_tree().create_timer(5.0).timeout
	get_tree().quit()
