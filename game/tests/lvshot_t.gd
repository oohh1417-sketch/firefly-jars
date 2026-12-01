extends Node
## Screenshot of level LEVEL after a couple of seconds (checks painted jars)
func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = int(OS.get_environment("LEVEL")); S.lives = 5; S.color_blind = OS.get_environment("CB") == "1"
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	main.menu_layer.hide()
	if OS.get_environment("SKIN") != "": Art.jar_skin = OS.get_environment("SKIN")
	main._start_level()
	await get_tree().create_timer(float(OS.get_environment("HOLD")) if OS.get_environment("HOLD") != "" else 3.0).timeout
	await RenderingServer.frame_post_draw
	if OS.get_environment("ONLY") != "":   # force a color jar to check its ribbon
		main.state.only[1] = 2
		main.board.queue_redraw()
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT"))
	get_tree().quit()
