extends Control
## The loading screen: a jar fills with things from every world, its golden lid screws on, then the menu fades in.
## Same scene as the iPhone version. Emits `finished` when it has faded out.

signal finished

const TIPS := ["Tip: tap a jar, then tap another jar to pour", "Tip: a jar with a ribbon only takes that color",
	"Tip: lidded jars open after a few pours", "Tip: a new daily puzzle arrives every day"]
const FILL_TIME := 2.0
const ORBS := [Vector2(0.15, 0.33), Vector2(0.85, 0.33), Vector2(0.1, 0.48), Vector2(0.9, 0.48), Vector2(0.16, 0.63), Vector2(0.84, 0.63),
	Vector2(0.12, 0.18), Vector2(0.88, 0.18), Vector2(0.11, 0.77), Vector2(0.89, 0.77)]
const KINDS := ["fish", "flower", "balloon", "umbrella"]   # chapter 1-10 things only
const SKY_KINDS := ["fish", "chest", "beachball", "flower", "carrot", "teacup", "gem", "gear", "umbrella", "balloon"]

var logo_font: Font
var ui_font: Font
var _now := 0.0
var _ready_at := -1.0
var _stars: Array = []
var _tip := ""
var _leaving := false
var still := false   # true when drawing the still splash image (no flying firefly, no text)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 70:
		_stars.append([rng.randf(), rng.randf() * 0.8, rng.randf() * TAU, 1.0 + rng.randf() * 2.0])
	_tip = TIPS[randi() % TIPS.size()]

func _process(delta: float) -> void:
	_now += min(delta, 0.05)
	if _ready_at < 0.0 and _now >= FILL_TIME:
		_ready_at = _now
	if _ready_at >= 0.0 and not _leaving and _now - _ready_at > Art.CAP_TOTAL + 0.5:
		_leaving = true
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.5)
		tw.tween_callback(func():
			finished.emit()
			queue_free())
	queue_redraw()

func _draw() -> void:
	var W := size.x
	var H := size.y
	var home := ResourceLoader.exists("res://art/home/jar.png")
	if not home:
		_draw_drawn(W, H)
		return
	# Hatem's painted home-screen art (2026-12-03): the night sky and hills, painted chapter things
	# drifting in the sky, and the glass jar on the hill filling up before its gold lid drops on
	var jw: float = min(W * 0.46, 420.0)
	var jh := jw * 663.0 / 480.0
	var ground := H * 0.72
	var r := Rect2(W * 0.5 - jw * 0.5, ground - jh, jw, jh)
	var bg: Texture2D = _pic("bg.jpg")
	var s: float = max(W / 887.0, ground / 1625.0)
	var o := Vector2((W - 887.0 * s) * 0.5, ground - 1625.0 * s)
	draw_texture_rect(bg, Rect2(o, Vector2(887, 1774) * s), false)
	var bottom := o.y + 1774.0 * s
	if bottom < H:
		var gc := Color8(79, 73, 95)   # the dark grass at the picture's foot, fading darker down the screen
		draw_polygon(PackedVector2Array([Vector2(0, bottom - 1.0), Vector2(W, bottom - 1.0), Vector2(W, H), Vector2(0, H)]), PackedColorArray([gc, gc, Color8(22, 18, 44), Color8(22, 18, 44)]))
		draw_polygon(PackedVector2Array([Vector2(0, bottom - 60.0 * s), Vector2(W, bottom - 60.0 * s), Vector2(W, bottom), Vector2(0, bottom)]), PackedColorArray([Color(gc, 0.0), Color(gc, 0.0), gc, gc]))
	Regions.hub = true
	for i in ORBS.size():   # one painted thing from each chapter, bobbing in the sky
		var q: Vector2 = ORBS[i]
		var p := Vector2(q.x * W, q.y * H + sin(_now * 1.2 + i * 1.7) * 6.0)
		Art.glow(self, p, W * 0.07, Color("#ffe6a0"), 0.18)
		Regions.mix_fly(self, SKY_KINDS[i], p, min(W * 0.045, 40.0), Art.COLORS[i % Art.COLORS.size()], _now * 6.0 + i, false, i * 3.0, _now)
	# logo
	_text_center("Jar", logo_font, 150, H * 0.13, Color("#ffd93b"), Color("#ff9f43"))
	var pill := Rect2(W * 0.5 - 140, H * 0.13 + 92, 280, 70)
	var was := UiKit.world
	UiKit.world = "hub"
	if not UiKit.draw(get_canvas_item(), "pill", pill):
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.07, 0.17, 0.45)
		sb.set_corner_radius_all(32)
		draw_style_box(sb, pill)
	UiKit.world = was
	_text_center("W O R L D", ui_font, 40, pill.get_center().y - 2, Color("#dfe7ff"))
	# the jar filling up: shadow and warm light, the things, then the glass in front
	var n: int = min(4, int(_now / FILL_TIME * 4.999))
	draw_set_transform(Vector2(W * 0.5, ground + 4.0), 0.0, Vector2(1.0, 0.14))
	draw_circle(Vector2.ZERO, jw * 0.55, Color(0, 0, 0.05, 0.4))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	Art.glow(self, Vector2(W * 0.5, r.position.y + jh * 0.6), jw * 1.3, Color("#ffcf4a"), 0.18 + 0.05 * n)
	var R := jw * 0.15
	var step := jh * 0.17
	for k in n:
		var p := Vector2(r.get_center().x + sin(_now * 2.0 + k) * 3.0 + (k % 2 - 0.5) * jw * 0.12, r.end.y - jh * 0.15 - step * (k + 0.5) + cos(_now * 2.4 + k) * 2.0)
		Regions.mix_fly(self, KINDS[k], p, R, Art.COLORS[k], _now * 8.0 + k, false, k * 3.0, _now)
	if n < 4 and not still:
		var t := fmod(_now / 0.4, 1.0)
		var target_y := r.end.y - jh * 0.15 - step * (n + 0.5)
		var from_y := r.position.y - jh * 0.5
		Regions.mix_fly(self, KINDS[n], Vector2(W * 0.5 + sin(t * 5.0 + n) * W * 0.2 * (1.0 - t), lerpf(from_y, target_y, t)), R, Art.COLORS[n], _now * 12.0, true, n * 3.0, _now)
	draw_texture_rect(_pic("jar.png"), r, false)
	# once full, the gold lid drops onto the rim with a little bounce
	if _ready_at >= 0.0:
		var lt: Texture2D = _pic("lid.png")
		var lw := jw * 0.7
		var lh := lw * 120.0 / 320.0
		var u := clampf((_now - _ready_at) / 0.45, 0.0, 1.0)
		var drop := (1.0 - u * u) * jh * 0.45
		var bounce := sin(clampf((_now - _ready_at - 0.45) / 0.3, 0.0, 1.0) * PI) * jh * 0.02
		var seat := r.position.y + jh * 0.03
		draw_texture_rect(lt, Rect2(W * 0.5 - lw * 0.5, seat - lh * 0.72 - drop - bounce, lw, lh), false, Color(1, 1, 1, minf(1.0, u * 3.0)))
	Regions.hub = false
	if still:
		return
	_text_center(tr("Filling the jars…") if _ready_at < 0.0 else tr("Ready!"), logo_font, 44, H * 0.8, Color("#fff3c4"), Color(0.1, 0.05, 0.2, 0.6))
	_text_center(tr(_tip), ui_font, 28, H * 0.8 + 56, Color("#e6e0ff"))

## The painted home pictures, kept here: a texture only held by a local variable can be freed before it is drawn.
var _pics := {}
func _pic(n: String) -> Texture2D:
	if not _pics.has(n):
		_pics[n] = load("res://art/home/" + n)
	return _pics[n]

## The older drawn loading screen, used only if the painted home art is missing.
func _draw_drawn(W: float, H: float) -> void:
	# Jar World: a twilight sky with a little bubble for each world, and mixed things filling the jar
	Regions.hub = true
	Regions.hub_sky(self, W, H, _now, H * 0.8)
	Regions.hub_land(self, W, H, H * 0.8)
	Regions.hub_orbs(self, W, H, _now, ORBS, min(W * 0.07, 60.0))
	# logo
	_text_center("Jar", logo_font, 150, H * 0.17, Color("#ffd93b"), Color("#ff9f43"))
	var pill := Rect2(W * 0.5 - 130, H * 0.17 + 92, 260, 64)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.17, 0.45)
	sb.border_color = Color(0.72, 0.8, 1.0, 0.28)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(32)
	sb.anti_aliasing = true
	draw_style_box(sb, pill)
	_text_center("W O R L D", ui_font, 40, pill.get_center().y - 2, Color("#dfe7ff"))
	# the jar filling up
	var jw: float = min(W * 0.26, 200.0)
	var jh := jw * 2.5
	var r := Rect2(W * 0.5 - jw * 0.5, H * 0.52 - jh * 0.5, jw, jh)
	var n: int = min(4, int(_now / FILL_TIME * 4.999))
	Art.glow(self, Vector2(W * 0.5, r.position.y + jh * 0.55), jw * 2.2, Color("#ffcf4a"), 0.18 + 0.05 * n)
	Art.jar_back(self, r)
	var step := (r.size.y - r.size.x * 0.42) / 4.0
	var R := jw * 0.29
	for k in n:
		var p := Vector2(r.get_center().x + sin(_now * 2.0 + k) * 2.0, r.end.y - jw * 0.16 - step * (k + 0.5) + cos(_now * 2.4 + k) * 2.0)
		Regions.mix_fly(self, KINDS[k], p, R, Art.COLORS[k], _now * 8.0 + k, false, k * 3.0, _now)
	if n < 4 and not still:
		var t := fmod(_now / 0.4, 1.0)
		var target_y := r.end.y - jw * 0.16 - step * (n + 0.5)
		var from_y := r.position.y - jh * 0.6
		Regions.mix_fly(self, KINDS[n], Vector2(W * 0.5 + sin(t * 5.0 + n) * W * 0.25 * (1.0 - t), lerpf(from_y, target_y, t)), R, Art.COLORS[n], _now * 12.0, true, n * 3.0, _now)
	Art.jar_front(self, r, Art.jar_line(), max(2.0, R * 0.11))
	if _ready_at >= 0.0:
		Art.cap(self, r, _now - _ready_at)
	Regions.hub = false
	# status and tip
	if still:
		return
	_text_center(tr("Filling the jars…") if _ready_at < 0.0 else tr("Ready!"), logo_font, 44, H * 0.85, Color("#fff3c4"))
	_text_center(tr(_tip), ui_font, 28, H * 0.85 + 56, Color("#9aa6d6"))

func _text_center(t: String, f: Font, fs: int, y: float, col: Color, outline := Color(0, 0, 0, 0)) -> void:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pos := Vector2((size.x - w) * 0.5, y + f.get_ascent(fs) * 0.5)
	if outline.a > 0.0:
		draw_string_outline(f, pos, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 10, outline)
	draw_string(f, pos, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
