extends Node
## Frames of the lid dropping and the jar closing in each chapter (REGIONS = theme indexes, OUT = folder).
## For each chapter it plays level n*10+1 until the first jar is finished, then saves 40 frames.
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
		main.moves_max = 9999
		var path = Puzzle.solve(main.state)
		if path == null:
			print("no path ", n)
			continue
		for m in path:
			while main.board.is_busy():
				await get_tree().process_frame
			var before: int = main.board.corks.size()
			var done_before := []
			for j in main.state.jars.size():
				done_before.append(Puzzle.is_jar_done(main.state.jars[j]))
			main._on_jar_tapped(m[0])
			main._on_jar_tapped(m[1])
			if Puzzle.is_jar_done(main.state.jars[m[1]]) and not done_before[m[1]]:
				var p: Vector2 = main.board.get_global_transform_with_canvas() * main.board.jar_top_point(m[1])
				print("CLIP %d jar %d at %d %d" % [n, m[1], p.x, p.y])
				for f in 48:
					await get_tree().create_timer(1.0 / 16.0).timeout
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/c%02d_%03d.png" % [out, n, f])
				break
			await get_tree().create_timer(0.5).timeout
	print("CLIPS done")
	get_tree().quit()
