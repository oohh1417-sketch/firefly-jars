extends Node
## Still of a locked jar (lid with pours-left number) in each chapter (REGIONS = theme indexes, OUT = folder).
func _ready():
	var S = get_tree().root.get_node("Save")
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	var out := OS.get_environment("OUT")
	for i in OS.get_environment("REGIONS").split(","):
		var n := int(i)
		S.level = n * 10 + 1
		S.map_ch = n + 1
		main.map_layer.hide()
		main.menu_layer.hide()
		main._start_level()
		await get_tree().create_timer(2.0).timeout
		main.state.locks[0] = 5
		main.state.locks[1] = 0
		main.board.queue_redraw()
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		var p: Vector2 = main.board.get_global_transform_with_canvas() * main.board.jar_top_point(0)
		var q: Vector2 = main.board.get_global_transform_with_canvas() * main.board.jar_top_point(1)
		print("LOCK %d at %d %d open %d %d" % [n, p.x, p.y, q.x, q.y])
		get_viewport().get_texture().get_image().save_png("%s/l%02d.png" % [out, n])
	print("LOCKS done")
	get_tree().quit()
