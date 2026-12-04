class_name RegionsMore
extends RefCounted
## Jar World chapters 7 to 10: Balloon Carnival, Rainy Rooftops, Clockwork Town and Ember Volcano.
## Each has its own scene, things to sort, jar, lid, shelf, sparks and helper creature.
## regions.gd hands these worlds over to the functions here.

const NAMES := ["carnival", "rainy", "clockwork", "volcano"]

# ---------- painted art (Hatem's pictures: res://art/carnival/, res://art/reef/) ----------
## How each painted world's pictures fit the game, in the jar art's own pixels (320 wide):
## top / bot: the share of the jar picture's height kept unstretched at the top and the bottom;
## rim: extra polish on the open top (carnival's plain glass); lid_w: lid width per jar width;
## seat: how far the lid's bottom edge reaches below its seat (per lid width); flag: a waving flag;
## floor: how high the bottom item sits above the jar's foot (per jar width; the coral base is tall);
## deco: the world's drawn jar decorations too (the reef picture has its own coral and bubbles);
## glass: how strongly the painted glass shows; ribbon: where the painted ribbon sits on the jar.
const PAINT := {
	"carnival": {"top": 0.18, "bot": 0.15, "rim": false, "lid_w": 0.9567, "seat": -0.0314, "closed": 150, "flag": false, "floor": 0.25, "ceil": 0.3, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 620), "fly": [1, 2]},   # the carnival popcorn jar (2026-12-03): striped band with bulbs, tent lid with its own pennant
	"reef": {"top": 0.24, "bot": 0.29, "rim": false, "lid_w": 0.8313, "seat": 0.1072, "closed": 150, "flag": false, "floor": 0.42, "ceil": 0.36, "deco": false, "glass": 1.8,
		"ribbon": Rect2(57.1, 65.0, 224.2, 74.4), "pearl": true},
	"pirate": {"top": 0.45, "bot": 0.16, "rim": false, "lid_w": 0.3625, "seat": 0.98, "plug": [36, 150], "closed": 150, "flag": false, "floor": 0.29, "ceil": 0.45, "deco": false, "glass": 1.8,
		"ribbon": Rect2(0, 0, 320, 581), "fly": [1]},   # the "ribbon" is the bottle's own rope from Hatem's white-rope picture; the lid is the full cork, mostly hidden in the neck
	"beach": {"top": 0.3, "bot": 0.18, "rim": false, "lid_w": 0.7127, "seat": 0.075, "closed": 150, "flag": false, "floor": 0.3, "ceil": 0.4, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 576), "fly": [1]},   # the seal swims in (pose 1) instead of stepping
	"sunpetal": {"top": 0.3, "bot": 0.2, "rim": false, "lid_w": 0.9034, "seat": 0.2727, "closed": 150, "flag": false, "floor": 0.38, "ceil": 0.42, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 576), "fly": [1]},   # the bee flies in (pose 1) instead of stepping
	"farm": {"top": 0.3, "bot": 0.2, "rim": false, "lid_w": 0.8628, "seat": 0.137, "closed": 150, "flag": false, "floor": 0.27, "ceil": 0.28, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 527), "fly": [1]},   # the lamb leaps in (pose 1) instead of stepping
	"tea": {"top": 0.3, "bot": 0.25, "rim": false, "lid_w": 0.625, "seat": -0.0718, "closed": 150, "flag": false, "floor": 0.3, "ceil": 0.3, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 562), "fly": [1]},   # the hedgehog bounces in rolled up (pose 1)
	"grove": {"top": 0.24, "bot": 0.23, "rim": false, "lid_w": 1.0331, "seat": 0.0259, "closed": 150, "flag": false, "floor": 0.25, "ceil": 0.26, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 1136), "fly": [1]},
	"clockwork": {"top": 0.14, "bot": 0.12, "rim": false, "lid_w": 0.7703, "seat": -0.0509, "closed": 150, "flag": false, "floor": 0.24, "ceil": 0.26, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 612), "fly": [1]},   # the wind-up robot flies in on its propeller (pose 1)
	"rainy": {"top": 0.24, "bot": 0.13, "rim": false, "lid_w": 0.7309, "seat": -0.0373, "closed": 150, "flag": false, "floor": 0.25, "ceil": 0.4, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 740), "fly": [1]},   # the frog leaps in (pose 1)
	# chapters 11-14 (2026-12-04, made with the image robot): "pad" lets the jar's painted decorations reach
	# past the jar's sides (left, right, per jar width), so the glass itself fills the jar's place
	"treetop": {"top": 0.21, "bot": 0.16, "rim": false, "lid_w": 1.3981, "seat": 0.1393, "closed": 0, "lid_fb": 0.9677, "glass_x": [0.1529, 0.8694], "flag": false, "floor": 0.459, "ceil": 0.439, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 640.7), "fly": [1], "pad": [0.31, 0.2769]},
	"jungle": {"top": 0.199, "bot": 0.285, "rim": false, "lid_w": 0.8382, "seat": 0.0899, "closed": 0, "lid_fb": 0.9764, "glass_x": [0.1217, 0.7667], "flag": false, "floor": 0.706, "ceil": 0.318, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 562.9), "fly": [1], "pad": [0.1445, 0.31]},
	"dino": {"top": 0.226, "bot": 0.317, "rim": false, "lid_w": 0.9946, "seat": 0.1717, "closed": 0, "lid_fb": 0.9818, "glass_x": [0.173, 0.9721], "flag": false, "floor": 0.804, "ceil": 0.417, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 587.9), "fly": [1], "pad": [0.31, 0.1082]},
	"pumpkin": {"top": 0.183, "bot": 0.29, "rim": false, "lid_w": 1.1386, "seat": 0.0802, "closed": 0, "lid_fb": 0.9689, "glass_x": [0.1462, 0.9363], "flag": false, "floor": 0.765, "ceil": 0.332, "deco": false, "glass": 1.6,
		"ribbon": Rect2(0, 0, 320, 613.6), "fly": [1], "pad": [0.2687, 0.154]},
	"toy": {"top": 0.202, "bot": 0.293, "rim": false, "lid_w": 1.008, "seat": 0.1815, "closed": 0, "lid_fb": 0.9701, "glass_x": [0.182, 0.9877], "flag": false, "floor": 0.785, "ceil": 0.425, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.31, 0.0766],
		"ribbon": Rect2(0, 0, 320, 637.1)},
	"music": {"top": 0.217, "bot": 0.293, "rim": false, "lid_w": 0.9379, "seat": 0.2479, "closed": 0, "lid_fb": 0.9697, "glass_x": [0.019, 0.7533], "flag": false, "floor": 0.607, "ceil": 0.475, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.01, 0.31],
		"ribbon": Rect2(0, 0, 320, 513.6)},
	"knight": {"top": 0.194, "bot": 0.367, "rim": false, "lid_w": 0.9198, "seat": 0.2115, "closed": 0, "lid_fb": 0.9793, "glass_x": [0.2534, 0.9698], "flag": false, "floor": 0.857, "ceil": 0.441, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.31, 0.017],
		"ribbon": Rect2(0, 0, 320, 578.6)},
	"wizard": {"top": 0.188, "bot": 0.344, "rim": false, "lid_w": 1.4862, "seat": 0.1278, "closed": 0, "lid_fb": 0.9944, "glass_x": [0.1016, 0.9029], "flag": false, "floor": 0.883, "ceil": 0.434, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.2135, 0.2073],
		"ribbon": Rect2(0, 0, 320, 594.3)},
	"alpine": {"top": 0.215, "bot": 0.305, "rim": false, "lid_w": 1.3407, "seat": 0.111, "closed": 0, "lid_fb": 0.9682, "glass_x": [0.0346, 0.7801], "flag": false, "floor": 0.662, "ceil": 0.393, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.0543, 0.31],
		"ribbon": Rect2(0, 0, 320, 518.6)},
	"ember": {"top": 0.201, "bot": 0.239, "rim": false, "lid_w": 1.1026, "seat": 0.1802, "closed": 0, "lid_fb": 0.9818, "glass_x": [0.1373, 0.9252], "flag": false, "floor": 0.634, "ceil": 0.444, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.2736, 0.1869],
		"ribbon": Rect2(0, 0, 320, 606.4)},
	"kite": {"top": 0.178, "bot": 0.254, "rim": false, "lid_w": 1.219, "seat": 0.2105, "closed": 0, "lid_fb": 0.0, "glass_x": [0.0079, 0.8069], "flag": false, "floor": 0.66, "ceil": 0.42, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.0526, 0.31],
		"ribbon": Rect2(0, 0, 320, 628.6)},
	"sweets": {"top": 0.249, "bot": 0.259, "rim": false, "lid_w": 1.1644, "seat": 0.2661, "closed": 0, "lid_fb": 0.9435, "glass_x": [0.1284, 0.8716], "flag": false, "floor": 0.644, "ceil": 0.54, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.2755, 0.2773],
		"ribbon": Rect2(0, 0, 320, 523.6)},
	"thunder": {"top": 0.185, "bot": 0.206, "rim": false, "lid_w": 1.0634, "seat": 0.1691, "closed": 0, "lid_fb": 0.9577, "glass_x": [0.0614, 0.9453], "flag": false, "floor": 0.51, "ceil": 0.421, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.1154, 0.1114],
		"ribbon": Rect2(0, 0, 320, 671.4)},
	"whale": {"top": 0.201, "bot": 0.228, "rim": false, "lid_w": 1.03, "seat": 0.1961, "closed": 0, "lid_fb": 0.9812, "glass_x": [0.0838, 0.7734], "flag": false, "floor": 0.539, "ceil": 0.446, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.1064, 0.31],
		"ribbon": Rect2(0, 0, 320, 555.7)},
	"night": {"top": 0.203, "bot": 0.265, "rim": false, "lid_w": 1.2176, "seat": 0.2513, "closed": 0, "lid_fb": 0.9744, "glass_x": [0.1306, 0.8604], "flag": false, "floor": 0.741, "ceil": 0.551, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.2834, 0.2992],
		"ribbon": Rect2(0, 0, 320, 587.9)},
	"stars": {"top": 0.197, "bot": 0.318, "rim": false, "lid_w": 0.9892, "seat": 0.1635, "closed": 0, "lid_fb": 0.9658, "glass_x": [0.0815, 0.7912], "flag": false, "floor": 0.789, "ceil": 0.408, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.1264, 0.31],
		"ribbon": Rect2(0, 0, 320, 565.7)},
	"blackhole": {"top": 0.213, "bot": 0.218, "rim": false, "lid_w": 1.0624, "seat": 0.2982, "closed": 0, "lid_fb": 0.9352, "glass_x": [0.0279, 0.9854], "flag": false, "floor": 0.556, "ceil": 0.558, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.0778, 0.0662],
		"ribbon": Rect2(0, 0, 320, 735.7)},
	"paper": {"top": 0.198, "bot": 0.219, "rim": false, "lid_w": 1.0474, "seat": 0.1656, "closed": 0, "lid_fb": 0.9706, "glass_x": [0.1239, 0.8783], "flag": false, "floor": 0.585, "ceil": 0.415, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.262, 0.262],
		"ribbon": Rect2(0, 0, 320, 585.7)},
	"rocket": {"top": 0.216, "bot": 0.3, "rim": false, "lid_w": 0.9085, "seat": 0.1987, "closed": 0, "lid_fb": 0.9791, "glass_x": [0.2266, 0.8113], "flag": false, "floor": 0.729, "ceil": 0.423, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.31, 0.2451],
		"ribbon": Rect2(0, 0, 320, 515.0)},
	"crater": {"top": 0.211, "bot": 0.281, "rim": false, "lid_w": 0.8138, "seat": 0.1448, "closed": 0, "lid_fb": 0.9808, "glass_x": [0.0838, 0.7801], "flag": false, "floor": 0.64, "ceil": 0.364, "deco": false, "glass": 1.6, "fly": [1], "pad": [0.1144, 0.31],
		"ribbon": Rect2(0, 0, 320, 527.9)},
}
static func paint() -> Dictionary:
	return PAINT.get(Regions.cur().name, PAINT.carnival)

## The rectangle the jar picture fills: the jar's place, widened where the painted decorations reach past the glass.
static func wide(r: Rect2) -> Rect2:
	var pd: Array = paint().get("pad", [0.0, 0.0])
	return Rect2(r.position.x - r.size.x * pd[0], r.position.y, r.size.x * (1.0 + pd[0] + pd[1]), r.size.y)

## How high the bottom item sits above the jar's foot, per jar width.
static func slot_floor() -> float:
	if Regions.cur().has("img"):
		return paint().floor
	return 0.16

## How much room is kept free above the top item, per jar width (a tall neck needs more).
static func slot_ceil() -> float:
	if Regions.cur().has("img"):
		return paint().get("ceil", 0.26)
	return 0.26

## The painted picture folder of a world, by name ("" when it is drawn in code). Items use this, not
## the current world, because the menu and loading screen show every world's item together.
static func art_of(world: String) -> String:
	for T in Art.THEMES:
		if T.name == world:
			return T.get("img", "")
	return ""

## True when this painted world's lid is a cork that goes INTO the neck (Pirate Cove).
static func plugged() -> bool:
	return Regions.cur().has("img") and paint().has("plug")

## The front of the glass lip and neck (jar art rows plug[0]..plug[1]), drawn again over a cork lid so the
## cork sits inside the bottle's neck with only the cloth top above the rim.
static func img_neck_front(ci: CanvasItem, cx: float, top: float, w: float, a: float) -> void:
	var rows: Array = paint().plug
	var s := w / 320.0
	ci.draw_texture_rect_region(tex(Regions.cur().img + "jar_front.png"), Rect2(cx - w * 0.5, top + rows[0] * s, w, (rows[1] - rows[0]) * s), Rect2(0, rows[0], 320, rows[1] - rows[0]), Color(1, 1, 1, a))

## Painted items' size per item radius (picture width, height).
const ITEM_SZ := {"sunpetal": Vector2(2.0, 2.0 * 287.0 / 300.0), "farm": Vector2(1.4, 1.4 * 550.0 / 300.0), "tea": Vector2(1.9, 1.9 * 224.0 / 300.0), "grove": Vector2(1.75, 1.75 * 262.0 / 300.0), "clockwork": Vector2(1.7, 1.7 * 304.0 / 300.0), "rainy": Vector2(2.2, 2.2 * 289.0 / 300.0)}

static var _tex := {}
## The closed jar (jar_closed.png): the world's jar drawn with its lid on, cut off below the neck
## (its last "closed" rows line up with the open jar's top rows). Once a dropping lid lands, this
## picture replaces the loose lid so lid and rim always fit exactly. Every chapter can have one.
## Chapters 11-30 have no closed-jar picture: their lid stays a separate picture on top of the open jar.
static func lid_only() -> bool:
	return Regions.cur().has("img") and paint().get("closed", 150) <= 0

static func img_closed(ci: CanvasItem, r: Rect2, a := 1.0) -> bool:
	if not Regions.cur().has("img") or paint().get("closed", 150) <= 0:
		return false   # closed 0: the landed lid stays as it is (chapters 11-30: no separate closed-jar picture)
	var path: String = Regions.cur().img + "jar_closed.png"
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	var t: Texture2D = _tex[path]
	if t == null:
		return false
	r = wide(r)
	var s := r.size.x / t.get_size().x
	var above: float = t.get_size().y - paint().get("closed", 150)
	ci.draw_texture_rect(t, Rect2(r.position.x, r.position.y - above * s, r.size.x, t.get_size().y * s), false, Color(1, 1, 1, a))
	if Regions.cur().name == "clockwork":   # the little bell in the clock-tower lid
		_bell_at(ci, Vector2(r.position.x, r.position.y - above * s) + CLOSED_BELL * s, s * 0.5405, a, r.position.x)
	return true

static func tex(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path)
	return _tex[path]

## The jar's open top, for more depth: a shaded opening behind the items, and in front a
## stronger lip with a bright front highlight (picture pixels of the 320 wide jar art).
static func img_rim_back(ci: CanvasItem, r: Rect2, a: float) -> void:
	if not paint().rim:
		return
	var s := r.size.x / 320.0
	var c := r.position + Vector2(160, 23) * s
	# polygons, not draw_set_transform: the board may already be drawing this jar under a transform
	ci.draw_colored_polygon(_ell(c, 98.0 * s, 11.8 * s), Color(0.08, 0.2, 0.42, 0.22 * a))
	ci.draw_colored_polygon(_ell(c + Vector2(0, -2.6 * s), 80.0 * s, 9.6 * s), Color(0.05, 0.14, 0.32, 0.18 * a))

static func img_rim_front(ci: CanvasItem, r: Rect2, a: float) -> void:
	if not paint().rim:
		return
	var s := r.size.x / 320.0
	var t := tex(Regions.cur().img + "jar_front.png")
	# the lip again, so it reads as solid glass and not a faint line
	ci.draw_texture_rect_region(t, Rect2(r.position, Vector2(r.size.x, 52.0 * s)), Rect2(0, 0, 320, 52), Color(1, 1, 1, 0.45 * a))
	var c := r.position + Vector2(160, 26) * s
	var arc := PackedVector2Array()
	for k in 25:
		var u := lerpf(0.18, PI - 0.18, k / 24.0)
		arc.append(c + Vector2(cos(u) * 104.0, sin(u) * 15.0) * s)
	ci.draw_polyline(arc, Color(1, 1, 1, 0.55 * a), maxf(1.0, 3.2 * s), true)
	# a soft shine on the shoulder, like the base has
	ci.draw_colored_polygon(_ell(r.position + Vector2(92, 74) * s, 22.0 * s, 7.7 * s, -0.35), Color(1, 1, 1, 0.16 * a))

## The jar's front decorations (jar_deco.png: vines, leaves, lanterns, roots cut from jar_front), drawn
## once more after the things inside, so the things sit behind them in the glass (Hatem). from_row skips
## the top rows (picture rows of the 320 wide art), where a closed jar shows its own picture instead.
## Chapters 11-30 (no closed-jar picture): once the lid sits on the neck, the jar's glass and decorations
## above the lid's bottom edge are not drawn, so no rim or neck pokes out beside or behind the lid (Hatem).
static var clip_y := -INF
static var clip_x := Vector2(-INF, INF)   # only the glass columns are cut; handles beside the glass keep their tops

static func _clip_region(ci: CanvasItem, t: Texture2D, dst: Rect2, src: Rect2, mod := Color.WHITE) -> void:
	if dst.position.y < clip_y and dst.size.y > 0.0 and dst.size.x > 0.0 and (dst.position.x < clip_x.x or dst.end.x > clip_x.y):
		var x0 := clampf(clip_x.x, dst.position.x, dst.end.x)
		var x1 := clampf(clip_x.y, dst.position.x, dst.end.x)
		var k := src.size.x / dst.size.x
		if x0 > dst.position.x:   # left of the glass: drawn whole
			ci.draw_texture_rect_region(t, Rect2(dst.position.x, dst.position.y, x0 - dst.position.x, dst.size.y), Rect2(src.position.x, src.position.y, (x0 - dst.position.x) * k, src.size.y), mod)
		if x1 < dst.end.x:   # right of the glass: drawn whole
			ci.draw_texture_rect_region(t, Rect2(x1, dst.position.y, dst.end.x - x1, dst.size.y), Rect2(src.position.x + (x1 - dst.position.x) * k, src.position.y, (dst.end.x - x1) * k, src.size.y), mod)
		if x1 <= x0:
			return
		src = Rect2(src.position.x + (x0 - dst.position.x) * k, src.position.y, (x1 - x0) * k, src.size.y)
		dst = Rect2(x0, dst.position.y, x1 - x0, dst.size.y)
	if dst.position.y < clip_y and dst.size.y > 0.0:
		if dst.end.y <= clip_y:
			return
		var f := (clip_y - dst.position.y) / dst.size.y
		src = Rect2(src.position.x, src.position.y + src.size.y * f, src.size.x, src.size.y * (1.0 - f))
		dst = Rect2(dst.position.x, clip_y, dst.size.x, dst.end.y - clip_y)
	ci.draw_texture_rect_region(t, dst, src, mod)

## Where the landed lid's bottom edge is (canvas y), for clip_y; -INF while the lid is still dropping.
static func lid_clip(r: Rect2, age: float) -> float:
	var fb: float = paint().get("lid_fb", 0.0)
	if not lid_only() or fb <= 0.0 or age < Art.CAP_DROP:
		return -INF
	var w := r.size.x
	var t := tex(Regions.cur().img + "lid.png")
	var lw: float = w * paint().lid_w
	var lh := lw * t.get_size().y / t.get_size().x
	var yb: float = r.position.y + w * 0.1 - Art.cap_timeline(age).lift * w
	return yb + lw * paint().seat - lh * (1.0 - fb) - w * 0.03

## The glass's left and right edges (canvas x) for clip_x.
static func lid_clip_x(r: Rect2) -> Vector2:
	var wr := wide(r)
	var gx: Array = paint().get("glass_x", [0.0, 1.0])
	return Vector2(wr.position.x + wr.size.x * gx[0], wr.position.x + wr.size.x * gx[1])

## A landed lid's closed picture has its own cut-out (jar_closed_deco.png). Worlds without these files draw nothing.
static func img_deco(ci: CanvasItem, r: Rect2, closed: bool) -> void:
	if not Regions.cur().has("img"):
		return
	var base: String = Regions.cur().img
	var path := base + "jar_deco.png"
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	var t: Texture2D = _tex[path]
	if t == null:
		return
	r = wide(r)
	var from_row := 0.0
	var cpath := base + "jar_closed_deco.png"
	if closed:
		if not _tex.has(cpath):
			_tex[cpath] = load(cpath) if ResourceLoader.exists(cpath) else null
		var ct: Texture2D = _tex[cpath]
		if ct != null:
			var cs := r.size.x / ct.get_size().x
			var above: float = ct.get_size().y - paint().get("closed", 150)
			ci.draw_texture_rect(ct, Rect2(r.position.x, r.position.y - above * cs, r.size.x, ct.get_size().y * cs), false)
		from_row = paint().get("closed", 150)
	var ts := t.get_size()
	var s := r.size.x / ts.x
	var th: float = ts.y * paint().top
	var bh: float = ts.y * paint().bot
	var mid := r.size.y - (th + bh) * s
	if mid <= 0.0:
		_clip_region(ci, t, r, Rect2(Vector2.ZERO, t.get_size()))
		return
	if from_row < th:
		_clip_region(ci, t, Rect2(r.position + Vector2(0, from_row * s), Vector2(r.size.x, (th - from_row) * s)), Rect2(0, from_row, ts.x, th - from_row))
	_clip_region(ci, t, Rect2(r.position + Vector2(0, th * s), Vector2(r.size.x, mid)), Rect2(0, th, ts.x, ts.y - th - bh))
	_clip_region(ci, t, Rect2(Vector2(r.position.x, r.end.y - bh * s), Vector2(r.size.x, bh * s)), Rect2(0, ts.y - bh, ts.x, bh))

## Draws the world's painted jar into r. The rim and the bottom keep their shape; the middle stretches.
static func img_jar(ci: CanvasItem, r: Rect2, layer: String, mod: Color) -> void:
	r = wide(r)
	var t := tex(Regions.cur().img + layer + ".png")
	var ts := t.get_size()
	var s := r.size.x / ts.x
	var th: float = ts.y * paint().top
	var bh: float = ts.y * paint().bot
	var mid := r.size.y - (th + bh) * s
	if mid <= 0.0:
		_clip_region(ci, t, r, Rect2(Vector2.ZERO, t.get_size()), mod)
		return
	_clip_region(ci, t, Rect2(r.position, Vector2(r.size.x, th * s)), Rect2(0, 0, ts.x, th), mod)
	_clip_region(ci, t, Rect2(r.position + Vector2(0, th * s), Vector2(r.size.x, mid)), Rect2(0, th, ts.x, ts.y - th - bh), mod)
	_clip_region(ci, t, Rect2(Vector2(r.position.x, r.end.y - bh * s), Vector2(r.size.x, bh * s)), Rect2(0, ts.y - bh, ts.x, bh), mod)

## Where the flag sits on the lid picture (fractions of the lid picture).
const FLAG_AT := Rect2(0.5204, 0.0041, 0.2681, 0.2442)

## The painted lid, its bottom edge at (cx, yb), with the flag waving in the breeze (carnival)
## or the pearl catching the light (reef).

## How far above its seat the painted lid reaches (top of the flag pole), for the lock number above it.
static func img_lid_height(w: float) -> float:
	var t := tex(Regions.cur().img + "lid.png")
	var lw: float = w * paint().lid_w
	return lw * t.get_size().y / t.get_size().x - lw * paint().seat

static func img_lid(ci: CanvasItem, cx: float, yb: float, w: float, A: float) -> void:
	var base: String = Regions.cur().img
	var t := tex(base + "lid.png")
	var P := paint()
	var lw: float = w * P.lid_w   # matches the jar rim
	var lh := lw * t.get_size().y / t.get_size().x
	var lr := Rect2(cx - lw * 0.5, yb - lh + lw * P.seat, lw, lh)
	var mod := Color(1, 1, 1, A)
	# no shadow under the lid: Hatem asked for it gone (2026-12-01)
	ci.draw_texture_rect(t, lr, false, mod)
	if not P.flag:
		if not P.get("pearl", false):
			return
		# the pearl (at the top middle of the shell picture) catches the light now and then
		var gl := maxf(0.0, sin(_t() * 1.3 + cx * 0.01))
		Art.glow(ci, lr.position + Vector2(0.5, 0.17) * lr.size, lw * 0.16, Color.WHITE, 0.45 * gl * gl * A)
		return
	var f := tex(base + "flag.png")
	var fs := f.get_size()
	var fr := Rect2(lr.position + FLAG_AT.position * lr.size, FLAG_AT.size * lr.size)
	var now := _t()
	var n := 8
	for k in n:
		var u0 := float(k) / n
		var u1 := float(k + 1) / n
		var amp := fr.size.y * 0.09 * u0   # the side tied to the pole stays still
		var dy := sin(now * 5.0 - u0 * 5.0) * amp
		var sq := 1.0 - 0.05 * u0 * (1.0 + sin(now * 5.0 - u0 * 5.0 + 1.2))
		ci.draw_texture_rect_region(f, Rect2(fr.position.x + fr.size.x * u0, fr.position.y + dy + fr.size.y * (1.0 - sq) * 0.5, fr.size.x * (u1 - u0) + 0.6, fr.size.y * sq), Rect2(fs.x * u0, 0, fs.x * (u1 - u0), fs.y), mod)

## The painted background: covers W x H, balloons bob, lights twinkle, the Ferris wheel's lights chase round.
const BG_BALLOONS := [["purple", 51, 171, 93, 174], ["pink", 108, 407, 70, 84], ["red", 773, 79, 122, 214], ["yellow", 854, 173, 96, 158]]
const BG_LIGHTS := [[198, 5, 29], [745, 9, 16], [276, 9, 14], [770, 24, 40], [252, 25, 40], [710, 25, 17], [654, 44, 25], [343, 38, 17], [319, 56, 40], [702, 55, 40], [396, 52, 15], [562, 62, 27], [462, 62, 27], [406, 82, 40], [614, 82, 40], [510, 93, 40], [72, 840, 22], [74, 927, 27], [81, 1072, 20], [321, 1076, 18], [905, 1078, 17], [186, 1080, 16], [652, 1091, 18], [187, 1110, 40], [5, 1108, 24], [327, 1107, 19], [302, 1111, 23], [142, 1114, 24], [232, 1123, 40], [902, 1118, 18], [278, 1119, 17], [353, 1125, 26], [265, 1124, 15], [284, 1127, 13], [325, 1126, 13], [1010, 1135, 21], [650, 1138, 19], [381, 1142, 25], [987, 1146, 22], [632, 1148, 24], [963, 1156, 23], [412, 1156, 24], [595, 1163, 38], [918, 1161, 24], [938, 1160, 22], [443, 1166, 27], [687, 1172, 24], [479, 1174, 27], [549, 1174, 28], [514, 1177, 25], [218, 1210, 36], [709, 1182, 26], [831, 1184, 26], [741, 1192, 23], [806, 1193, 23], [760, 1195, 23], [783, 1196, 23], [622, 1211, 34], [673, 1212, 29], [889, 1217, 34], [927, 1215, 32], [950, 1209, 23], [980, 1210, 21], [863, 1212, 24], [712, 1215, 26], [836, 1214, 25], [1010, 1210, 16], [648, 1214, 23], [813, 1215, 25], [693, 1215, 23], [589, 1217, 35], [306, 1218, 23], [334, 1218, 23], [730, 1218, 23], [248, 1219, 23], [280, 1222, 30], [356, 1223, 32], [385, 1219, 22], [405, 1222, 24], [423, 1222, 23], [371, 1229, 20], [640, 1244, 29], [129, 1283, 40], [927, 1283, 40], [1006, 1304, 13], [131, 1323, 19], [923, 1324, 18], [475, 1327, 26], [355, 1329, 27], [128, 1342, 21], [927, 1345, 21], [535, 1351, 40], [186, 1357, 27], [160, 1366, 40], [287, 1357, 26], [192, 1381, 15], [80, 1399, 35], [915, 1401, 19], [132, 1418, 40], [814, 1396, 40], [978, 1407, 35], [27, 1418, 36], [922, 1436, 40], [1019, 1422, 23], [183, 1444, 22], [168, 1443, 26], [793, 1437, 14], [854, 1444, 14], [829, 1463, 17], [141, 1496, 25]]
## The Ferris wheel, drawn over the picture so it can turn: hub and rim radius in picture pixels,
## matching the wheel in the original painting. Its sprites are pre-softened like the painting and
## padded by PAD on every side; front.png (tent and bushes) goes back on top of the wheel's foot.
const WHEEL := Vector3(900, 953, 186)
const GROUND := 1258.0   # where the stand's feet rest in the picture
const PAD := 0.12
const FRONT_AT := Vector2(740, 1060)
const GONDOLAS := ["red", "blue", "green", "purple"]

static func _cover(W: float, H: float) -> Array:
	var s: float = max(W / 1024.0, H / 1536.0)
	return [s, Vector2((W - 1024.0 * s) * 0.5, (H - 1536.0 * s) * 0.5)]

static func img_sky(ci: CanvasItem, base: String, W: float, H: float) -> void:
	var c := _cover(W, H)
	ci.draw_texture_rect(tex(base + "bg.jpg"), Rect2(c[1], Vector2(1024, 1536) * c[0]), false)

static func img_live(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	if base.ends_with("/reef/"):   # by the picture folder: the map draws other worlds than the current one
		_live_reef(ci, base, W, H, t)
		return
	if base.ends_with("/pirate/"):
		_live_pirate(ci, base, W, H, t)
		return
	if base.ends_with("/beach/"):
		_live_beach(ci, base, W, H, t)
		return
	if base.ends_with("/sunpetal/"):
		_live_sun(ci, base, W, H, t)
		return
	if base.ends_with("/farm/"):
		_live_farm(ci, base, W, H, t)
		return
	if base.ends_with("/tea/"):
		_live_tea(ci, base, W, H, t)
		return
	if base.ends_with("/grove/"):
		_live_grove(ci, base, W, H, t)
		return
	if base.ends_with("/clockwork/"):
		_live_clock(ci, base, W, H, t)
		return
	if base.ends_with("/rainy/"):
		_live_rain(ci, base, W, H, t)
		return
	if RegionsPaint.live(ci, base, W, H, t):
		return
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	for k in BG_BALLOONS.size():
		var b: Array = BG_BALLOONS[k]
		var off := Vector2(sin(t * 0.7 + k * 1.9) * 4.0, sin(t * 1.1 + k * 2.3) * 7.0)
		var rot := sin(t * 0.8 + k) * 0.04
		var tx := tex(base + "balloon_%s.png" % b[0])
		var p: Vector2 = o + (Vector2(b[1], b[2]) + off) * s
		var sz: Vector2 = Vector2(b[3], b[4]) * s
		ci.draw_set_transform(p + Vector2(sz.x * 0.5, sz.y * 0.35), rot, Vector2.ONE)
		ci.draw_texture_rect(tx, Rect2(-sz.x * 0.5, -sz.y * 0.35, sz.x, sz.y), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_wheel(ci, base, o + Vector2(WHEEL.x, WHEEL.y) * s, WHEEL.z * s, (GROUND - WHEEL.y) * s, t)
	var fr := tex(base + "front.png")
	ci.draw_texture_rect(fr, Rect2(o + FRONT_AT * s, fr.get_size() * s), false)
	for k in BG_LIGHTS.size():
		var l: Array = BG_LIGHTS[k]
		var p: Vector2 = o + Vector2(l[0], l[1]) * s
		if p.x < -20 or p.x > W + 20 or p.y < -20 or p.y > H + 20:
			continue
		Art.glow(ci, p, l[2] * s * 1.6, Color("#fff0a0"), 0.25 + 0.25 * sin(t * (1.3 + (k % 5) * 0.37) + k * 2.1))

## The Ferris wheel: the stand, the turning ring, and gondolas that always hang straight down.
static func _wheel(ci: CanvasItem, base: String, c: Vector2, R: float, drop: float, t: float) -> void:
	var st := tex(base + "stand.png")
	var sh := drop / ((516.0 - 96.0) / 560.0)   # feet (row 516 of 560) on the ground
	var sw := sh * 540.0 / 560.0 * 0.8           # a little narrower, like the painting's A-frame
	# the stand's top bar sits at the hub (row 96 of 560, centered)
	_padded(ci, st, Rect2(c.x - sw * 0.4926, c.y - sh * (96.0 / 560.0), sw, sh))
	var rot := t * 0.16
	ci.draw_set_transform(c, rot, Vector2.ONE)
	_padded(ci, tex(base + "wheel.png"), Rect2(-R * 1.08, -R * 1.08, R * 2.16, R * 2.16))
	var gw := R * 0.5
	for k in 8:
		var a := rot + TAU * k / 8.0 - PI / 2.0
		var pin := c + Vector2(cos(a), sin(a)) * R * 0.9
		var sway := sin(t * 1.6 + k * 0.9) * 0.06
		ci.draw_set_transform(pin, sway, Vector2.ONE)
		_padded(ci, tex(base + "gondola_%s.png" % GONDOLAS[k % 4]), Rect2(-gw * 0.5, -gw * 0.06, gw, gw))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Draws a softened sprite whose picture fills rect r (the texture has PAD of empty margin round it).
static func _padded(ci: CanvasItem, tx: Texture2D, r: Rect2) -> void:
	ci.draw_texture_rect(tx, r.grow_individual(r.size.x * PAD, r.size.y * PAD, r.size.x * PAD, r.size.y * PAD), false)


static func _ell(c: Vector2, rx: float, ry: float, rot := 0.0, n := 24) -> PackedVector2Array:
	return Regions._ell(c, rx, ry, rot, n)

static func _a(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, c.a * a)

static func _shape(ci: CanvasItem, p: PackedVector2Array, fill: Color, line := Color(0, 0, 0, 0), w := 1.0) -> void:
	Regions._shape(ci, p, fill, line, w)

static func _closed(p: PackedVector2Array) -> PackedVector2Array:
	return Regions._closed(p)

static func _quad(p0: Vector2, p1: Vector2, p2: Vector2, out: PackedVector2Array, steps := 8) -> void:
	Art._quad(p0, p1, p2, out, steps)

static func _t() -> float:
	return Time.get_ticks_msec() / 1000.0

static func _move(pts: PackedVector2Array, off: Vector2, rot := 0.0) -> PackedVector2Array:
	var o := PackedVector2Array()
	for q in pts:
		o.append(off + q.rotated(rot))
	return o

## A cog wheel around (0, 0).
static func _gear_pts(ro: float, ri: float, teeth: int, rot: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in teeth:
		var a := rot + TAU * k / teeth
		var s := TAU / teeth
		p.append(Vector2(cos(a), sin(a)) * ri)
		p.append(Vector2(cos(a + s * 0.12), sin(a + s * 0.12)) * ro)
		p.append(Vector2(cos(a + s * 0.42), sin(a + s * 0.42)) * ro)
		p.append(Vector2(cos(a + s * 0.54), sin(a + s * 0.54)) * ri)
	return p

static func _gear(ci: CanvasItem, c: Vector2, ro: float, teeth: int, rot: float, col: Color, hole: Color) -> void:
	ci.draw_colored_polygon(_move(_gear_pts(ro, ro * 0.78, teeth, rot), c), col)
	ci.draw_circle(c, ro * 0.3, hole)

# ---------- the things to sort ----------
static func item(ci: CanvasItem, kind: String, p: Vector2, r: float, col: Color, flap: float, A: float, ph: float, now: float, awake: bool) -> bool:
	match kind:
		"balloon": _balloon(ci, p, r, col, flap, A, ph)
		"umbrella": _umbrella(ci, p, r, col, flap, A, ph)
		"gear": _gear_item(ci, p, r, col, A, ph, now, awake)
		"egg": _egg(ci, p, r, col, A, ph, now, awake)
		_:
			if RegionsPaint.ITEMS.has(kind):
				return RegionsPaint.item(ci, kind, p, r, col, flap, A, ph)
			return RegionsJourney.item(ci, kind, p, r, col, flap, A, ph)
	return true

static func _balloon(ci: CanvasItem, p: Vector2, r: float, col: Color, flap: float, A: float, ph: float) -> void:
	if art_of("carnival") != "":
		_img_balloon(ci, p, r, col, sin(flap * 0.12 + ph) * 0.12, A)
		return
	ci.draw_set_transform(p, sin(flap * 0.12 + ph) * 0.12, Vector2.ONE)
	var ol := Color(0.2, 0.08, 0.12, 0.35 * A)
	var lw: float = max(1.0, r * 0.07)
	var s := PackedVector2Array([Vector2(0, r * 0.5)])
	_quad(Vector2(0, r * 0.5), Vector2(r * 0.2, r * 0.68), Vector2(-r * 0.05, r * 0.95), s, 6)
	ci.draw_polyline(s, Color(1, 1, 1, 0.75 * A), max(1.0, r * 0.05), true)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-r * 0.1, r * 0.56), Vector2(r * 0.1, r * 0.56), Vector2(0, r * 0.44)]), _a(col.darkened(0.2), A))
	var body := PackedVector2Array()
	for k in 28:
		var a := TAU * k / 28.0
		var y := sin(a)
		var rx := r * 0.6 * (1.0 - 0.12 * maxf(0.0, y))
		body.append(Vector2(cos(a) * rx, -r * 0.12 + y * r * 0.66))
	_shape(ci, body, _a(col, A), ol, lw)
	ci.draw_colored_polygon(_ell(Vector2(-r * 0.22, -r * 0.4), r * 0.13, r * 0.22, 0.4, 12), Color(1, 1, 1, 0.55 * A))
	ci.draw_circle(Vector2(-r * 0.1, -r * 0.62), r * 0.05, Color(1, 1, 1, 0.7 * A))

## The painted white balloon (item.png, 160 x 325, body centered at 80, 88), tinted to the item color.
## The string is cut short so it does not run into the balloon below.
static func _img_balloon(ci: CanvasItem, p: Vector2, r: float, col: Color, rot: float, A: float, string := 250.0) -> void:
	var k := r * 1.3 / 160.0
	ci.draw_set_transform(p + Vector2(0, -r * 0.12), rot, Vector2.ONE)
	ci.draw_texture_rect_region(tex(art_of("carnival") + "item.png"), Rect2(Vector2(-80, -88) * k, Vector2(160, string) * k), Rect2(0, 0, 160, string), Color(col.r, col.g, col.b, A))
	# a little of the white shine back on top of the tint
	ci.draw_colored_polygon(_ell(Vector2(-r * 0.24, -r * 0.36), r * 0.09, r * 0.17, 0.45, 12), Color(1, 1, 1, 0.5 * A))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The painted bunny helper. Four poses (pose_1..4, 263 x 326 each, same framing): 1 kicking and
## 2 waving while holding the balloon string (its top at about 222, 1), 3 a landing squat, 4 cheering.
## The board sets helper_t (seconds since the helpers set off) so the bunny can follow the story:
## fly in kicking, land with a bounce, wave and kick while mending, cheer, then wave goodbye.
static var helper_t := -1.0
const FLY := [0.8, 1.3, 0.8]   # the board's FLY_IN, MEND, FLY_OUT

static func _img_bunny(ci: CanvasItem, p: Vector2, r: float, flap: float, left: bool) -> void:
	var base: String = Regions.cur().img
	var t := helper_t if helper_t >= 0.0 else _t()
	var pose := 1
	var hold := true      # holding the balloon string
	var sq := 1.0 + sin(flap * 0.18) * 0.035
	var lift := 0.0
	var m0: float = FLY[0]
	var m1: float = FLY[0] + FLY[1]
	if helper_t < 0.0:
		pose = 1 + int(t / 0.3) % 2
	elif t < m0:
		pose = 1
	elif t < m0 + 0.3:   # landing: a squat that springs back
		pose = 3
		hold = false
		var u := (t - m0) / 0.3
		sq = 0.86 + 0.14 * u
	elif t < m1 - 0.45:
		pose = 1 + int((t - m0) / 0.22) % 2
	elif t < m1:          # cheering, with a little hop
		pose = 4
		hold = false
		lift = absf(sin((t - m1 + 0.45) / 0.45 * PI * 2.0)) * r * 0.25
	else:
		pose = 2
	var k := r * 2.4 / 326.0
	var bob := sin(flap * 0.09) * r * 0.08 - lift
	var pivot := p + Vector2((222.0 - 131.5) * k, (1.0 - 163.0) * k + bob)   # the string's top, in pose 1 and 2
	Art.glow(ci, p, r * 3.0, Color("#ffe9a8"), 0.35)
	var bc := pivot + Vector2(r * 0.05, -r * 1.57)   # the balloon's string end meets the paws
	if not hold:
		bc += Vector2(sin(t * 3.0) * r * 0.1, -r * 0.2)   # let go for a moment: it bobs just above
	_img_balloon(ci, bc, r * 0.95, Color("#ff4d5a"), 0.0, 1.0, 325.0)
	var fr := tex(base + "pose_%d.png" % pose)
	if hold:
		var swing := sin(flap * 0.07) * 0.2 + (0.12 if left else -0.12)
		ci.draw_set_transform(pivot, swing, Vector2(1.0 / sq, sq))
		ci.draw_texture_rect(fr, Rect2(Vector2(-222.0, -1.0) * k, Vector2(263, 326) * k), false)
	else:   # standing poses squash from the feet
		var feet := p + Vector2(0, 163.0 * k + bob)
		ci.draw_set_transform(feet, 0.0, Vector2(1.0 / sq, sq))
		ci.draw_texture_rect(fr, Rect2(Vector2(-131.5, -326.0) * k, Vector2(263, 326) * k), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The painted satin ribbon (ribbon_front.png, white), cut from ChatGPT's picture of this same jar
## with the ribbon tied on, so it sits exactly where it was painted. Tinted to the jar's color c.
## In the 1254 px source picture the jar spans x 274..979 from y 10, and the ribbon's box starts at
## (375, 123); the game's jar art is that jar scaled to 320 wide.
static func img_ribbon(ci: CanvasItem, r: Rect2, c: Color, _back := false) -> void:
	r = wide(r)
	var k := r.size.x / 320.0
	var at: Rect2 = paint().ribbon
	ci.draw_texture_rect(tex(Regions.cur().img + "ribbon_front.png"), Rect2(r.position + at.position * k, at.size * k), false, c)

static func _umbrella(ci: CanvasItem, p: Vector2, r: float, col: Color, flap: float, A: float, ph: float) -> void:
	if art_of("rainy") != "":   # Hatem's painted umbrella, tinted; it rocks a little
		img_thing(ci, art_of("rainy"), p, r, col, A, ITEM_SZ.rainy, -0.1 + sin(flap * 0.1 + ph) * 0.06)
		return
	ci.draw_set_transform(p, -0.18 + sin(flap * 0.1 + ph) * 0.08, Vector2.ONE)
	var ol := Color(0.08, 0.1, 0.2, 0.4 * A)
	var lw: float = max(1.0, r * 0.07)
	var cy := r * 0.18
	var R := r * 0.98
	var hc := Color(0.24, 0.17, 0.12, A)
	ci.draw_line(Vector2(0, cy - r * 0.05), Vector2(0, r * 0.72), hc, max(1.5, r * 0.11), true)
	ci.draw_polyline(Regions._arc(Vector2(r * 0.13, r * 0.72), r * 0.13, r * 0.13, 0.0, PI, 8), hc, max(1.5, r * 0.11), true)
	var can := Regions._arc(Vector2(0, cy), R, r * 0.82, PI, TAU, 22)
	can.remove_at(can.size() - 1)
	for k in 4:
		var x0 := R - k * R * 0.5
		var x1 := x0 - R * 0.5
		var seg := PackedVector2Array([Vector2(x0, cy)])
		_quad(Vector2(x0, cy), Vector2((x0 + x1) * 0.5, cy - r * 0.2), Vector2(x1, cy), seg, 5)
		seg.remove_at(0)
		if k == 3:
			seg.remove_at(seg.size() - 1)
		can.append_array(seg)
	_shape(ci, can, _a(col, A), ol, lw)
	for k in [-0.5, 0.0, 0.5]:
		ci.draw_line(Vector2(0, cy - r * 0.82), Vector2(k * R, cy - r * 0.12), _a(col.darkened(0.3), A), max(1.0, r * 0.06), true)
	ci.draw_colored_polygon(_ell(Vector2(-r * 0.42, cy - r * 0.48), r * 0.18, r * 0.09, -0.7, 10), Color(1, 1, 1, 0.5 * A))
	ci.draw_line(Vector2(0, cy - r * 0.82), Vector2(0, cy - r * 1.0), hc, max(1.0, r * 0.08), true)

static func _gear_item(ci: CanvasItem, p: Vector2, r: float, col: Color, A: float, ph: float, now: float, awake: bool) -> void:
	var rot := ph * 0.7 + (now * 0.8 if awake else 0.0)
	if art_of("clockwork") != "":   # Hatem's painted gear, tinted; it slowly turns while its jar is open
		img_thing(ci, art_of("clockwork"), p, r, col, A, ITEM_SZ.clockwork, rot * 0.5)
		return
	var pts := _move(_gear_pts(r * 0.82, r * 0.64, 8, rot), p)
	ci.draw_colored_polygon(pts, _a(col, A))
	ci.draw_polyline(_closed(pts), Color(0.1, 0.07, 0.04, 0.4 * A), max(1.0, r * 0.06), true)
	ci.draw_arc(p, r * 0.46, 0, TAU, 20, _a(col.darkened(0.22), A), max(1.0, r * 0.1), true)
	ci.draw_arc(p, r * 0.52, PI * 1.05, PI * 1.55, 10, Color(1, 1, 1, 0.55 * A), max(1.0, r * 0.08), true)
	ci.draw_circle(p, r * 0.2, Color(0.12, 0.1, 0.08, 0.55 * A))
	ci.draw_circle(p, r * 0.1, _a(col.lightened(0.4), A))

static func _egg(ci: CanvasItem, p: Vector2, r: float, col: Color, A: float, ph: float, now: float, awake: bool) -> void:
	if awake:
		Art.glow(ci, p, r * 2.2, col, (0.25 + 0.08 * sin(now * 2.5 + ph)) * A)
	ci.draw_set_transform(p, sin(now * 1.3 + ph) * 0.06 if awake else 0.0, Vector2.ONE)
	var body := PackedVector2Array()
	for k in 28:
		var a := TAU * k / 28.0
		var y := sin(a)
		body.append(Vector2(cos(a) * r * 0.58 * (1.0 + 0.12 * y), r * 0.08 + y * r * 0.74))
	_shape(ci, body, _a(col, A), Color(0.12, 0.04, 0.02, 0.4 * A), max(1.0, r * 0.06))
	var sp := _a(col.darkened(0.3), A)
	for d in [Vector3(-0.25, -0.25, 0.12), Vector3(0.22, -0.05, 0.1), Vector3(-0.12, 0.35, 0.09), Vector3(0.28, 0.42, 0.07), Vector3(0.05, -0.5, 0.07)]:
		ci.draw_circle(Vector2(d.x, d.y) * r, d.z * r, sp)
	ci.draw_colored_polygon(_ell(Vector2(-r * 0.24, -r * 0.3), r * 0.1, r * 0.2, 0.3, 12), Color(1, 1, 1, 0.5 * A))

# ---------- jars ----------
const COPPER := [[0.0, Color("#7a3a18")], [0.45, Color("#f6b27a")], [1.0, Color("#83401c")]]
const STONE := [[0.0, Color("#2a1a1c")], [0.5, Color("#5a4044")], [1.0, Color("#241618")]]

## Behind the things inside.
static func back(ci: CanvasItem, r: Rect2, deco: String, jar: PackedVector2Array) -> void:
	if RegionsJourney.DECOS.has(deco):
		RegionsJourney.back(ci, r, deco, jar)
		return
	var x := r.position.x
	var w := r.size.x
	var top := r.position.y
	var bot := r.end.y
	var t := _t()
	var ph := x * 0.05
	match deco:
		"bulbs":
			if not Regions.cur().has("img"):
				ci.draw_colored_polygon(jar, Color(1, 0.93, 0.6, 0.08))
		"rain":
			Regions._grad_poly(ci, jar, [[0.0, Color(0.55, 0.7, 0.9, 0.0)], [1.0, Color(0.45, 0.62, 0.86, 0.22)]], top, bot)
		"copper":
			Regions._grad_poly(ci, jar, [[0.0, Color(0.2, 0.6, 0.6, 0.06)], [1.0, Color(0.2, 0.6, 0.6, 0.24)]], top, bot)
		"lava":
			Regions._grad_poly(ci, jar, [[0.0, Color(1, 0.4, 0.1, 0.0)], [0.6, Color(1, 0.35, 0.08, 0.06)], [1.0, Color(1, 0.45, 0.1, 0.38 + 0.06 * sin(t * 2.0 + ph))]], top, bot)
			for k in 4:
				var u := fmod(t * 0.25 + k * 0.29 + ph * 0.1, 1.0)
				var yy := bot - w * 0.1 - u * (r.size.y * 0.7)
				var xx := x + w * (0.2 + 0.6 * fmod(k * 0.41 + ph * 0.17, 1.0)) + sin(t * 2.0 + k) * w * 0.04
				ci.draw_circle(Vector2(xx, yy), w * 0.02, Color(1, 0.7, 0.3, 0.8 * (1.0 - u)))

## In front of the things inside.
static func deco(ci: CanvasItem, r: Rect2, deco: String, corked: bool) -> void:
	if RegionsJourney.DECOS.has(deco):
		RegionsJourney.deco(ci, r, deco, corked)
		return
	var x := r.position.x
	var w := r.size.x
	var top := r.position.y
	var bot := r.end.y
	var t := _t()
	var ph := x * 0.05
	var thin: float = max(1.0, w * 0.025)
	match deco:
		"bulbs":   # a red and white striped collar with blinking marquee bulbs, and a gold foot
			if Regions.cur().has("img"):
				return   # the painted jar has its own rim
			var rim := Rect2(x + w * 0.08, top - w * 0.03, w * 0.84, w * 0.13)
			var rp := Regions._rr(rim, w * 0.05)
			ci.draw_colored_polygon(rp, Color("#e8323e"))
			for k in 4:
				var sx := rim.position.x + rim.size.x * (0.08 + k * 0.25)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(sx, rim.position.y + 1), Vector2(sx + rim.size.x * 0.1, rim.position.y + 1), Vector2(sx + rim.size.x * 0.1, rim.end.y - 1), Vector2(sx, rim.end.y - 1)]), Color(1, 1, 1, 0.9))
			ci.draw_polyline(_closed(rp), Color(0.45, 0.06, 0.1, 0.6), thin, true)
			for k in 6:
				var on := (int(t * 3.0) + k) % 2 == 0
				var bc := Vector2(x + w * (0.1 + k * 0.16), top + w * 0.17)
				if on:
					Art.glow(ci, bc, w * 0.16, Color("#ffd84a"), 0.6)
				ci.draw_circle(bc, w * 0.05, Color("#fff4b0") if on else Color("#d9b25a"))
				ci.draw_circle(bc + Vector2(-w * 0.015, -w * 0.015), w * 0.015, Color(1, 1, 1, 0.8))
			var foot := Rect2(x + w * 0.12, bot - w * 0.05, w * 0.76, w * 0.11)
			Regions._bar(ci, foot, w * 0.05, Regions.BRASS, Color(0.4, 0.25, 0.05, 0.6), max(1.0, w * 0.02))
			var fl := Vector2(x + w * 0.9, top + w * 0.2)
			ci.draw_line(fl, fl + Vector2(0, w * 0.35), Color("#7a5a2a"), max(1.0, w * 0.025), true)
			var wave := sin(t * 4.0 + ph) * w * 0.03
			ci.draw_colored_polygon(PackedVector2Array([fl, fl + Vector2(w * 0.2, w * 0.05 + wave), fl + Vector2(0, w * 0.12)]), Color("#3a8bff"))
		"rain":   # a slate band with a little cloud label, and raindrops running down the glass
			var band := Rect2(x + w * 0.04, top - w * 0.02, w * 0.92, w * 0.13)
			var bp := Regions._rr(band, w * 0.04)
			Regions._grad_poly(ci, bp, [[0.0, Color("#ffd23a")], [1.0, Color("#e8a21a")]], band.position.y, band.end.y)
			ci.draw_polyline(_closed(bp), Color(0.45, 0.3, 0.05, 0.6), thin, true)
			for k in 4:
				ci.draw_circle(Vector2(x + w * (0.2 + k * 0.2), top + w * 0.045), w * 0.022, Color("#8a5a10"))
			var cc := Vector2(x + w * 0.5, bot - w * 0.24)
			for d in [Vector3(-0.08, 0.01, 0.06), Vector3(0.0, -0.03, 0.085), Vector3(0.09, 0.01, 0.06)]:
				ci.draw_circle(cc + Vector2(d.x, d.y) * w, d.z * w, Color(1, 1, 1, 0.55))
			for k in 3:
				var u := fmod(t * (0.12 + k * 0.03) + k * 0.37 + ph * 0.07, 1.0)
				var dx := x + w * (0.18 + 0.64 * fmod(k * 0.53 + ph * 0.11, 1.0))
				var dy := top + w * 0.2 + u * (r.size.y - w * 0.4)
				ci.draw_line(Vector2(dx, dy - w * 0.12), Vector2(dx, dy), Color(1, 1, 1, 0.18), max(1.0, w * 0.02), true)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(dx, dy - w * 0.06), Vector2(dx + w * 0.03, dy + w * 0.01), Vector2(dx, dy + w * 0.04), Vector2(dx - w * 0.03, dy + w * 0.01)]), Color(0.9, 0.96, 1.0, 0.6))
			ci.draw_colored_polygon(_ell(Vector2(x + w * 0.5, bot + w * 0.04), w * 0.62, w * 0.07), Color(0.5, 0.7, 0.95, 0.22))
		"copper":   # copper bands with rivets, a pressure gauge and a turning cog
			Regions._bar(ci, Rect2(x - w * 0.03, top - w * 0.03, w * 1.06, w * 0.12), w * 0.04, COPPER, Color(0.3, 0.12, 0.04, 0.6), max(1.0, w * 0.02))
			Regions._bar(ci, Rect2(x + w * 0.02, bot - w * 0.08, w * 0.96, w * 0.12), w * 0.04, COPPER, Color(0.3, 0.12, 0.04, 0.6), max(1.0, w * 0.02))
			for k in [0.12, 0.5, 0.88]:
				ci.draw_circle(Vector2(x + w * k, top + w * 0.03), w * 0.02, Color("#4a2410"))
				ci.draw_circle(Vector2(x + w * k, bot - w * 0.02), w * 0.02, Color("#4a2410"))
			var gc := Vector2(x + w * 0.98, top + w * 0.32)
			ci.draw_circle(gc, w * 0.14, Color("#c06a34"))
			ci.draw_circle(gc, w * 0.11, Color("#fff4e0"))
			var na := -2.2 + 0.9 * sin(t * 1.3 + ph) + 0.1 * sin(t * 9.0 + ph)
			ci.draw_line(gc, gc + Vector2(cos(na), sin(na)) * w * 0.09, Color("#c8281e"), max(1.0, w * 0.025), true)
			ci.draw_circle(gc, w * 0.02, Color("#3a2010"))
			_gear(ci, Vector2(x + w * 0.04, bot - w * 0.18), w * 0.13, 7, t * 0.9 + ph, Color("#d08a4a"), Color("#5a2c10"))
		"lava":   # a dark stone collar and foot with glowing cracks
			var rim := Rect2(x + w * 0.04, top - w * 0.04, w * 0.92, w * 0.15)
			var rp := Regions._rr(rim, w * 0.05)
			Regions._grad_poly(ci, rp, STONE, rim.position.x, rim.end.x, false)
			ci.draw_polyline(_closed(rp), Color(0.1, 0.04, 0.04, 0.7), thin, true)
			var glow := 0.6 + 0.4 * sin(t * 2.2 + ph)
			var crack := Color(1, 0.55 + 0.15 * glow, 0.15, 0.9)
			ci.draw_polyline(PackedVector2Array([Vector2(x + w * 0.2, rim.position.y + w * 0.02), Vector2(x + w * 0.27, top + w * 0.04), Vector2(x + w * 0.23, rim.end.y - w * 0.01)]), crack, max(1.0, w * 0.025), true)
			ci.draw_polyline(PackedVector2Array([Vector2(x + w * 0.66, rim.position.y + w * 0.01), Vector2(x + w * 0.62, top + w * 0.05), Vector2(x + w * 0.7, rim.end.y - w * 0.01)]), crack, max(1.0, w * 0.025), true)
			Art.glow(ci, Vector2(x + w * 0.45, top + w * 0.04), w * 0.4, Color("#ff6a1a"), 0.18 * glow)
			var foot := Rect2(x + w * 0.02, bot - w * 0.07, w * 0.96, w * 0.13)
			var fp := Regions._rr(foot, w * 0.05)
			Regions._grad_poly(ci, fp, STONE, foot.position.x, foot.end.x, false)
			ci.draw_polyline(PackedVector2Array([Vector2(x + w * 0.35, foot.position.y + 1), Vector2(x + w * 0.42, bot), Vector2(x + w * 0.38, foot.end.y - 1)]), crack, max(1.0, w * 0.025), true)
			Art.glow(ci, Vector2(x + w * 0.5, bot + w * 0.06), w * 0.5, Color("#ff6a1a"), 0.25 * glow)

# ---------- shelves ----------
## The painted shelf (shelf.png, 1100 x 158): the ends with the brackets keep their shape and the
## middle repeats one red + cream scallop pair (x 230 to 403), so the stars never stretch.
static func img_shelf(ci: CanvasItem, x: float, y: float, w: float, h: float) -> void:
	var base: String = Regions.cur().img
	if Regions.cur().name == "reef":
		_shelf_reef(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "pirate":
		_shelf_pirate(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "beach":
		_shelf_beach(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "sunpetal":
		_shelf_sun(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "grove":
		_shelf_grove(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "clockwork":
		_shelf_clock(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "rainy":
		_shelf_rain(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "farm":
		_shelf_farm(ci, base, x, y, w, h)
		return
	if Regions.cur().name == "tea":
		_shelf_tea(ci, base, x, y, w, h)
		return
	if RegionsPaint.NAMES.has(Regions.cur().name):
		RegionsPaint.shelf(ci, Regions.cur().name, x, y, w, h)
		return
	var k := h * 1.8 / 158.0
	var top := y - 14.0 * k   # the plank's top face is where the jars stand
	var sd := tex(base + "shadow.png")
	var sw := w * 0.96
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 120.0 * k, sw, sw * sd.get_size().y / sd.get_size().x * 0.6), false, Color(1, 1, 1, 0.75))
	var t := tex(base + "shelf.png")
	var L := 230.0
	var R0 := 770.0
	var U0 := 230.0
	var U1 := 403.0
	var hh := 158.0 * k
	var mid := w - (L + 1100.0 - R0) * k
	if mid < (U1 - U0) * k * 0.5:   # too short for the pattern: squeeze the whole picture
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, L * k, hh), Rect2(0, 0, L, 158))
	var n := maxi(1, int(round(mid / ((U1 - U0) * k))))
	var tw := mid / n
	var PL := 59.0   # rows above this are the wooden plank: stretched in one piece so the grain has no seams
	ci.draw_texture_rect_region(t, Rect2(x + L * k, top, mid, PL * k), Rect2(U0, 0, R0 - U0, PL))
	for i in n:   # the scalloped skirt below it repeats
		ci.draw_texture_rect_region(t, Rect2(x + L * k + tw * i - 0.5, top + PL * k, tw + 1.0, hh - PL * k), Rect2(U0, PL, U1 - U0, 158.0 - PL))
	ci.draw_texture_rect_region(t, Rect2(x + L * k + mid, top, (1100.0 - R0) * k, hh), Rect2(R0, 0, 1100.0 - R0, 158))

static func shelf(ci: CanvasItem, name: String, x: float, y: float, w: float, h: float, rng: RandomNumberGenerator) -> void:
	if RegionsJourney.NAMES.has(name):
		RegionsJourney.shelf(ci, name, x, y, w, h, rng)
		return
	match name:
		"carnival":   # a wooden stage with a scalloped red skirt and little bulbs
			var top := Regions._rr(Rect2(x, y + 1, w, h * 0.45), 2)
			Regions._grad_poly(ci, top, [[0.0, Color("#e0a868")], [1.0, Color("#9a6434")]], y, y + h * 0.45)
			var sk := PackedVector2Array([Vector2(x + 2, y + h * 0.45)])
			var n := maxi(4, int(w / 22.0))
			for k in n:
				var x0 := x + 2 + (w - 4) * k / n
				var x1 := x + 2 + (w - 4) * (k + 1) / n
				_quad(Vector2(x0, y + h * 0.45), Vector2((x0 + x1) * 0.5, y + h * 1.25), Vector2(x1, y + h * 0.45), sk, 6)
			ci.draw_colored_polygon(sk, Color("#d92b3a"))
			for k in n:
				var cx := x + 2 + (w - 4) * (k + 0.5) / n
				ci.draw_circle(Vector2(cx, y + h * 0.75), 1.6, Color("#ffe27a"))
			ci.draw_rect(Rect2(x + 2, y, w - 4, 1.5), Color(1, 0.95, 0.8, 0.8))
		"rainy":   # a slate roof ledge with a gutter and drips
			var p := PackedVector2Array([Vector2(x, y + 1), Vector2(x + w, y + 1), Vector2(x + w - 4, y + h), Vector2(x + 4, y + h)])
			Regions._grad_poly(ci, p, [[0.0, Color("#5e7088")], [1.0, Color("#38465a")]], y, y + h)
			var xx := x + 6
			var row := 0
			while xx < x + w - 4:
				ci.draw_line(Vector2(xx, y + 2), Vector2(xx, y + h - 1), Color(0.15, 0.2, 0.28, 0.5), 1.0)
				xx += 10.0
				row += 1
			ci.draw_line(Vector2(x + 2, y + h * 0.5), Vector2(x + w - 2, y + h * 0.5), Color(0.15, 0.2, 0.28, 0.45), 1.0)
			var g := Regions._rr(Rect2(x - 2, y + h - 1, w + 4, 4), 2)
			ci.draw_colored_polygon(g, Color("#9fb0c4"))
			for k in int(w / 50):   # (shelves are painted once, so the drips hang still)
				var dx := x + 20 + k * 50 + rng.randf() * 10
				var u := 0.15 + 0.5 * fmod(k * 0.37, 1.0)
				ci.draw_circle(Vector2(dx, y + h + 4 + u * 14), 1.4, Color(0.75, 0.88, 1.0, 0.8 * (1.0 - u)))
			ci.draw_rect(Rect2(x + 2, y, w - 4, 1.5), Color(0.85, 0.92, 1.0, 0.5))
		"clockwork":   # a copper pipe with rivets and a cog at each end
			Regions._grad_poly(ci, Regions._rr(Rect2(x, y + 1, w, h * 0.8), h * 0.4), [[0.0, Color("#f6b27a")], [0.5, Color("#c06a34")], [1.0, Color("#6a3014")]], y, y + h * 0.8)
			for k in int(w / 18):
				ci.draw_circle(Vector2(x + 9 + k * 18, y + h * 0.42), 1.3, Color("#4a2410"))
			for ex in [x + 4.0, x + w - 4.0]:
				_gear(ci, Vector2(ex, y + h * 0.4), h * 0.75, 8, ex * 0.1, Color("#b9763e"), Color("#3a1c0a"))
			ci.draw_rect(Rect2(x + 4, y + 2, w - 8, 1.5), Color(1, 0.9, 0.75, 0.7))
		"volcano":   # a basalt ledge with glowing lava cracks
			var p := PackedVector2Array([Vector2(x, y + h * 0.2)])
			var xx := x
			while xx <= x + w:
				p.append(Vector2(xx, y + sin(xx * 0.17) * 1.0))
				xx += 7.0
			p.append(Vector2(x + w, y + h * 0.4))
			xx = x + w
			while xx >= x:
				p.append(Vector2(xx, y + h + absf(sin(xx * 0.11)) * h * 0.5))
				xx -= 8.0
			Regions._grad_poly(ci, p, [[0.0, Color("#5a3c40")], [1.0, Color("#1e1214")]], y, y + h * 1.4)
			for k in int(w / 45):
				var cx := x + 12 + rng.randf() * (w - 24)
				var c := PackedVector2Array([Vector2(cx, y + h * 0.2), Vector2(cx + 4, y + h * 0.55), Vector2(cx - 1, y + h * 0.8), Vector2(cx + 3, y + h * 1.1)])
				ci.draw_polyline(c, Color(1, 0.55, 0.15, 0.85), 1.4, true)
				Art.glow(ci, Vector2(cx + 2, y + h * 0.6), 9, Color("#ff6a1a"), 0.35)
			ci.draw_rect(Rect2(x + 2, y, w - 4, 1.5), Color(1, 0.6, 0.4, 0.35))

# ---------- lids ----------
static func cap_shape(ci: CanvasItem, kind: String, cx: float, yb: float, w: float, turn: float, A: float) -> void:
	if RegionsJourney.CAPS.has(kind):
		RegionsJourney.cap_shape(ci, kind, cx, yb, w, A)
		return
	var ol: float = max(1.0, w * 0.022)
	var t := _t()
	if (kind in ["tent", "clock", "roof"] or RegionsPaint.CAPS.has(kind)) and Regions.cur().has("img"):
		img_lid(ci, cx, yb, w, A)
		if kind == "clock":
			_lid_bell(ci, cx, yb, w, A)
		return
	match kind:
		"tent":   # a striped circus tent with a waving flag
			var bh := w * 0.09
			var top := yb - bh
			Regions._grad_poly(ci, Regions._rr(Rect2(cx - w * 0.48, top, w * 0.96, bh), w * 0.03), Regions._fade(Regions.BRASS, A), cx - w * 0.48, cx + w * 0.48, false)
			var apex := Vector2(cx, top - w * 0.36)
			var base_l := cx - w * 0.46
			var n := 6
			for k in n:
				var x0 := base_l + w * 0.92 * k / n
				var x1 := base_l + w * 0.92 * (k + 1) / n
				var c := Color("#e8323e") if k % 2 == 0 else Color("#fff6ee")
				ci.draw_colored_polygon(PackedVector2Array([apex, Vector2(x0, top), Vector2(x1, top)]), _a(c, A))
			ci.draw_polyline(PackedVector2Array([Vector2(base_l, top), apex, Vector2(base_l + w * 0.92, top)]), Color(0.45, 0.06, 0.1, 0.7 * A), ol, true)
			var val := PackedVector2Array([Vector2(base_l, top)])
			for k in n:
				var x0 := base_l + w * 0.92 * k / n
				var x1 := base_l + w * 0.92 * (k + 1) / n
				_quad(Vector2(x0, top), Vector2((x0 + x1) * 0.5, top + w * 0.1), Vector2(x1, top), val, 5)
			ci.draw_colored_polygon(val, _a(Color("#2a6bd8"), A))
			ci.draw_line(apex, apex + Vector2(0, -w * 0.16), _a(Color("#7a5a2a"), A), max(1.0, w * 0.025), true)
			var fw := sin(t * 5.0) * w * 0.03
			var fp := apex + Vector2(0, -w * 0.16)
			ci.draw_colored_polygon(PackedVector2Array([fp, fp + Vector2(w * 0.17, w * 0.04 + fw), fp + Vector2(0, w * 0.09)]), _a(Color("#ffd23a"), A))
			ci.draw_circle(apex + Vector2(0, -w * 0.17), w * 0.025, _a(Color("#ffd23a"), A))
		"roof":   # a little tiled roof with a chimney
			var bh := w * 0.08
			var top := yb - bh
			ci.draw_colored_polygon(Regions._rr(Rect2(cx - w * 0.48, top, w * 0.96, bh), w * 0.03), _a(Color("#e9e1d2"), A))
			var ridge := top - w * 0.3
			ci.draw_colored_polygon(PackedVector2Array([Vector2(cx + w * 0.2, top - w * 0.12), Vector2(cx + w * 0.2, ridge - w * 0.08), Vector2(cx + w * 0.32, ridge - w * 0.08), Vector2(cx + w * 0.32, top - w * 0.05)]), _a(Color("#8a4a36"), A))
			ci.draw_rect(Rect2(cx + w * 0.18, ridge - w * 0.11, w * 0.16, w * 0.04), _a(Color("#6a3424"), A))
			var roof := PackedVector2Array([Vector2(cx - w * 0.54, top + w * 0.01), Vector2(cx - w * 0.12, ridge), Vector2(cx + w * 0.12, ridge), Vector2(cx + w * 0.54, top + w * 0.01)])
			Regions._grad_poly(ci, roof, [[0.0, _a(Color("#e0704e"), A)], [1.0, _a(Color("#a8432c"), A)]], ridge, top)
			for k in 3:
				var yy := ridge + (top - ridge) * (k + 1) / 4.0
				var hw := w * 0.12 + (w * 0.42) * (k + 1) / 4.0
				ci.draw_line(Vector2(cx - hw, yy), Vector2(cx + hw, yy), Color(0.4, 0.12, 0.06, 0.45 * A), max(1.0, w * 0.018), true)
			ci.draw_polyline(_closed(roof), Color(0.35, 0.1, 0.05, 0.7 * A), ol, true)
			ci.draw_colored_polygon(Regions._rr(Rect2(cx - w * 0.09, top - w * 0.15, w * 0.12, w * 0.1), w * 0.02), _a(Color("#ffd86a"), A))
			var u := fmod(t * 0.5, 1.0)
			ci.draw_circle(Vector2(cx + w * (0.26 + u * 0.08), ridge - w * (0.14 + u * 0.2)), w * (0.04 + u * 0.04), Color(0.92, 0.94, 1.0, 0.6 * (1.0 - u) * A))
		"clock":   # a round clock face on a copper band, with turning hands
			var bh := w * 0.1
			var top := yb - bh
			Regions._grad_poly(ci, Regions._rr(Rect2(cx - w * 0.5, top, w, bh), w * 0.03), Regions._fade(COPPER, A), cx - w * 0.5, cx + w * 0.5, false)
			for k in 6:
				var a2 := turn + k * 1.047
				if sin(a2) > 0.0:
					ci.draw_circle(Vector2(cx + cos(a2) * w * 0.44, top + bh / 2), w * 0.02, _a(Color("#4a2410"), A))
			var c := Vector2(cx, top - w * 0.2)
			var R := w * 0.24
			for sx in [-1.0, 1.0]:
				ci.draw_circle(c + Vector2(sx * R * 0.72, -R * 0.82), w * 0.06, _a(Color("#d08a4a"), A))
			ci.draw_circle(c, R, _a(Color("#c06a34"), A))
			ci.draw_circle(c, R * 0.82, _a(Color("#fff6e4"), A))
			for k in 12:
				var a := TAU * k / 12.0
				ci.draw_line(c + Vector2(cos(a), sin(a)) * R * 0.66, c + Vector2(cos(a), sin(a)) * R * (0.76 if k % 3 else 0.6), Color(0.25, 0.15, 0.08, 0.8 * A), max(1.0, w * 0.015), true)
			var ha := t * 0.5 + turn
			ci.draw_line(c, c + Vector2(cos(ha * 12.0), sin(ha * 12.0)) * R * 0.62, _a(Color("#2a1a10"), A), max(1.0, w * 0.022), true)
			ci.draw_line(c, c + Vector2(cos(ha), sin(ha)) * R * 0.42, _a(Color("#2a1a10"), A), max(1.2, w * 0.032), true)
			ci.draw_circle(c, w * 0.025, _a(Color("#c8281e"), A))
			ci.draw_arc(c, R, 0, TAU, 28, Color(0.3, 0.12, 0.04, 0.7 * A), ol, true)
		"rock":   # a rough lava rock with glowing cracks and a little flame
			var p := PackedVector2Array([Vector2(cx - w * 0.5, yb), Vector2(cx - w * 0.47, yb - w * 0.14), Vector2(cx - w * 0.3, yb - w * 0.26), Vector2(cx - w * 0.08, yb - w * 0.3), Vector2(cx + w * 0.15, yb - w * 0.28), Vector2(cx + w * 0.38, yb - w * 0.22), Vector2(cx + w * 0.5, yb - w * 0.1), Vector2(cx + w * 0.48, yb)])
			Regions._grad_poly(ci, p, Regions._fade(STONE, A), cx - w * 0.5, cx + w * 0.5, false)
			ci.draw_polyline(_closed(p), Color(0.08, 0.03, 0.03, 0.8 * A), ol, true)
			var g := 0.6 + 0.4 * sin(t * 2.4)
			var crack := Color(1, 0.6, 0.15, 0.9 * A)
			ci.draw_polyline(PackedVector2Array([Vector2(cx - w * 0.3, yb - w * 0.02), Vector2(cx - w * 0.22, yb - w * 0.12), Vector2(cx - w * 0.26, yb - w * 0.22)]), crack, max(1.0, w * 0.025), true)
			ci.draw_polyline(PackedVector2Array([Vector2(cx + w * 0.22, yb - w * 0.02), Vector2(cx + w * 0.16, yb - w * 0.13), Vector2(cx + w * 0.25, yb - w * 0.22)]), crack, max(1.0, w * 0.025), true)
			var fc := Vector2(cx - w * 0.02, yb - w * 0.3)
			Art.glow(ci, fc, w * 0.35, Color("#ff7a2a"), 0.4 * g * A)
			var fl := PackedVector2Array([fc + Vector2(-w * 0.08, 0)])
			_quad(fl[0], fc + Vector2(-w * 0.08, -w * 0.12), fc + Vector2(sin(t * 6.0) * w * 0.03, -w * (0.2 + 0.03 * g)), fl, 6)
			_quad(fl[fl.size() - 1], fc + Vector2(w * 0.08, -w * 0.12), fc + Vector2(w * 0.08, 0), fl, 6)
			ci.draw_colored_polygon(fl, _a(Color("#ff8a2a"), A))
			ci.draw_colored_polygon(_ell(fc + Vector2(0, -w * 0.05), w * 0.04, w * 0.06), _a(Color("#ffe27a"), A))

# ---------- sparks ----------
static func particle(ci: CanvasItem, kind: String, p: Vector2, col: Color, s: float, a: float, rot: float) -> void:
	if RegionsPaint.CAPS.has(kind):
		RegionsPaint.particle(ci, kind, p, col, s, a, rot)
		return
	if RegionsJourney.CAPS.has(kind):
		RegionsJourney.particle(ci, kind, p, col, s, a, rot)
		return
	match kind:
		"tent":
			ci.draw_colored_polygon(_move(PackedVector2Array([Vector2(-s, -s * 0.45), Vector2(s, -s * 0.45), Vector2(s, s * 0.45), Vector2(-s, s * 0.45)]), p, rot), Color(col, a))
		"roof":
			ci.draw_colored_polygon(_move(PackedVector2Array([Vector2(0, -s * 1.2), Vector2(s * 0.6, s * 0.2), Vector2(0, s * 0.7), Vector2(-s * 0.6, s * 0.2)]), p), Color(0.8, 0.92, 1.0, a))
		"clock":
			ci.draw_colored_polygon(_move(_gear_pts(s * 1.1, s * 0.8, 6, rot), p), Color(col.lerp(Color("#ffb46b"), 0.5), a))
		"rock":
			Art.glow(ci, p, s * 2.5, Color("#ff7a2a"), 0.55 * a)
			ci.draw_circle(p, s * 0.5, Color(1, 0.85, 0.4, a))

# ---------- scenes ----------
static var _seeded := false
static var _rain: Array = []
static var _embers: Array = []

static func _seed() -> void:
	if _seeded:
		return
	_seeded = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for k in 70:
		_rain.append([rng.randf(), rng.randf(), 0.7 + rng.randf() * 0.6])
	for k in 26:
		_embers.append([rng.randf(), rng.randf(), 0.04 + rng.randf() * 0.06, rng.randf() * TAU])

static func _house(ci: CanvasItem, x: float, base: float, w: float, h: float, wall: Color, roof: Color, lit: Color) -> void:
	ci.draw_rect(Rect2(x, base - h, w, h), wall)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.1, base - h), Vector2(x + w * 0.5, base - h - w * 0.45), Vector2(x + w * 1.1, base - h)]), roof)
	ci.draw_rect(Rect2(x + w * 0.65, base - h - w * 0.4, w * 0.14, w * 0.3), roof)
	for k in 2:
		ci.draw_rect(Rect2(x + w * (0.18 + k * 0.4), base - h * 0.75, w * 0.22, w * 0.22), lit)

static func _ferris(ci: CanvasItem, c: Vector2, R: float, rot: float) -> void:
	var line := Color(1, 1, 1, 0.85)
	ci.draw_line(c, c + Vector2(-R * 0.55, R * 1.25), Color("#e9ecf5"), max(2.0, R * 0.05))
	ci.draw_line(c, c + Vector2(R * 0.55, R * 1.25), Color("#e9ecf5"), max(2.0, R * 0.05))
	ci.draw_arc(c, R, 0, TAU, 48, line, max(2.0, R * 0.04), true)
	ci.draw_arc(c, R * 0.92, 0, TAU, 48, Color(1, 1, 1, 0.5), max(1.0, R * 0.02), true)
	var cols := [Color("#ff4d5a"), Color("#ffd23a"), Color("#3a8bff"), Color("#2fe0a0"), Color("#b98cff"), Color("#ff9f43"), Color("#ff5c8a"), Color("#5cf2ff")]
	for k in 8:
		var a := rot + TAU * k / 8.0
		var e := c + Vector2(cos(a), sin(a)) * R
		ci.draw_line(c, e, Color(1, 1, 1, 0.6), max(1.0, R * 0.02), true)
		ci.draw_colored_polygon(Regions._rr(Rect2(e + Vector2(-R * 0.09, R * 0.02), Vector2(R * 0.18, R * 0.15)), R * 0.04), cols[k])
		ci.draw_line(e, e + Vector2(0, R * 0.03), Color(1, 1, 1, 0.8), 1.5)
	ci.draw_circle(c, R * 0.08, Color("#ffd23a"))

static func _tent(ci: CanvasItem, x: float, base: float, w: float, h: float, a: Color, b: Color) -> void:
	var apex := Vector2(x + w * 0.5, base - h)
	for k in 6:
		var x0 := x + w * k / 6.0
		var x1 := x + w * (k + 1) / 6.0
		ci.draw_colored_polygon(PackedVector2Array([apex, Vector2(x0, base - h * 0.35), Vector2(x0, base), Vector2(x1, base), Vector2(x1, base - h * 0.35)]), a if k % 2 == 0 else b)
	ci.draw_line(apex, apex + Vector2(0, -h * 0.2), Color("#7a5a2a"), 2.0)
	ci.draw_colored_polygon(PackedVector2Array([apex + Vector2(0, -h * 0.2), apex + Vector2(h * 0.16, -h * 0.15), apex + Vector2(0, -h * 0.1)]), Color("#ffd23a"))

static func _volcano(ci: CanvasItem, W: float, H: float) -> void:
	var p := PackedVector2Array([Vector2(-W * 0.1, H * 0.42), Vector2(W * 0.38, H * 0.16), Vector2(W * 0.46, H * 0.145), Vector2(W * 0.54, H * 0.15), Vector2(W * 0.62, H * 0.165), Vector2(W * 1.1, H * 0.42), Vector2(W * 1.1, H * 0.9), Vector2(-W * 0.1, H * 0.9)])
	Regions._grad_poly(ci, p, [[0.0, Color("#4a2026")], [0.5, Color("#3a181c")], [1.0, Color("#2a1214")]], H * 0.15, H * 0.9)
	for s in [[0.47, 0.43, 0.19, 0.25], [0.55, 0.58, 0.2, 0.27]]:
		var lv := PackedVector2Array([Vector2(W * s[0], H * 0.15)])
		_quad(lv[0], Vector2(W * s[1], H * s[2]), Vector2(W * (s[1] - 0.04), H * s[3]), lv, 10)
		ci.draw_polyline(lv, Color("#ff7a2a"), maxf(2.0, W * 0.012), true)
		ci.draw_polyline(lv, Color("#ffd27a"), maxf(1.0, W * 0.004), true)

static func sky(ci: CanvasItem, T: Dictionary, W: float, H: float) -> void:
	if RegionsJourney.NAMES.has(T.name) and not T.has("img"):
		RegionsJourney.sky(ci, T, W, H)
		return
	_seed()
	if T.has("img"):
		img_sky(ci, T.img, W, H)
		return
	match T.name:
		"carnival":
			Art.vgradient(ci, Rect2(0, 0, W, H), Color(T.sky[0]), Color(T.sky[1]), Color(T.sky[2]), 0.5)
			Art.glow(ci, Vector2(W * 0.18, H * 0.12), W * 0.4, Color("#fff6c0"), 0.5)
			ci.draw_circle(Vector2(W * 0.18, H * 0.12), W * 0.08, Color("#fff8d6"))
			Regions._puff(ci, W * 0.62, H * 0.1, W / 420.0, Color(1, 1, 1, 0.9))
			Regions._puff(ci, W * 0.12, H * 0.34, W / 560.0, Color(1, 1, 1, 0.75))
			# bunting across the top
			var cols := [Color("#ff4d5a"), Color("#ffd23a"), Color("#3a8bff"), Color("#2fe0a0")]
			var rope := PackedVector2Array()
			for k in 25:
				var u := k / 24.0
				rope.append(Vector2(u * W, H * 0.03 + sin(u * PI) * H * 0.04))
			ci.draw_polyline(rope, Color(1, 1, 1, 0.8), 1.5, true)
			for k in 12:
				var u := (k + 0.5) / 12.0
				var px := u * W
				var py := H * 0.03 + sin(u * PI) * H * 0.04
				ci.draw_colored_polygon(PackedVector2Array([Vector2(px - W * 0.025, py), Vector2(px + W * 0.025, py), Vector2(px, py + W * 0.05)]), cols[k % 4])
		"rainy":
			Art.vgradient(ci, Rect2(0, 0, W, H), Color(T.sky[0]), Color(T.sky[1]), Color(T.sky[2]), 0.5)
			for c in [[0.15, 0.08, 1.4], [0.6, 0.05, 1.7], [0.92, 0.14, 1.2], [0.4, 0.2, 1.0]]:
				Regions._puff(ci, W * c[0], H * c[1], W / 360.0 * c[2], Color(0.36, 0.42, 0.52, 0.85))
				Regions._puff(ci, W * c[0] + 6, H * c[1] + 6, W / 420.0 * c[2], Color(0.45, 0.52, 0.62, 0.8))
		"clockwork":
			Art.vgradient(ci, Rect2(0, 0, W, H), Color(T.sky[0]), Color(T.sky[1]), Color(T.sky[2]), 0.55)
			# the clock tower
			var tx := W * 0.86
			var tw := W * 0.14
			ci.draw_rect(Rect2(tx - tw * 0.5, H * 0.12, tw, H * 0.7), Color("#18383a"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(tx - tw * 0.6, H * 0.12), Vector2(tx, H * 0.04), Vector2(tx + tw * 0.6, H * 0.12)]), Color("#18383a"))
			var cc := Vector2(tx, H * 0.165)
			ci.draw_circle(cc, tw * 0.38, Color("#a0582a"))
			ci.draw_circle(cc, tw * 0.32, Color("#e9d3ae"))
		"volcano":
			Art.vgradient(ci, Rect2(0, 0, W, H), Color(T.sky[0]), Color(T.sky[1]), Color(T.sky[2]), 0.6)
			var rng := RandomNumberGenerator.new()
			rng.seed = 13
			for k in 40:
				ci.draw_rect(Rect2(rng.randf() * W, rng.randf() * H * 0.3, 1.5, 1.5), Color(1, 0.9, 0.85, 0.3 + rng.randf() * 0.4))
			_volcano(ci, W, H)

static func land(ci: CanvasItem, T: Dictionary, W: float, H: float) -> void:
	if RegionsJourney.NAMES.has(T.name) and not T.has("img"):
		RegionsJourney.land(ci, T, W, H)
		return
	var k: float = min(1.5, W / 360.0)
	if T.has("img"):
		return
	match T.name:
		"carnival":
			Regions._hill(ci, W, H, H * 0.78, H * 0.02, 3.0, 0.8, T.hills[0])
			_tent(ci, W * 0.04, H * 0.8, W * 0.2, H * 0.12, Color("#ff4d5a"), Color("#fff6ee"))
			_tent(ci, W * 0.8, H * 0.81, W * 0.17, H * 0.1, Color("#3a8bff"), Color("#fff6ee"))
			Regions._hill(ci, W, H, H * 0.85, H * 0.016, 4.0, 2.0, T.hills[1])
			Regions._hill(ci, W, H, H * 0.92, H * 0.01, 6.0, 1.3, T.hills[2])
		"rainy":
			var rng := RandomNumberGenerator.new()
			rng.seed = 21
			var x := -10.0
			while x < W:
				var hw := (40.0 + rng.randf() * 30.0) * k
				var hh := (50.0 + rng.randf() * 60.0) * k
				var wall: Color = [Color("#3c4a5e"), Color("#465670"), Color("#34405a")][int(x) % 3]
				var lit := Color("#ffd98a") if rng.randf() < 0.6 else Color("#2a3446")
				_house(ci, x, H * 0.86, hw, hh, wall, Color("#5a3a3a"), lit)
				x += hw + 6.0 * k
			ci.draw_rect(Rect2(0, H * 0.86, W, H * 0.14), Color("#2c3644"))
			for i in 5:
				ci.draw_colored_polygon(_ell(Vector2(W * (0.1 + i * 0.2), H * (0.92 + (i % 2) * 0.03)), 26.0 * k, 4.0 * k), Color(0.55, 0.68, 0.85, 0.3))
		"clockwork":
			Regions._hill(ci, W, H, H * 0.8, H * 0.015, 3.0, 0.4, T.hills[0])
			var rng := RandomNumberGenerator.new()
			rng.seed = 33
			for i in 7:
				var bx := W * (i / 7.0) + rng.randf() * 10.0
				var bw := W * 0.1
				var bh := H * (0.06 + rng.randf() * 0.07)
				ci.draw_rect(Rect2(bx, H * 0.84 - bh, bw, bh + 4), Color("#1a3436"))
				ci.draw_colored_polygon(PackedVector2Array([Vector2(bx - 3, H * 0.84 - bh), Vector2(bx + bw * 0.5, H * 0.84 - bh - bw * 0.4), Vector2(bx + bw + 3, H * 0.84 - bh)]), Color("#8a4a24"))
				ci.draw_rect(Rect2(bx + bw * 0.35, H * 0.84 - bh * 0.6, bw * 0.3, bw * 0.3), Color("#ffcf8a"))
			ci.draw_line(Vector2(0, H * 0.87), Vector2(W, H * 0.87), Color("#c06a34"), 5.0 * k)
			ci.draw_line(Vector2(0, H * 0.87 - 1.5 * k), Vector2(W, H * 0.87 - 1.5 * k), Color(1, 0.8, 0.6, 0.5), 1.0)
			Regions._hill(ci, W, H, H * 0.92, H * 0.01, 6.0, 2.2, T.hills[2])
		"volcano":
			Regions._hill(ci, W, H, H * 0.82, H * 0.02, 3.0, 1.4, T.hills[0])
			var lr := PackedVector2Array()
			for i in 25:
				var u := i / 24.0
				lr.append(Vector2(u * W, H * (0.88 + 0.015 * sin(u * 9.0))))
			ci.draw_polyline(lr, Color("#ff6a1a"), 8.0 * k, true)
			ci.draw_polyline(lr, Color("#ffc25a"), 2.5 * k, true)
			Regions._hill(ci, W, H, H * 0.91, H * 0.012, 5.0, 2.6, T.hills[1])
			var rng := RandomNumberGenerator.new()
			rng.seed = 6
			for i in 6:
				var s := (8.0 + rng.randf() * 12.0) * k
				var c := Vector2(rng.randf() * W, H * (0.93 + rng.randf() * 0.05))
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s, 0), c + Vector2(-s * 0.5, -s * 0.8), c + Vector2(s * 0.4, -s * 0.9), c + Vector2(s, 0)]), Color("#120808"))

static func live(ci: CanvasItem, T: Dictionary, W: float, H: float, t: float, part: String) -> void:
	if RegionsJourney.NAMES.has(T.name) and not T.has("img"):
		RegionsJourney.live(ci, T, W, H, t, part)
		return
	_seed()
	if T.has("img"):
		if part == "sky":
			img_live(ci, T.img, W, H, t)
		return
	match T.name:
		"carnival":
			if part == "sky":
				_ferris(ci, Vector2(W * 0.78, H * 0.5), minf(W, H) * 0.17, t * 0.12)
			else:
				var cols := [Color("#ff4d5a"), Color("#ffd23a"), Color("#3a8bff"), Color("#2fe0a0"), Color("#b98cff")]
				for k in 5:
					var u := fmod(t * 0.03 + k * 0.21, 1.0)
					var p := Vector2(W * (0.1 + k * 0.2) + sin(t * 0.8 + k) * 14.0, H * (1.05 - u * 1.15))
					_balloon(ci, p, 9.0, cols[k], t * 2.0, 0.85, float(k))
					ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"rainy":
			if part == "sky":
				for d in _rain:
					var u := fmod(d[1] + t * 0.9 * d[2], 1.0)
					var p := Vector2(fmod(d[0] + u * 0.08, 1.0) * W, u * H)
					ci.draw_line(p, p + Vector2(-3, 12) * d[2], Color(0.85, 0.92, 1.0, 0.45), 1.2, true)
			else:
				for i in 5:
					var u := fmod(t * 0.6 + i * 0.37, 1.0)
					var c := Vector2(W * (0.1 + i * 0.2), H * (0.92 + (i % 2) * 0.03))
					ci.draw_arc(c, 4.0 + u * 22.0, 0, TAU, 20, Color(0.85, 0.92, 1.0, 0.5 * (1.0 - u)), 1.2, true)
		"clockwork":
			if part == "sky":
				var R := minf(W, H)
				_gear(ci, Vector2(W * 0.12, H * 0.2), R * 0.13, 10, t * 0.25, Color(0.75, 0.45, 0.22, 0.45), Color(0.1, 0.25, 0.26, 0.8))
				_gear(ci, Vector2(W * 0.28, H * 0.12), R * 0.08, 8, -t * 0.42, Color(0.75, 0.45, 0.22, 0.4), Color(0.1, 0.25, 0.26, 0.8))
				var cc := Vector2(W * 0.86, H * 0.165)
				var r2 := W * 0.14 * 0.3
				ci.draw_line(cc, cc + Vector2(cos(t * 0.5), sin(t * 0.5)) * r2 * 0.85, Color("#2a1a10"), 2.0, true)
				ci.draw_line(cc, cc + Vector2(cos(t * 0.04), sin(t * 0.04)) * r2 * 0.55, Color("#2a1a10"), 3.0, true)
			else:
				for i in 4:
					var u := fmod(t * 0.15 + i * 0.27, 1.0)
					var p := Vector2(W * (0.1 + i * 0.27) + sin(t + i) * 8.0, H * (0.84 - u * 0.3))
					ci.draw_circle(p, 6.0 + u * 16.0, Color(1, 1, 1, 0.22 * (1.0 - u)))
		"volcano":
			if part == "sky":
				var g := 0.5 + 0.5 * sin(t * 1.3)
				Art.glow(ci, Vector2(W * 0.5, H * 0.15), W * 0.22, Color("#ff7a2a"), 0.35 + 0.2 * g)
				for i in 4:
					var u := fmod(t * 0.05 + i * 0.25, 1.0)
					Regions._puff(ci, W * (0.5 + u * 0.3 + sin(i) * 0.05), H * (0.12 - u * 0.1), W / 900.0 * (1.0 + u * 2.0), Color(0.25, 0.15, 0.16, 0.45 * (1.0 - u)))
			else:
				for e in _embers:
					var u := fmod(e[1] + t * e[2], 1.0)
					var p := Vector2((e[0] + sin(t * 0.7 + e[3]) * 0.03) * W, H * (1.0 - u))
					var a := (1.0 - u) * (0.5 + 0.5 * sin(t * 4.0 + e[3]))
					Art.glow(ci, p, 7.0, Color("#ff7a2a"), 0.5 * a)
					ci.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(1, 0.85, 0.4, a))

# ---------- helpers that mend a cracked jar ----------
static func helper(ci: CanvasItem, n: String, p: Vector2, r: float, flap: float, left: bool) -> void:
	if RegionsJourney.NAMES.has(n):
		RegionsJourney.helper(ci, n, p, r, flap, left)
		return
	var f := -1.0 if left else 1.0
	var wy := 0.35 + 0.65 * absf(sin(flap))
	var x := p.x
	var y := p.y
	if (n in ["clockwork", "rainy"] or RegionsPaint.NAMES.has(n)) and Regions.cur().has("img"):   # Hatem's painted wind-up robot / raincoat frog, in four poses
		img_crab(ci, p, r, flap, left)
		return
	match n:
		"carnival":   # a bunny floating on a balloon
			if Regions.cur().has("img"):
				_img_bunny(ci, p, r, flap, left)
				return
			Art.glow(ci, p, r * 3.0, Color("#ffe9a8"), 0.4)
			var bc := p + Vector2(0, -r * 1.25)
			ci.draw_line(bc + Vector2(0, r * 0.5), p + Vector2(0, -r * 0.35), Color(1, 1, 1, 0.8), max(1.0, r * 0.06), true)
			_balloon(ci, bc, r * 0.9, Color("#ff4d5a"), flap, 1.0, 0.0)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for sx in [-1.0, 1.0]:
				var ep := p + Vector2(sx * r * 0.22, -r * 0.55)
				ci.draw_colored_polygon(_ell(ep, r * 0.13, r * 0.38, sx * 0.2), Color.WHITE)
				ci.draw_colored_polygon(_ell(ep, r * 0.06, r * 0.26, sx * 0.2), Color("#ffb3c8"))
			ci.draw_colored_polygon(_ell(p + Vector2(0, r * 0.35), r * 0.45, r * 0.4), Color("#f4f1f8"))
			ci.draw_circle(p, r * 0.42, Color.WHITE)
			Regions._eyes(ci, p + Vector2(0, -r * 0.05), r * 0.09, f)
			ci.draw_circle(p + Vector2(0, r * 0.12), r * 0.05, Color("#ff8fb0"))
			for sx in [-1.0, 1.0]:
				ci.draw_circle(p + Vector2(sx * r * 0.25, r * 0.1), r * 0.07, Color(1, 0.6, 0.7, 0.5))
		"rainy":   # a frog under a leaf umbrella
			Art.glow(ci, p, r * 3.0, Color("#bfe3ff"), 0.4)
			var top := p + Vector2(0, -r * 0.95)
			ci.draw_line(top, p + Vector2(f * r * 0.35, r * 0.05), Color("#3f8a2e"), max(1.2, r * 0.08), true)
			var leaf := Regions._arc(top + Vector2(0, r * 0.25), r * 0.95, r * 0.6, PI, TAU, 16)
			ci.draw_colored_polygon(leaf, Color("#5cb23f"))
			ci.draw_line(top + Vector2(0, -r * 0.33), top + Vector2(0, r * 0.25), Color("#3f8a2e"), max(1.0, r * 0.05), true)
			for sx in [-1.0, 1.0]:
				ci.draw_circle(p + Vector2(sx * r * 0.32, r * 0.55 + sin(flap) * r * 0.05), r * 0.16, Color("#3fa84a"))
			ci.draw_colored_polygon(_ell(p + Vector2(0, r * 0.15), r * 0.62, r * 0.45), Color("#56c25a"))
			ci.draw_colored_polygon(_ell(p + Vector2(0, r * 0.3), r * 0.38, r * 0.24), Color("#c8f0a0"))
			for sx in [-1.0, 1.0]:
				ci.draw_circle(p + Vector2(sx * r * 0.28, -r * 0.22), r * 0.2, Color("#56c25a"))
				ci.draw_circle(p + Vector2(sx * r * 0.28, -r * 0.24), r * 0.13, Color.WHITE)
				ci.draw_circle(p + Vector2(sx * r * 0.28 + f * r * 0.04, -r * 0.23), r * 0.07, Color("#1a1430"))
			ci.draw_polyline(Regions._arc(p + Vector2(0, r * 0.05), r * 0.2, r * 0.1, 0.2, PI - 0.2, 8), Color("#1f5a24"), max(1.0, r * 0.05), true)
		"clockwork":   # a wind-up copper bird with a turning key
			Art.glow(ci, p, r * 3.0, Color("#ffcf99"), 0.4)
			var ka := flap * 0.3
			var kc := p + Vector2(-f * r * 0.75, -r * 0.1)
			ci.draw_line(p + Vector2(-f * r * 0.5, -r * 0.05), kc, Color("#9a9aa8"), max(1.0, r * 0.08), true)
			for s in [-1.0, 1.0]:
				ci.draw_colored_polygon(_ell(kc + Vector2(0, s * r * 0.16 * cos(ka)), r * 0.08, r * 0.14 * absf(cos(ka)) + r * 0.03), Color("#c9c9d6"))
			for sx in [-1.0, 1.0]:
				ci.draw_colored_polygon(_ell(p + Vector2(sx * r * 0.2, -r * 0.45), r * 0.22, r * 0.5 * wy, sx * 0.6), Color("#e8a060"))
			Regions._grad_poly(ci, _ell(p, r * 0.62, r * 0.5, 0.0, 26), COPPER, x - r * 0.62, x + r * 0.62, false)
			for k in 3:
				ci.draw_circle(p + Vector2((k - 1) * r * 0.22, r * 0.3), r * 0.04, Color("#5a2c10"))
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(f * r * 0.55, -r * 0.12), p + Vector2(f * r * 0.92, 0), p + Vector2(f * r * 0.55, r * 0.08)]), Color("#ffd23a"))
			ci.draw_circle(p + Vector2(f * r * 0.3, -r * 0.15), r * 0.13, Color.WHITE)
			ci.draw_circle(p + Vector2(f * r * 0.34, -r * 0.14), r * 0.065, Color("#1a1430"))
		"volcano":   # a baby dragon with bat wings
			Art.glow(ci, p, r * 3.0, Color("#ffab6b"), 0.45)
			for sx in [-1.0, 1.0]:
				var wb := p + Vector2(sx * r * 0.25, -r * 0.25)
				var tip := p + Vector2(sx * r * 1.05, -r * (0.35 + 0.5 * wy))
				ci.draw_colored_polygon(PackedVector2Array([wb, tip, p + Vector2(sx * r * 0.95, -r * 0.05), p + Vector2(sx * r * 0.65, r * 0.05), p + Vector2(sx * r * 0.4, 0)]), Color("#9a5ad8"))
			var tail := PackedVector2Array([p + Vector2(-f * r * 0.4, r * 0.3)])
			_quad(tail[0], p + Vector2(-f * r * 0.9, r * 0.6), p + Vector2(-f * r * 1.0, r * 0.15 + sin(flap) * r * 0.1), tail, 6)
			ci.draw_polyline(tail, Color("#4fbf5c"), max(1.5, r * 0.16), true)
			ci.draw_colored_polygon(PackedVector2Array([tail[tail.size() - 1] + Vector2(0, -r * 0.12), tail[tail.size() - 1] + Vector2(-f * r * 0.18, 0), tail[tail.size() - 1] + Vector2(0, r * 0.12)]), Color("#ff8a2a"))
			ci.draw_colored_polygon(_ell(p + Vector2(0, r * 0.2), r * 0.5, r * 0.42), Color("#4fbf5c"))
			ci.draw_colored_polygon(_ell(p + Vector2(f * r * 0.05, r * 0.3), r * 0.28, r * 0.25), Color("#ffe6a0"))
			var hc := p + Vector2(f * r * 0.15, -r * 0.3)
			for sx in [-1.0, 1.0]:
				ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(sx * r * 0.15, -r * 0.25), hc + Vector2(sx * r * 0.28, -r * 0.58), hc + Vector2(sx * r * 0.32, -r * 0.2)]), Color("#ffd27a"))
			ci.draw_circle(hc, r * 0.4, Color("#5fd46a"))
			Regions._eyes(ci, hc + Vector2(0, -r * 0.05), r * 0.1, f)
			ci.draw_circle(hc + Vector2(f * r * 0.22, r * 0.16), r * 0.035, Color("#2a6a2e"))

# ---------- Bubble Reef painted art (res://art/reef/) ----------
## Bubbles drift up, little fish swim by far away and two seaweed fronds sway at the sides.
const REEF_BUBBLES := [[0.08, 0.05, 0.0, 9], [0.2, 0.035, 0.4, 6], [0.33, 0.045, 0.7, 12], [0.47, 0.03, 0.15, 7],
	[0.61, 0.05, 0.55, 10], [0.74, 0.04, 0.85, 14], [0.86, 0.033, 0.3, 8], [0.95, 0.045, 0.62, 11], [0.55, 0.06, 0.92, 5]]
static func _live_reef(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var k: float = minf(W, H) / 400.0
	var ff := tex(base + "fish_far.png")
	for i in 3:   # far fish swim in from one edge, head first, cross the scene and leave by the other
		var dir := 1.0 if i % 2 == 0 else -1.0
		var u := fmod(t * (0.03 + i * 0.008) + i * 0.47, 1.5) - 0.25
		var fx := u * W if dir > 0 else W - u * W
		var fy := H * (0.2 + i * 0.13) + sin(t * 0.9 + i * 2.0) * 8.0 * k
		var fw := (46.0 - i * 8.0) * k
		var fs := Vector2(fw, fw * 115.0 / 200.0)
		# fish_far.png faces left: mirror it when it swims right
		ci.draw_set_transform(Vector2(fx, fy), sin(t * 2.0 + i) * 0.05, Vector2(-dir, 1.0))
		ci.draw_texture_rect(ff, Rect2(-fs * 0.5, fs), false, Color(1, 1, 1, 0.55 - i * 0.08))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var sw := tex(base + "seaweed.png")
	for side in [0, 1]:   # one smooth bending strip, so the sway never looks cut into pieces
		var sh := H * 0.24
		var swd := sh * 121.0 / 500.0
		var x0: float = W * (0.035 if side == 0 else 0.965) - swd * 0.5
		var n := 24
		var offs: Array = []
		for j in n + 1:
			var up := 1.0 - float(j) / n
			offs.append(sin(t * 1.1 + side * 2.0 + up * 2.2) * swd * 0.32 * up * up)
		for j in n:
			var v0 := float(j) / n
			var v1 := float(j + 1) / n
			var y0 := H - sh * (1.0 - v0)
			var y1 := H - sh * (1.0 - v1)
			var o0: float = offs[j]
			var o1: float = offs[j + 1]
			ci.draw_polygon(PackedVector2Array([Vector2(x0 + o0, y0), Vector2(x0 + o0 + swd, y0), Vector2(x0 + o1 + swd, y1 + 0.5), Vector2(x0 + o1, y1 + 0.5)]),
				PackedColorArray([Color.WHITE]), PackedVector2Array([Vector2(0, v0), Vector2(1, v0), Vector2(1, v1), Vector2(0, v1)]), sw)
	var bt := tex(base + "bubble.png")
	for b in REEF_BUBBLES:
		var u: float = fmod(b[2] + t * b[1], 1.0)
		var bs: float = b[3] * 2.0 * k * (0.8 + u * 0.4)
		var bx: float = b[0] * W + sin(t * 1.6 + b[0] * 20.0) * 6.0 * k
		var by := H * (1.03 - u * 1.1)
		ci.draw_texture_rect(bt, Rect2(bx - bs * 0.5, by - bs * 0.5, bs, bs), false, Color(1, 1, 1, 0.8 * minf(1.0, (1.0 - u) * 5.0)))

## The painted sand-and-coral ledge (shelf.png, 1100 x 110, sand top at y 14): the ends keep
## their shape and the middle stretches, with the soft shadow below.
static func _shelf_reef(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.5 / 90.0
	var top := y - 30.0 * k   # the jars stand in the sand, not on its back edge
	var sd := tex(base + "shadow.png")
	var sw := w * 0.98
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 70.0 * k, sw, sw * 139.0 / 1100.0 * 0.6), false, Color(1, 1, 1, 0.8))
	var t := tex(base + "shelf.png")
	var E := 170.0
	var hh := 110.0 * k
	var mid := w - E * 2.0 * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, E * k, hh), Rect2(0, 0, E, 110))
	ci.draw_texture_rect_region(t, Rect2(x + E * k - 0.5, top, mid + 1.0, hh), Rect2(E, 0, 1100.0 - E * 2.0, 110))
	ci.draw_texture_rect_region(t, Rect2(x + w - E * k, top, E * k, hh), Rect2(1100.0 - E, 0, E, 110))

## The painted white fish (item.png, 300 x 241, facing right), tinted to the item color; its eye
## and smile (item_eye.png) go back on top untinted. It sways and its body flexes as it swims.
## A painted white thing tinted to the item color, with its untinted details (item_eye.png) on top.
## Used for the pirate chest; sz is its size per item radius.
static func img_thing(ci: CanvasItem, base: String, p: Vector2, r: float, col: Color, A: float, sz: Vector2, rot: float) -> void:
	var s := sz * r
	ci.draw_set_transform(p, rot, Vector2.ONE)
	var rc := Rect2(-s * 0.5, s)
	ci.draw_texture_rect(tex(base + "item.png"), rc, false, Color(col.r, col.g, col.b, A))
	ci.draw_texture_rect(tex(base + "item_eye.png"), rc, false, Color(1, 1, 1, A))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func img_fish(ci: CanvasItem, p: Vector2, r: float, col: Color, flap: float, A: float, ph: float) -> void:
	var base := art_of("reef")
	var d := 1.0 if posmod(int(round(ph)), 2) == 1 else -1.0
	var sz := Vector2(2.3, 2.3 * 241.0 / 300.0) * r
	var wob := sin(flap) * 0.05
	ci.draw_set_transform(p, wob * d, Vector2(-d * (1.0 + sin(flap * 2.0) * 0.03), 1.0))
	var rc := Rect2(-sz * 0.5 + Vector2(-r * 0.05, 0), sz)
	ci.draw_texture_rect(tex(base + "item.png"), rc, false, Color(col.r, col.g, col.b, A))
	ci.draw_texture_rect(tex(base + "item_eye.png"), rc, false, Color(1, 1, 1, A))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The painted crab helper. Four poses (pose_1..4, 447 x 330, same framing): 1 sideways with a claw
## up, 2 waving, 3 cheering with both claws up, 4 landing in a puff of sand. Like the bunny, it
## follows the board's helper_t: scuttle in, land, tap away while mending, cheer, then wave goodbye.
static func img_crab(ci: CanvasItem, p: Vector2, r: float, flap: float, left: bool) -> void:
	var base: String = Regions.cur().img
	var t := helper_t if helper_t >= 0.0 else _t()
	var pose := 1
	var sq := 1.0 + sin(flap * 0.2) * 0.04
	var lift := 0.0
	var m0: float = FLY[0]
	var m1: float = FLY[0] + FLY[1]
	if helper_t < 0.0:
		pose = 1 + int(t / 0.3) % 2
	elif t < m0:
		pose = 1 + int(t / 0.2) % 2
	elif t < m0 + 0.35:   # landing: sand puffs up and it springs back
		pose = 4
		sq = 0.86 + 0.14 * (t - m0) / 0.35
	elif t < m1 - 0.45:
		pose = 1 + int((t - m0) / 0.22) % 2
	elif t < m1:
		pose = 3
		lift = absf(sin((t - m1 + 0.45) / 0.45 * PI * 2.0)) * r * 0.25
	else:
		pose = 2
	var fly: Array = paint().get("fly", [1, 2])
	if fly.size() == 1 and pose == 2 and (helper_t < 0.0 or t < m0 or (t >= m0 + 0.35 and t < m1 - 0.45)):
		pose = 1   # a flyer (the parrot) keeps its wings out and flaps instead of stepping
		sq = 1.0 + sin(flap * 0.5) * 0.08
	var tx := tex(base + "pose_%d.png" % pose)
	var ts := tx.get_size()
	var k := r * 2.2 / ts.y
	var bob := sin(flap * 0.1) * r * 0.06 - lift
	Art.glow(ci, p, r * 3.0, Regions.helper_col(), 0.35)
	var feet := p + Vector2(0, ts.y * 0.5 * k + bob)
	ci.draw_set_transform(feet, sin(flap * 0.08) * 0.05, Vector2((-1.0 if left else 1.0) / sq, sq))
	ci.draw_texture_rect(tx, Rect2(Vector2(-ts.x * 0.5, -ts.y) * k, ts * k), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---------- Pirate Cove painted art (res://art/pirate/) ----------
## Gulls glide over the sea, waves splash on the rocks and the pirate flag flies from the dock post.
static func _live_pirate(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	var wv := tex(base + "wave.png")
	for w in [[40.0, 960.0, 0.0, 1.0], [800.0, 1020.0, 1.9, -1.0]]:   # picture x, y, phase, facing
		var u: float = 0.5 + 0.5 * sin(t * 1.3 + w[2])
		var sz := Vector2(240, 123) * s * (0.75 + 0.25 * u)
		var p: Vector2 = o + Vector2(w[0] + 120.0, w[1] + 123.0) * s
		ci.draw_set_transform(p, 0.0, Vector2(w[3], 1.0))
		ci.draw_texture_rect(wv, Rect2(-sz.x * 0.5, -sz.y, sz.x, sz.y), false, Color(1, 1, 1, 0.35 + 0.55 * u))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var gl := tex(base + "gull.png")
	for i in 2:
		var u := fmod(t * (0.035 + i * 0.012) + i * 0.55, 1.4) - 0.2
		var dir := 1.0 if i == 0 else -1.0
		var p := Vector2(u * W if dir > 0 else W - u * W, H * (0.16 + i * 0.07) + sin(t * 1.4 + i) * 10.0 * s)
		var gw := (90.0 - i * 25.0) * s
		ci.draw_set_transform(p, sin(t * 1.4 + i) * 0.08, Vector2(dir, 1.0 + sin(t * 5.0 + i) * 0.12))
		ci.draw_texture_rect(gl, Rect2(-gw * 0.5, -gw * 0.235, gw, gw * 0.47), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the pirate flag flies from the top of the ship's mast (about 858, 470 in the picture): the cloth ripples
	var f := tex(base + "flag.png")
	var fh := 95.0 * s
	var fw := fh * 220.0 / 300.0
	var pole := o + Vector2(858, 520) * s
	var r0 := Rect2(pole.x - fw * 0.15, pole.y - fh, fw, fh)
	var pole_u := 0.3   # the part of the picture left of this is the pole and stays still
	ci.draw_texture_rect_region(f, Rect2(r0.position, Vector2(fw * pole_u, fh)), Rect2(0, 0, 220 * pole_u, 300))
	var n := 7
	for k in n:
		var u0: float = pole_u + (1.0 - pole_u) * k / n
		var u1: float = pole_u + (1.0 - pole_u) * (k + 1) / n
		var dy := sin(t * 4.0 - u0 * 7.0) * fh * 0.025 * (u0 - pole_u) / (1.0 - pole_u)
		ci.draw_texture_rect_region(f, Rect2(r0.position.x + fw * u0, r0.position.y + dy, fw * (u1 - u0) + 0.6, fh * 0.62), Rect2(220 * u0, 0, 220 * (u1 - u0), 300 * 0.62))
	ci.draw_texture_rect_region(f, Rect2(r0.position.x + fw * pole_u, r0.position.y + fh * 0.62, fw * (1.0 - pole_u), fh * 0.38), Rect2(220 * pole_u, 300 * 0.62, 220 * (1.0 - pole_u), 300 * 0.38))
	# sun glints on the water
	for i in 8:
		var gp := o + Vector2(140.0 + i * 100.0, 760.0 + (i % 3) * 90.0) * s
		var a := maxf(0.0, sin(t * 2.0 + i * 1.7))
		Art.glow(ci, gp, 14.0 * s, Color.WHITE, 0.6 * a * a)

## The painted ship's plank (shelf.png, 1100 x 186, plank top at y 14): the rope end and the anchor
## end keep their shape and the middle stretches.
static func _shelf_pirate(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 24.0 * k   # the jars stand on the deck, not on its back edge
	var sd := tex(base + "shadow.png")
	var sw := w * 0.98
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 40.0 * k, sw, sw * 269.0 / 1100.0 * 0.5), false, Color(1, 1, 1, 0.7))
	var t := tex(base + "shelf.png")
	var E := 240.0
	var hh := 186.0 * k
	var mid := w - E * 2.0 * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, E * k, hh), Rect2(0, 0, E, 186))
	ci.draw_texture_rect_region(t, Rect2(x + E * k - 0.5, top, mid + 1.0, hh), Rect2(E, 0, 1100.0 - E * 2.0, 186))
	ci.draw_texture_rect_region(t, Rect2(x + w - E * k, top, E * k, hh), Rect2(1100.0 - E, 0, E, 186))

# ---------- Sandcastle Beach painted art (res://art/beach/) ----------
## Clouds drift across the sky, a little sailboat bobs along the horizon and the striped umbrella on
## the far beach (about 847, 727 in the picture) flaps in the breeze.
static func _live_beach(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	var cl := tex(base + "cloud.png")
	for i in 2:   # wrap round the whole screen width, the far one slower and fainter
		var cw := (300.0 - i * 110.0) * s
		var u := fmod(t * (0.012 - i * 0.004) + i * 0.6, 1.0)
		var p := Vector2(-cw + u * (W + cw * 2.0), o.y + (210.0 + i * 170.0) * s + sin(t * 0.3 + i) * 6.0 * s)
		ci.draw_texture_rect(cl, Rect2(p.x - cw * 0.5, p.y - cw * 0.25, cw, cw * 199.0 / 400.0), false, Color(1, 1, 1, 0.9 - i * 0.25))
	# the sailboat: across the open sea and back (picture x 40..720), bobbing on the horizon (y 800)
	var bt := tex(base + "boat.png")
	var bw := 44.0 * s
	var ph := fmod(t * 0.018, 2.0)
	var dir := 1.0 if ph < 1.0 else -1.0
	var bx: float = lerpf(40.0, 720.0, smoothstep(0.0, 1.0, ph if ph < 1.0 else 2.0 - ph))
	var bp := o + Vector2(bx, 802.0) * s + Vector2(0, sin(t * 1.6) * 1.5 * s)
	ci.draw_set_transform(bp, sin(t * 1.6 + 0.8) * 0.06, Vector2(dir, 1.0))
	ci.draw_texture_rect(bt, Rect2(-bw * 0.5, -bw * 191.0 / 160.0, bw, bw * 191.0 / 160.0), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the umbrella top over the one painted on the far beach, lifting and settling with the wind
	var um := tex(base + "umbrella.png")
	var uw := 112.0 * s
	var gust := 0.5 + 0.5 * sin(t * 2.2) * sin(t * 0.7)
	var top := o + Vector2(847, 724) * s
	ci.draw_set_transform(top, sin(t * 2.2) * 0.04 * gust, Vector2(1.0 + 0.03 * gust, 1.0 - 0.06 * gust))
	ci.draw_texture_rect(um, Rect2(-uw * 0.45, 0, uw, uw * 95.0 / 260.0), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The sand shelf (shelf.png, 1100 x 145): its top face is rows 0..30, the front with its battlements
## below. The ends keep their shape; the middle stretches.
static func _shelf_beach(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 20.0 * k   # the jars stand on the top face
	var sd := tex(base + "shadow.png")
	var sw := w * 0.98
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 70.0 * k, sw, sw * 71.0 / 1100.0), false, Color(1, 1, 1, 0.7))
	var t := tex(base + "shelf.png")
	var E := 240.0
	var hh := 145.0 * k
	var mid := w - E * 2.0 * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, E * k, hh), Rect2(0, 0, E, 145))
	ci.draw_texture_rect_region(t, Rect2(x + E * k - 0.5, top, mid + 1.0, hh), Rect2(E, 0, 1100.0 - E * 2.0, 145))
	ci.draw_texture_rect_region(t, Rect2(x + w - E * k, top, E * k, hh), Rect2(1100.0 - E, 0, E, 145))

# ---------- Sunpetal Meadow painted art (res://art/sunpetal/) ----------
## A butterfly flutters across the meadow, a ladybug buzzes past on a wavy path and dandelion seeds
## drift slowly down the wind.
static func _live_sun(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var sd := tex(base + "seed.png")
	for i in 3:   # seeds: from the left, drifting right and slowly down, turning a little
		var u := fmod(t * (0.022 + i * 0.006) + i * 0.37, 1.3) - 0.15
		var sw := (48.0 - i * 9.0) * s
		var p := Vector2(u * W, H * (0.22 + i * 0.2) + u * H * 0.12 + sin(t * 0.9 + i * 2.0) * 18.0 * s)
		ci.draw_set_transform(p, sin(t * 0.8 + i) * 0.35, Vector2.ONE)
		ci.draw_texture_rect(sd, Rect2(-sw * 0.5, -sw * 0.6, sw, sw * sd.get_size().y / sd.get_size().x), false, Color(1, 1, 1, 0.9))
	# the butterfly: right to left across the middle, wings opening and closing
	var bf := tex(base + "butterfly.png")
	var ub := fmod(t * 0.03 + 0.2, 1.4) - 0.2
	var bw := 70.0 * s
	var bp := Vector2(W - ub * W, H * 0.5 + sin(t * 1.3) * 40.0 * s + sin(t * 3.1) * 8.0 * s)
	var flap := 0.35 + 0.65 * absf(cos(t * 9.0))
	ci.draw_set_transform(bp, sin(t * 1.3) * 0.15, Vector2(flap, 1.0))
	ci.draw_texture_rect(bf, Rect2(-bw * 0.5, -bw * 0.4, bw, bw * bf.get_size().y / bf.get_size().x), false)
	# the ladybug: left to right higher up, buzzing
	var lb := tex(base + "ladybug.png")
	var ul := fmod(t * 0.045 + 0.7, 1.5) - 0.25
	var lw := 52.0 * s
	var lp := Vector2(ul * W, H * 0.3 + sin(t * 2.0) * 30.0 * s)
	ci.draw_set_transform(lp, sin(t * 2.0 + 1.0) * 0.12, Vector2(1.0, 1.0 + sin(t * 40.0) * 0.06))
	ci.draw_texture_rect(lb, Rect2(-lw * 0.5, -lw * 0.3, lw, lw * lb.get_size().y / lb.get_size().x), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---------- Barnyard Farm painted art (res://art/farm/) ----------
## The windmill's sails turn (its painted sails were cleaned out of bg.jpg), a little red tractor
## putters along the far fields and back, and a white feather drifts down across the farm.
static func _live_farm(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	var sl := tex(base + "sails.png")
	var d := 126.0 * s
	ci.draw_set_transform(o + Vector2(910, 688) * s, t * 0.6, Vector2.ONE)
	ci.draw_texture_rect(sl, Rect2(-d * 0.5, -d * 0.5, d, d), false)
	# the tractor: right along the field, then back again facing the other way
	var tr := tex(base + "tractor.png")
	var u := fmod(t * 0.025, 2.0)
	var back := u > 1.0
	var e := u - 1.0 if back else u
	e = smoothstep(0.0, 1.0, e)
	var tx := 330.0 + (430.0 * (1.0 - e) if back else 430.0 * e)
	var tw := 30.0 * s
	var tp := o + Vector2(tx, 806.0 + e * 0.0) * s
	ci.draw_set_transform(tp + Vector2(0, -absf(sin(t * 14.0)) * 0.8 * s), 0.0, Vector2(-1.0 if back else 1.0, 1.0))
	ci.draw_texture_rect(tr, Rect2(-tw * 0.5, -tw * 222.0 / 300.0, tw, tw * 222.0 / 300.0), false)
	# the feather: drifts down from the top, swinging side to side
	var fe := tex(base + "feather.png")
	var v := fmod(t * 0.035 + 0.3, 1.25)
	var fw := 64.0 * s
	var fp := Vector2(W * 0.55 + sin(t * 0.9) * W * 0.18, -fw + v * (H + fw * 2.0))
	ci.draw_set_transform(fp, sin(t * 0.9 + 0.6) * 0.5, Vector2.ONE)
	ci.draw_texture_rect(fe, Rect2(-fw * 0.5, -fw * 0.39, fw, fw * 124.0 / 160.0), false, Color(1, 1, 1, 0.95))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The mossy plank on two flower pots (shelf.png, 1100 x 108): the plank's top face is rows 30..40,
## the pots and flowers at both ends keep their shape and the middle of the plank stretches.
static func _shelf_sun(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 36.0 * k
	var sd := tex(base + "shadow.png")
	var sw := w * 0.98
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 52.0 * k, sw, sw * 52.0 / 1100.0), false, Color(1, 1, 1, 0.7))
	var t := tex(base + "shelf.png")
	var E := 240.0
	var hh := 108.0 * k
	var mid := w - E * 2.0 * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, E * k, hh), Rect2(0, 0, E, 108))
	ci.draw_texture_rect_region(t, Rect2(x + E * k - 0.5, top, mid + 1.0, hh), Rect2(E, 0, 1100.0 - E * 2.0, 108))
	ci.draw_texture_rect_region(t, Rect2(x + w - E * k, top, E * k, hh), Rect2(1100.0 - E, 0, E, 108))

## Barnyard Farm: a wooden rail resting on two hay bales (shelf.png 1100 x 147). The ends with the bales
## (and the checkered cloth on the right) keep their shape; the plank between them stretches.
static func _shelf_farm(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 10.0 * k
	var sd := tex(base + "shadow.png")
	var sw := w * 0.98
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 118.0 * k, sw, sw * 69.0 / 1100.0), false, Color(1, 1, 1, 0.7))
	var t := tex(base + "shelf.png")
	var EL := 220.0
	var ER := 389.0
	var hh := 147.0 * k
	var mid := w - (EL + ER) * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, EL * k, hh), Rect2(0, 0, EL, 147))
	ci.draw_texture_rect_region(t, Rect2(x + EL * k - 0.5, top, mid + 1.0, hh), Rect2(EL, 0, 1100.0 - EL - ER, 147))
	ci.draw_texture_rect_region(t, Rect2(x + w - ER * k, top, ER * k, hh), Rect2(1100.0 - ER, 0, ER, 147))

# ---------- Clockwork Town painted art (res://art/clockwork/) ----------
## Hatem (2026-12-03): the clocks really work (the player's own time), and the bells on the string
## stay still until a breeze passes every few seconds: they sway one after another from left to right
## with a soft chime, and the little bell in each jar's clock-tower lid sways a little later and less.
const BREEZE := 7.0   # seconds between breezes
const BG_BELLS := [[190.0, 26.0, 41.0], [324.0, 51.0, 39.0], [415.0, 30.0, 36.0], [677.0, 36.0, 40.0], [785.0, 47.0, 41.0], [872.0, 22.0, 30.0]]   # hook x, y, width (picture px)
const BG_CLOCKS := [[532.0, 225.0, 1.0, true], [141.5, 744.0, 0.66, false], [864.0, 619.0, 0.66, false]]   # centre x, y, size, second hand
const LID_BELL := Vector2(121.05, 134.21)     # where the bell hangs in lid.png
const CLOSED_BELL := Vector2(161.08, 138.65)  # and in jar_closed.png
static var _last_gust := -1

## The sway of a bell (radians) at time t; delay is how long after the breeze starts it reaches this bell.
static func _breeze(t: float, delay: float, amp: float) -> float:
	var c := fposmod(t - delay, BREEZE)
	if c > 4.5:
		return 0.0
	return amp * exp(-c * 0.9) * sin(c * 6.0) * minf(1.0, c * 3.0)

static func _live_clock(ci: CanvasItem, base: String, W: float, H: float, _tt: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	var t := _t()
	var gust := int(floor(t / BREEZE))
	if gust != _last_gust:
		if _last_gust >= 0 and Regions.cur().name == "clockwork":
			Sound.play_file("res://audio/clockwork/sfx_chime.wav", -4.0)
		_last_gust = gust
	# steam puffs drift up from the copper chimneys
	var st := tex(base + "steam.png")
	for src in [Vector2(157, 238), Vector2(905, 172), Vector2(100, 600)]:
		for k in 3:
			var u := fmod(t * 0.28 + k / 3.0 + src.x * 0.001, 1.0)
			var sz := (26.0 + 46.0 * u) * s
			var p: Vector2 = o + (src + Vector2(30.0 * u + sin(t + k) * 4.0, -110.0 * u)) * s
			ci.draw_texture_rect(st, Rect2(p - Vector2(sz, sz * 154.0 / 160.0) * 0.5, Vector2(sz, sz * 154.0 / 160.0)), false, Color(1, 1, 1, 0.55 * sin(u * PI)))
	# the bells on the string
	var bt := tex(base + "bell.png")
	for b in BG_BELLS:
		var bw: float = b[2] * s
		ci.draw_set_transform(o + Vector2(b[0], b[1]) * s, _breeze(t, b[0] / 1024.0 * 0.6, 0.28), Vector2.ONE)
		ci.draw_texture_rect(bt, Rect2(-bw * 0.5, -bw * 0.06, bw, bw * 139.0 / 120.0), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the tower clock and the two wall clocks show the real time
	for k in BG_CLOCKS:
		_clock_hands(ci, o + Vector2(k[0], k[1]) * s, 32.0 * k[2] * s, k[3])

## Clock hands at p showing the time on the player's phone; L is the minute hand's length.
static func _clock_hands(ci: CanvasItem, p: Vector2, L: float, secs: bool) -> void:
	var tm := Time.get_time_dict_from_system()
	var mi: float = tm.minute + tm.second / 60.0
	var hr: float = (tm.hour % 12) + mi / 60.0
	var col := Color("#4a2e14")
	var ha := hr / 12.0 * TAU - PI * 0.5
	var ma := mi / 60.0 * TAU - PI * 0.5
	var hd := Vector2(cos(ha), sin(ha))
	var md := Vector2(cos(ma), sin(ma))
	ci.draw_line(p - hd * L * 0.12, p + hd * L * 0.62, col, maxf(1.5, L * 0.13), true)
	ci.draw_line(p - md * L * 0.14, p + md * L, col, maxf(1.2, L * 0.09), true)
	if secs:
		var sa: float = tm.second / 60.0 * TAU - PI * 0.5
		var sd := Vector2(cos(sa), sin(sa))
		ci.draw_line(p - sd * L * 0.2, p + sd * L * 1.02, Color("#a8442a"), maxf(1.0, L * 0.035), true)
	ci.draw_circle(p, maxf(1.5, L * 0.12), col)
	ci.draw_circle(p, maxf(0.8, L * 0.05), Color("#d9a85a"))

## The lid's little bell (lid_bell.png, 120 x 132, hangs from picture point 60, 4), drawn as a turned
## quad so it keeps any transform the board already set for the lid.
static func _bell_at(ci: CanvasItem, pivot: Vector2, sc: float, A: float, xkey: float) -> void:
	var t := tex(Regions.cur().img + "lid_bell.png")
	var a := _breeze(_t(), 0.6 + xkey * 0.0012, 0.12)
	var cs := cos(a)
	var sn := sin(a)
	var pts := PackedVector2Array()
	for q in [Vector2(-60, -4), Vector2(60, -4), Vector2(60, 128), Vector2(-60, 128)]:
		var v: Vector2 = q * sc
		pts.append(pivot + Vector2(v.x * cs - v.y * sn, v.x * sn + v.y * cs))
	var uv := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	ci.draw_polygon(pts, PackedColorArray([Color(1, 1, 1, A)]), uv, t)

static func _lid_bell(ci: CanvasItem, cx: float, yb: float, w: float, A: float) -> void:
	var P := paint()
	var t := tex(Regions.cur().img + "lid.png")
	var lw: float = w * P.lid_w
	var lh := lw * t.get_size().y / t.get_size().x
	var k := lw / t.get_size().x
	_bell_at(ci, Vector2(cx - lw * 0.5, yb - lh + lw * P.seat) + LID_BELL * k, k * 0.5263, A, cx)

## A honey plank with a brass trim on two big brass gears, a pocket watch hanging near each end
## (shelf.png 1100 x 189; the watches tell the real time too).
static func _shelf_clock(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 9.0 * k   # the plank's top face is where the jars stand
	var sd := tex(base + "shadow.png")
	var sw := w * 0.94
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 150.0 * k, sw, sw * 59.0 / 1100.0), false, Color(1, 1, 1, 0.5))
	var t := tex(base + "shelf.png")
	var EL := 225.0
	var ER := 225.0
	var hh := 189.0 * k
	var mid := w - (EL + ER) * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, EL * k, hh), Rect2(0, 0, EL, 189))
	ci.draw_texture_rect_region(t, Rect2(x + EL * k - 0.5, top, mid + 1.0, hh), Rect2(EL, 0, 1100.0 - EL - ER, 189))
	ci.draw_texture_rect_region(t, Rect2(x + w - ER * k, top, ER * k, hh), Rect2(1100.0 - ER, 0, ER, 189))
	_clock_hands(ci, Vector2(x + 187.4 * k, top + 130.4 * k), 10.0 * k, false)
	_clock_hands(ci, Vector2(x + w - (1100.0 - 912.4) * k, top + 130.9 * k), 10.0 * k, false)

# ---------- Rainy Rooftops painted art (res://art/rainy/) ----------
## Rain falls across the whole scene, rings spread in the puddles, the right drainpipe drips,
## and a little paper boat drifts on the small puddle in the middle.
const PUDDLES := [[780.0, 1466.0, 95.0], [250.0, 1432.0, 85.0], [465.0, 1356.0, 38.0], [930.0, 1440.0, 55.0], [600.0, 1500.0, 45.0]]   # centre x, y, half width
const SPOUT := Vector2(846, 1326)   # the right drainpipe's mouth

static func _h(i: int, k: int) -> float:   # a steady random number in 0..1
	return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)

static func _live_rain(ci: CanvasItem, base: String, W: float, H: float, _tt: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	var t := _t()
	# rings in the puddles
	var rp := tex(base + "ripple.png")
	for i in PUDDLES.size():
		var pd: Array = PUDDLES[i]
		for k in 2:
			var per := 1.6 + _h(i, 7) * 0.8
			var ph := t / per + k * 0.5 + _h(i, 3)
			var n := int(floor(ph))
			var u := ph - n
			var cx: float = pd[0] + (_h(n, i) - 0.5) * pd[2] * 0.9
			var rw: float = pd[2] * (0.25 + 0.55 * u)
			var p: Vector2 = o + Vector2(cx, pd[1]) * s
			ci.draw_texture_rect(rp, Rect2(p - Vector2(rw, rw * 72.0 / 307.0) * s, Vector2(rw * 2.0, rw * 2.0 * 72.0 / 307.0) * s), false, Color(1, 1, 1, 0.55 * (1.0 - u)))
	# the drainpipe drips: a drop falls into a little ring on the cobbles
	var dr := tex(base + "drop.png")
	var du := fposmod(t, 1.7) / 1.7
	if du < 0.35:
		var dp: Vector2 = o + (SPOUT + Vector2(0, 40.0 * (du / 0.35) * (du / 0.35))) * s
		ci.draw_circle(dp, 3.2 * s, Color(0.85, 0.93, 1.0, 0.8))
	else:
		var v := (du - 0.35) / 0.65
		var rw2 := 26.0 * (0.3 + 0.7 * v)
		ci.draw_texture_rect(rp, Rect2(o + (SPOUT + Vector2(-rw2, 40.0 - rw2 * 0.12)) * s, Vector2(rw2 * 2.0, rw2 * 0.47) * s), false, Color(1, 1, 1, 0.5 * (1.0 - v)))
	# the paper boat drifts back and forth on the big puddle and bobs
	var bt := tex(base + "boat.png")
	var bx := 465.0 + sin(t * 0.22) * 24.0   # the small puddle stays clear of the Undo and Hint buttons
	var bw := 46.0 * s
	var face := 1.0 if cos(t * 0.22) >= 0.0 else -1.0
	ci.draw_set_transform(o + Vector2(bx, 1356.0 + sin(t * 1.7) * 1.5) * s, sin(t * 1.3) * 0.07, Vector2(face, 1.0))
	ci.draw_texture_rect(bt, Rect2(-bw * 0.5, -bw * 119.0 / 207.0 * 0.85, bw, bw * 119.0 / 207.0), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the rain, slanting a little like the painted drop
	var n_drops := 42
	for i in n_drops:
		var sp := 1.0 + _h(i, 1) * 0.5
		var u := fposmod(t * 0.55 * sp + _h(i, 2), 1.0)
		var x := _h(i, 4) * 1250.0 - 60.0 + u * -230.0 * 0.6
		var y := -120.0 + u * 1700.0
		var dh := (60.0 + _h(i, 5) * 30.0) * s
		var dw := dh * 120.0 / 228.0
		var p: Vector2 = o + Vector2(x, y) * s
		ci.draw_texture_rect(dr, Rect2(p - Vector2(dw, dh) * 0.5, Vector2(dw, dh)), false, Color(1, 1, 1, 0.32 + 0.2 * _h(i, 6)))

## A wet slate window ledge on red brick stacks, a little flower pot at each end
## (shelf.png 1100 x 203; the ledge's top face is at row 89).
static func _shelf_rain(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 89.0 * k
	var sd := tex(base + "shadow.png")
	var sw := w * 0.96
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 168.0 * k, sw, sw * 77.0 / 1100.0), false, Color(1, 1, 1, 0.55))
	var t := tex(base + "shelf.png")
	var EL := 135.0
	var ER := 135.0
	var hh := 203.0 * k
	var mid := w - (EL + ER) * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, EL * k, hh), Rect2(0, 0, EL, 203))
	ci.draw_texture_rect_region(t, Rect2(x + EL * k - 0.5, top, mid + 1.0, hh), Rect2(EL, 0, 1100.0 - EL - ER, 203))
	ci.draw_texture_rect_region(t, Rect2(x + w - ER * k, top, ER * k, hh), Rect2(1100.0 - ER, 0, ER, 203))

# ---------- Lantern Grove painted art (res://art/grove/) ----------
## A paper lantern sways on its rope on the left tree, a little moth flutters about the treetops,
## and now and then a shooting star crosses the sky by the moon.
static func _live_grove(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	# the lantern: hangs by its rope from the twig on the upper left (picture 262, 120)
	var ln := tex(base + "lantern.png")
	var lw := 64.0 * s
	ci.draw_set_transform(o + Vector2(262, 120) * s, sin(t * 1.3) * 0.1, Vector2.ONE)
	ci.draw_texture_rect(ln, Rect2(-lw * 0.5, 0, lw, lw * 211.0 / 150.0), false)
	# the shooting star: every 14 s, from near the moon down to the right, fading in and out
	var u := fmod(t, 14.0) / 1.8
	if u < 1.0:
		var st := tex(base + "star.png")
		var sw := 130.0 * s
		var sp := o + Vector2(330, 60).lerp(Vector2(820, 250), u) * s
		ci.draw_set_transform(sp, 0.86, Vector2.ONE)
		ci.draw_texture_rect(st, Rect2(-sw * 0.85, -sw * 0.5 * 139.0 / 260.0, sw, sw * 139.0 / 260.0), false, Color(1, 1, 1, sin(u * PI)))
	# the moth: loops about the treetops, turning to face the way it flies, wings beating
	var mt := tex(base + "moth.png")
	var mw := 58.0 * s
	var mp := Vector2(512.0 + 300.0 * sin(t * 0.23), 605.0 + 25.0 * sin(t * 0.46) + 8.0 * sin(t * 3.0))   # in the gap under the top shelf
	var dir := 1.0 if cos(t * 0.23) > 0.0 else -1.0
	ci.draw_set_transform(o + mp * s, 0.0, Vector2(dir, 0.82 + 0.18 * absf(sin(t * 11.0))))
	ci.draw_texture_rect(mt, Rect2(-mw * 0.5, -mw * 0.5 * 153.0 / 160.0, mw, mw * 153.0 / 160.0), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## A mossy log on two mossy stones with a paper lantern hanging at each end (1100 x 140 picture).
## The ends (stone and lantern) keep their shape; the plain log in the middle stretches.
static func _shelf_grove(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 8.0 * k   # the log's top face is where the jars stand
	var sd := tex(base + "shadow.png")
	var sw := w * 0.96
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 108.0 * k, sw, sw * 70.0 / 1100.0), false, Color(1, 1, 1, 0.8))
	var t := tex(base + "shelf.png")
	var EL := 200.0
	var ER := 210.0
	var hh := 140.0 * k
	var mid := w - (EL + ER) * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, EL * k, hh), Rect2(0, 0, EL, 140))
	ci.draw_texture_rect_region(t, Rect2(x + EL * k - 0.5, top, mid + 1.0, hh), Rect2(EL, 0, 1100.0 - EL - ER, 140))
	ci.draw_texture_rect_region(t, Rect2(x + w - ER * k, top, ER * k, hh), Rect2(1100.0 - ER, 0, ER, 140))

# ---------- Tea Garden painted art (res://art/tea/) ----------
## Cherry-blossom petals drift down from the trees, a hummingbird darts between the roses on both
## sides, and the fountain on the lower right splashes now and then.
static func _live_tea(ci: CanvasItem, base: String, W: float, H: float, t: float) -> void:
	var c := _cover(W, H)
	var s: float = c[0]
	var o: Vector2 = c[1]
	var pt := tex(base + "petal.png")
	for i in 5:   # petals: from the top corners, drifting down and across, tumbling
		var u := fmod(t * (0.03 + i * 0.005) + i * 0.23, 1.2) - 0.1
		var pw := (34.0 - i * 3.0) * s
		var x0 := 0.08 if i % 2 == 0 else 0.92
		var p := Vector2(W * (x0 + (0.5 - x0) * u * 0.9) + sin(t * 1.1 + i * 1.7) * 30.0 * s, -pw + u * (H + pw * 2.0))
		ci.draw_set_transform(p, t * (0.6 + i * 0.1) + i, Vector2(1.0, 0.6 + 0.4 * absf(sin(t * 1.4 + i))))
		ci.draw_texture_rect(pt, Rect2(-pw * 0.5, -pw * 0.41, pw, pw * 74.0 / 90.0), false, Color(1, 1, 1, 0.9))
	# the hummingbird: hovers at a rose, then darts across to the other arch, and back
	var bd := tex(base + "bird.png")
	var cyc := fmod(t, 16.0)
	var a := Vector2(170, 560)
	var b := Vector2(860, 640)
	var bp: Vector2
	var left := false
	if cyc < 6.0:
		bp = a
	elif cyc < 8.0:
		bp = a.lerp(b, smoothstep(0.0, 1.0, (cyc - 6.0) / 2.0)) - Vector2(0, sin((cyc - 6.0) / 2.0 * PI) * 120.0)
	elif cyc < 14.0:
		bp = b
		left = true
	else:
		bp = b.lerp(a, smoothstep(0.0, 1.0, (cyc - 14.0) / 2.0)) - Vector2(0, sin((cyc - 14.0) / 2.0 * PI) * 120.0)
		left = true
	bp += Vector2(sin(t * 2.3) * 6.0, sin(t * 3.1) * 5.0)
	var bw := 64.0 * s
	ci.draw_set_transform(o + bp * s, sin(t * 2.0) * 0.06, Vector2(-1.0 if left else 1.0, 1.0 + sin(t * 60.0) * 0.05))
	ci.draw_texture_rect(bd, Rect2(-bw * 0.5, -bw * 0.47, bw, bw * 190.0 / 200.0), false)
	# the fountain: a little splash rises from its top and fades
	var sp := tex(base + "splash.png")
	var ph := fmod(t / 1.6, 1.0)
	var sw := (46.0 + ph * 22.0) * s
	ci.draw_set_transform(o + Vector2(985, 1092 - ph * 10.0) * s, 0.0, Vector2.ONE)
	ci.draw_texture_rect(sp, Rect2(-sw * 0.5, -sw * 0.9, sw, sw * 192.0 / 200.0), false, Color(1, 1, 1, 0.85 * sin(ph * PI)))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Tea Garden: a mint plank with a pink scalloped trim on two macaron stacks (shelf.png 1100 x 158).
## The ends with the macarons keep their shape; in the middle the plank (rows 0..37) stretches and the
## scallops below it repeat whole (3 scallops from x 289 to 461), so they never look squashed.
static func _shelf_tea(ci: CanvasItem, base: String, x: float, y: float, w: float, h: float) -> void:
	var k := h * 1.3 / 72.0
	var top := y - 12.0 * k
	var sd := tex(base + "shadow.png")
	var sw := w * 0.98
	var sh := sw * sd.get_size().y / sd.get_size().x
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + 150.0 * k - sh * 0.5, sw, sh), false, Color(1, 1, 1, 0.7))
	var t := tex(base + "shelf.png")
	var EL := 289.0
	var ER := 237.0
	var U0 := 289.0
	var U1 := 461.0
	var PL := 37.0
	var hh := 158.0 * k
	var mid := w - (EL + ER) * k
	if mid < (U1 - U0) * k * 0.5:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, EL * k, hh), Rect2(0, 0, EL, 158))
	ci.draw_texture_rect_region(t, Rect2(x + EL * k - 0.5, top, mid + 1.0, PL * k), Rect2(EL, 0, 1100.0 - EL - ER, PL))
	var n := maxi(1, int(round(mid / ((U1 - U0) * k))))
	var tw := mid / n
	for i in n:
		ci.draw_texture_rect_region(t, Rect2(x + EL * k + tw * i - 0.5, top + PL * k, tw + 1.0, (158.0 - PL) * k), Rect2(U0, PL, U1 - U0, 158.0 - PL))
	ci.draw_texture_rect_region(t, Rect2(x + w - ER * k, top, ER * k, hh), Rect2(1100.0 - ER, 0, ER, 158))

## A soft shadow under a painted jar's foot, so it sits on its shelf instead of floating in front of it.
static func img_contact_shadow(ci: CanvasItem, r: Rect2) -> void:
	var c := Vector2(r.get_center().x, r.end.y - r.size.x * 0.02)
	var n := 7
	for k in n:
		var f := 1.0 - float(k) / n
		var rx := r.size.x * (0.36 + 0.16 * f)
		var ry := r.size.x * (0.05 + 0.05 * f)
		var pts := PackedVector2Array()
		for a in 28:
			var t := TAU * a / 28.0
			pts.append(c + Vector2(cos(t) * rx, sin(t) * ry))
		ci.draw_colored_polygon(pts, Color(0.04, 0.09, 0.14, 0.075))
