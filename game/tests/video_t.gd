extends Node
## Records frames of a level being played (for a preview video). OUT env = folder, LEVEL env = level.
func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = int(OS.get_environment("LEVEL")) if OS.get_environment("LEVEL") != "" else 63
	S.map_ch = Art.chapter_of(S.level).num
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	main.menu_layer.hide()
	main._start_level()
	await get_tree().create_timer(1.5).timeout
	main.moves_max = 0
	var path = Puzzle.solve(main.state)
	var out := OS.get_environment("OUT")
	var f := 0
	var next_move := 0.5
	var t := 0.0
	var k := 0
	while t < 12.0:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out + "/f%04d.png" % f)
		f += 1
		t += 1.0 / 20.0
		if t > next_move and k < path.size():
			main._on_jar_tapped(path[k][0])
			main._on_jar_tapped(path[k][1])
			k += 1
			next_move = t + 0.9
		await get_tree().create_timer(1.0 / 20.0).timeout
	get_tree().quit()
