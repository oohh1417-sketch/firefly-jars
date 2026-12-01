extends Node
## Screenshot of the map at the very bottom (chapter 1), to check the first scene fills the screen
func _ready():
	var S = get_tree().root.get_node("Save")
	S.level = 5; S.map_ch = 0
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	main.menu_layer.hide()
	main._show_map("menu")
	await get_tree().create_timer(2.0).timeout
	main.map_view.scroll = 1e9
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT"))
	get_tree().quit()
