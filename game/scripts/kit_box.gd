class_name KitBox
extends StyleBox
## A box that shows the current world's painted kit piece (UiKit), or the drawn flat box when that world has none.

var kind := "pill"
var flat: StyleBox
var mod := Color.WHITE

func _init(k := "pill", f: StyleBox = null, m := Color.WHITE) -> void:
	kind = k
	flat = f
	mod = m
	if f != null:
		content_margin_left = f.content_margin_left
		content_margin_right = f.content_margin_right
		content_margin_top = f.content_margin_top
		content_margin_bottom = f.content_margin_bottom
	UiKit.boxes.append(self)

func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if UiKit.draw(to_canvas_item, kind, rect, mod):
		return
	if flat != null:
		flat.draw(to_canvas_item, rect)
