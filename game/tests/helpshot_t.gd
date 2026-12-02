extends Node
## Screenshots of the helpers mending the cracked jar at a few moments (LEVEL, OUT folder env).
func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = int(OS.get_environment("LEVEL")); S.lives = 5
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	main.menu_layer.hide()
	main._start_level()
	await get_tree().create_timer(2.5).timeout
	main._start_repair()
	var last := 0.0
	for at in [0.5, 0.95, 1.1, 1.4, 1.9]:
		await get_tree().create_timer(at - last).timeout
		last = at
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") + "/h_%d.png" % int(at * 100))
	get_tree().quit()
