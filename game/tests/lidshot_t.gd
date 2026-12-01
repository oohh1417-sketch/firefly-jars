extends Node
## Screenshot of a level with a finished (lidded) jar and a locked lid. OUT env = folder, LEVEL env = level.
func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = int(OS.get_environment("LEVEL")) if OS.get_environment("LEVEL") != "" else 65
	S.map_ch = Art.chapter_of(S.level).num
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	main.menu_layer.hide()
	main._start_level()
	if OS.get_environment("NOMOVES") != "":   # just the starting board, with its locked lid
		await get_tree().create_timer(8.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") + "/lids0.png")
		get_tree().quit()
		return
	main.moves_max = 0
	for m in Puzzle.solve(main.state):
		while main.board.is_busy():
			await get_tree().process_frame
		main._on_jar_tapped(m[0])
		main._on_jar_tapped(m[1])
		await get_tree().create_timer(0.8).timeout
		if main.board.corks.size() >= 2:
			break
	await get_tree().create_timer(3.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") + "/lids.png")
	get_tree().quit()
