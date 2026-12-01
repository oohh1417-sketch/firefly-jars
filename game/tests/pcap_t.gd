extends Node2D
## Pirate Cove close-up: the cork falling at several moments, then the cracked bottle and a color (rope) bottle.
func _ready():
	for i in Art.THEMES.size():
		if Art.THEMES[i].name == OS.get_environment("WORLD"):
			Art.region = i
	await get_tree().create_timer(0.5).timeout
	queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT"))
	get_tree().quit()

func _draw():
	draw_rect(Rect2(0, 0, 2400, 1400), Color("#7fc8e8"))
	var T: float = Art.CAP_TOTAL
	var ages := [T * 0.15, T * 0.35, T * 0.55, T * 0.8, T - 0.02, T + 0.08, T + 0.16, T + 1.0]
	for k in ages.size() + 2:
		var r := Rect2(30 + k * 236, 300, 190, 500)
		Art.jar_back(self, r)
		Regions.corked = k < ages.size()
		Art.jar_front(self, r, Color("#ffffffcc"), 4.0)
		Regions.corked = false
		if k < ages.size():
			Art.cap(self, r, ages[k])
		elif k == ages.size():
			RegionsMore.img_jar(self, r, "jar_cracked", Color.WHITE)
		else:
			RegionsMore.img_ribbon(self, r, Color("#e8456b"))
			Art.cap(self, r, T + 1.0)
			RegionsMore.img_ribbon(self, r, Color("#e8456b"))
