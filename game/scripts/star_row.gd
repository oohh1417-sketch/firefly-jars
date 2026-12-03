extends Control
## Three stars on the win card. Gold for each star won, dim for the rest; the middle one is bigger.
## pop(n) makes the won stars pop in one after another with a twinkle.

var count := 0          # stars won (0-3)
var _born := [-1.0, -1.0, -1.0]   # when each star popped in (-1 = not yet)
var _now := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 130)

## Show n won stars, popping them in one by one.
func pop(n: int) -> void:
	count = clampi(n, 0, 3)
	_born = [-1.0, -1.0, -1.0]
	_now = 0.0
	for k in count:
		var at := 0.25 + k * 0.32
		get_tree().create_timer(at).timeout.connect(func():
			if not is_visible_in_tree():
				return
			_born[k] = _now
			Sound.play("twinkle", 1.0 + k * 0.12, -4.0))
	queue_redraw()

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_now += delta
		queue_redraw()

func _draw() -> void:
	var cx := size.x * 0.5
	var cy := size.y * 0.55
	var R := 50.0
	for k in 3:
		var big := k == 1
		var r := R * (1.18 if big else 0.92)
		var c := Vector2(cx + (k - 1) * R * 2.15, cy - (14.0 if big else 0.0))
		# the empty slot
		var slot := Art.star_points(c, r, r * 0.48)
		draw_colored_polygon(slot, Color(0.06, 0.08, 0.2, 0.75))
		var sl := slot.duplicate()
		sl.append(sl[0])
		draw_polyline(sl, Color(1, 0.9, 0.6, 0.35), 3.0, true)
		if k >= count or _born[k] < 0.0:
			continue
		# a won star: grows past full size and settles, with a soft glow
		var e: float = clampf((_now - _born[k]) / 0.35, 0.0, 1.0)
		var s: float = 1.0 + sin(e * PI) * 0.3 if e < 1.0 else 1.0
		s *= minf(1.0, e * 3.0)
		Art.glow(self, c, r * 2.0, Color("#ffc83c"), 0.45 * minf(1.0, e * 2.0))
		var pts := Art.star_points(c, r * s, r * s * 0.48)
		draw_colored_polygon(pts, Color("#ffcf3a"))
		draw_colored_polygon(Art.star_points(c - Vector2(0, r * s * 0.08), r * s * 0.62, r * s * 0.3), Color("#ffe98a"))
		var ol := pts.duplicate()
		ol.append(ol[0])
		draw_polyline(ol, Color(0.55, 0.3, 0.02, 0.9), 3.0, true)
