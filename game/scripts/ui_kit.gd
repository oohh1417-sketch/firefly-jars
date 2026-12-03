class_name UiKit
extends RefCounted
## Hatem's painted UI kits (2026-12-03): res://art/ui/<world>/ holds panel.png (big boxes), btn.png (the
## main yellow button), pill.png (small boxes and wide buttons) and round.png (round buttons). "hub" is
## the home screen; each chapter can have its own. A world without a kit keeps the drawn glass look.

static var world := "hub"
static var _tex := {}
static var boxes: Array = []   # every KitBox made, so they redraw when the world changes

static func tex(kind: String) -> Texture2D:
	var path := "res://art/ui/%s/%s.png" % [world, kind]
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex[path]

## Text and line icons on this kit's pill and round buttons: white, or deep teal on a light kit (Tea Garden's mint).
static var _ink := {}
static func ink(kind := "pill") -> Color:
	var t := tex(kind)
	if t == null:
		return Color("#f3f5ff")
	var key := "%s/%s" % [world, kind]
	if not _ink.has(key):
		var img := t.get_image()
		if img.is_compressed():
			img.decompress()
		var sum := 0.0
		var n := 0
		var sz := img.get_size()
		for i in 9:   # the middle band, away from the rim
			for j in 5:
				var c := img.get_pixel(int(sz.x * (0.3 + i * 0.05)), int(sz.y * (0.35 + j * 0.075)))
				sum += c.get_luminance()
				n += 1
		_ink[key] = Color("#1f4a46") if sum / n > 0.62 else Color("#f3f5ff")
	return _ink[key]

static func set_world(w: String) -> void:
	if w == world:
		return
	world = w
	for b in boxes:
		b.emit_changed()

## Draws the kit piece into rect as a 9-slice. Shapes that are round at the ends (btn, pill, round) keep
## their ends as half circles of the rect's height; the panel keeps its corner decorations at a fixed size.
static func draw(ci_rid: RID, kind: String, rect: Rect2, mod := Color.WHITE) -> bool:
	var t := tex(kind)
	if t == null:
		return false
	var ts := t.get_size()
	var M: float
	var D: float
	if kind == "panel":
		M = minf(ts.y * 0.36, 170.0)
		D = minf(M * 0.42, minf(rect.size.x, rect.size.y) * 0.45)
	else:
		M = ts.y * 0.5
		D = minf(rect.size.y * 0.5, rect.size.x * 0.5)
	var sx := [0.0, M, ts.x - M, ts.x]
	var sy := [0.0, M, ts.y - M, ts.y]
	var dx := [rect.position.x, rect.position.x + D, rect.end.x - D, rect.end.x]
	var dy := [rect.position.y, rect.position.y + D, rect.end.y - D, rect.end.y]
	for i in 3:
		for j in 3:
			var dr := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			if dr.size.x <= 0.0 or dr.size.y <= 0.0:
				continue
			var sr := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			# the overlap of a pixel stops thin seams between the slices
			RenderingServer.canvas_item_add_texture_rect_region(ci_rid, dr.grow(0.4), t.get_rid(), sr, mod)
	return true
