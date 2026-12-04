class_name RegionsPaint
extends RefCounted
## Jar World chapters 11 to 30 (2026-12-04): Treetop Village, Jungle Ruins, Dino Valley, Pumpkin Patch, then
## chapters 15-30 from Toy Workshop up to Black Hole Edge.
## All painted (res://art/<world>/), so they share one set of plain drawing functions here: the tinted
## thing to sort, the lid, the sparks, a stretchable shelf and each scene's few moving parts.
## regions.gd and regions_more.gd hand these worlds over to the functions here.

const NAMES := ["treetop", "jungle", "dino", "pumpkin",
	"toy", "music", "knight", "wizard", "alpine", "ember", "kite", "paper", "sweets", "thunder", "whale", "night", "rocket", "crater", "stars", "blackhole"]
const ITEMS := ["acorn", "mango", "bone", "pumpkin",
	"block", "note", "shield", "potion", "cowbell", "dragonegg", "kite", "plane", "sweet", "bolt", "chime", "firefly", "rocket", "moonrock", "star", "comet"]
const CAPS := ["hut", "shrine", "plates", "pumpkintop",
	"spintop", "cymbal", "spire", "wizhat", "chalet", "cone", "kitecap", "fold", "frosting", "cloudcap", "spout", "moon", "nose", "dish", "ringed", "swirl"]

## Chapters 15-30: the color of each lid kind's sparks, and each scene's moving parts:
## [picture, how it moves, width in picture pixels]. fly = crosses the sky now and then, drift = floats slowly
## across, fall = drifts down, rise = floats up and fades.
const SPARK := {"spintop": "#ffd84a", "cymbal": "#ffd27a", "spire": "#9ac8ff", "wizhat": "#c9a0ff", "chalet": "#ffffff",
	"cone": "#ff8a3a", "kitecap": "#8ae07a", "fold": "#bfe0ff", "frosting": "#ff9fd0", "cloudcap": "#fff06a", "spout": "#a8e4ff",
	"moon": "#f6ff9a", "nose": "#ffb0a0", "dish": "#c8f0ff", "ringed": "#ffd0a0", "swirl": "#ffd86a"}
const PARTS := {
	"toy": [["plane", "fly", 120.0], ["star", "fall", 34.0], ["bubble", "rise", 46.0]],
	"music": [["sheet", "drift", 70.0], ["sparkle", "rise", 30.0], ["petal", "fall", 30.0]],
	"knight": [["dove", "fly", 90.0], ["butterfly", "drift", 44.0], ["petal", "fall", 26.0]],
	"wizard": [["shoot", "fly", 150.0], ["sparkle", "rise", 30.0], ["book", "drift", 80.0]],
	"alpine": [["snow", "fall", 30.0], ["eagle", "fly", 120.0], ["flower", "fall", 30.0]],
	"ember": [["ember", "rise", 22.0], ["smoke", "rise", 90.0], ["butterfly", "drift", 46.0]],
	"kite": [["kite", "drift", 90.0], ["seed", "rise", 32.0], ["bird", "fly", 80.0]],
	"paper": [["crane", "fly", 100.0], ["cloud", "drift", 160.0], ["confetti", "fall", 24.0]],
	"sweets": [["sprinkle", "fall", 22.0], ["cloud", "drift", 150.0], ["star", "rise", 30.0]],
	"thunder": [["drop", "fall", 18.0], ["cloud", "drift", 170.0], ["spark", "rise", 28.0]],
	"whale": [["whale", "fly", 200.0], ["cloud", "drift", 160.0], ["feather", "fall", 34.0]],
	"night": [["glow", "drift", 26.0], ["shoot", "fly", 150.0], ["seed", "rise", 30.0]],
	"rocket": [["smoke", "rise", 90.0], ["sat", "fly", 90.0], ["star", "rise", 22.0]],
	"crater": [["ufo", "fly", 110.0], ["dust", "rise", 26.0], ["star", "rise", 22.0]],
	"stars": [["shoot", "fly", 150.0], ["star", "rise", 24.0], ["jelly", "drift", 60.0]],
	"blackhole": [["sparkle", "rise", 30.0], ["rock", "drift", 60.0], ["star", "rise", 22.0]],
}

## Each thing's size per item radius (picture width; the height follows the picture) and how much it rocks.
const ITEM := {
	"acorn": {"world": "treetop", "w": 1.8, "rock": 0.07},
	"mango": {"world": "jungle", "w": 2.05, "rock": 0.06},
	"bone": {"world": "dino", "w": 2.35, "rock": 0.05},
	"pumpkin": {"world": "pumpkin", "w": 2.05, "rock": 0.05},
	# chapters 15-30: "w" 0 = the picture's longest side is "long" item radii
	"block": {"world": "toy", "w": 0.0, "long": 2.0, "rock": 0.05},
	"note": {"world": "music", "w": 0.0, "long": 2.3, "rock": 0.08},
	"shield": {"world": "knight", "w": 0.0, "long": 2.2, "rock": 0.05},
	"potion": {"world": "wizard", "w": 0.0, "long": 2.3, "rock": 0.06},
	"cowbell": {"world": "alpine", "w": 0.0, "long": 2.2, "rock": 0.09},
	"dragonegg": {"world": "ember", "w": 0.0, "long": 2.3, "rock": 0.05},
	"kite": {"world": "kite", "w": 0.0, "long": 2.4, "rock": 0.08},
	"plane": {"world": "paper", "w": 0.0, "long": 2.4, "rock": 0.06},
	"sweet": {"world": "sweets", "w": 0.0, "long": 2.5, "rock": 0.06},
	"bolt": {"world": "thunder", "w": 0.0, "long": 2.3, "rock": 0.05},
	"chime": {"world": "whale", "w": 0.0, "long": 2.3, "rock": 0.09},
	"firefly": {"world": "night", "w": 0.0, "long": 2.3, "rock": 0.07},
	"rocket": {"world": "rocket", "w": 0.0, "long": 2.4, "rock": 0.05},
	"moonrock": {"world": "crater", "w": 0.0, "long": 2.1, "rock": 0.04},
	"star": {"world": "stars", "w": 0.0, "long": 2.2, "rock": 0.07},
	"comet": {"world": "blackhole", "w": 0.0, "long": 2.5, "rock": 0.06},
}

## The shelf pictures (1100 wide): the row where the jars stand, the rows of its plain middle band,
## and how wide each decorated end is (kept unstretched).
const SHELF := {
	"toy": {"top": 111, "end": 180}, "music": {"top": 75, "end": 180}, "knight": {"top": 100, "end": 180}, "wizard": {"top": 158, "end": 180},
	"alpine": {"top": 154, "end": 180}, "ember": {"top": 90, "end": 180}, "kite": {"top": 75, "end": 180}, "paper": {"top": 80, "end": 180},
	"sweets": {"top": 55, "end": 180}, "thunder": {"top": 120, "end": 180}, "whale": {"top": 61, "end": 180}, "night": {"top": 153, "end": 180},
	"rocket": {"top": 49, "end": 180}, "crater": {"top": 18, "end": 180}, "stars": {"top": 106, "end": 180}, "blackhole": {"top": 43, "end": 180},
	"treetop": {"top": 138, "end": 170},
	"jungle": {"top": 72, "end": 190},
	"dino": {"top": 122, "end": 175},
	"pumpkin": {"top": 104, "end": 190},
}

static func _t() -> float:
	return Time.get_ticks_msec() / 1000.0

static func _h(i: int, k: int) -> float:   # a steady random number in 0..1
	return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)

static func tex(path: String) -> Texture2D:
	return RegionsMore.tex(path)

# ---------- the things to sort ----------
static func item(ci: CanvasItem, kind: String, p: Vector2, r: float, col: Color, flap: float, A: float, ph: float) -> bool:
	var it: Dictionary = ITEM[kind]
	var base := RegionsMore.art_of(it.world)
	if base == "":
		return false
	var t := tex(base + "item.png")
	var w: float = it.w
	var ts := t.get_size()
	if w <= 0.0:
		w = float(it.long) * minf(1.0, ts.x / ts.y)
	RegionsMore.img_thing(ci, base, p, r, col, A, Vector2(w, w * ts.y / ts.x), sin(flap * 0.1 + ph) * it.rock)
	return true

# ---------- sparks when a jar is finished ----------
static func particle(ci: CanvasItem, kind: String, p: Vector2, col: Color, s: float, a: float, rot: float) -> void:
	match kind:
		"hut":   # little leaves
			ci.draw_colored_polygon(RegionsMore._move(Regions._ell(Vector2.ZERO, s * 1.1, s * 0.5, 0.0, 10), p, rot), Color(col.lerp(Color("#7ccf4a"), 0.5), a))
		"shrine":   # petals of the orange jungle flower
			ci.draw_colored_polygon(RegionsMore._move(Regions._ell(Vector2.ZERO, s * 0.9, s * 0.55, 0.0, 10), p, rot), Color(col.lerp(Color("#ff9a3a"), 0.4), a))
			ci.draw_circle(p, s * 0.25, Color(1, 0.9, 0.5, a))
		"plates":   # sand and tiny pebbles
			ci.draw_circle(p, s * 0.55, Color(col.lerp(Color("#e8c890"), 0.5), a))
			ci.draw_circle(p + Vector2(s * 0.6, -s * 0.3).rotated(rot), s * 0.3, Color(0.95, 0.85, 0.65, a))
		"pumpkintop":   # autumn leaves
			var leaf := PackedVector2Array([Vector2(0, -s * 1.1), Vector2(s * 0.7, -s * 0.2), Vector2(s * 0.35, s * 0.8), Vector2(-s * 0.35, s * 0.8), Vector2(-s * 0.7, -s * 0.2)])
			ci.draw_colored_polygon(RegionsMore._move(leaf, p, rot), Color(col.lerp(Color("#ff8a2a"), 0.5), a))
		_:   # chapters 15-30: a little four-point star in the world's spark color
			var sc := Color(col.lerp(Color(SPARK.get(kind, "#ffffff")), 0.5), a)
			var st := PackedVector2Array([Vector2(0, -s * 1.1), Vector2(s * 0.28, -s * 0.28), Vector2(s * 1.1, 0), Vector2(s * 0.28, s * 0.28),
				Vector2(0, s * 1.1), Vector2(-s * 0.28, s * 0.28), Vector2(-s * 1.1, 0), Vector2(-s * 0.28, -s * 0.28)])
			ci.draw_colored_polygon(RegionsMore._move(st, p, rot), sc)
			ci.draw_circle(p, s * 0.3, Color(1, 1, 1, a * 0.8))

# ---------- shelves ----------
## The painted shelf: the decorated ends keep their shape, the plain middle stretches to fit.
static func shelf(ci: CanvasItem, name: String, x: float, y: float, w: float, h: float) -> void:
	var base: String = Regions.cur().img
	var S: Dictionary = SHELF[name]
	var t := tex(base + "shelf.png")
	var ts := t.get_size()
	var k := h * 1.3 / 72.0
	var top := y - float(S.top) * k
	var hh := ts.y * k
	var sd := tex(base + "shadow.png")
	var sw := w * 0.96
	ci.draw_texture_rect(sd, Rect2(x + (w - sw) * 0.5, top + hh * 0.72, sw, sw * sd.get_size().y / sd.get_size().x), false, Color(1, 1, 1, 0.55))
	var E: float = S.end
	var mid := w - E * 2.0 * k
	if mid <= 0.0:
		ci.draw_texture_rect(t, Rect2(x, top, w, hh), false)
		return
	ci.draw_texture_rect_region(t, Rect2(x, top, E * k, hh), Rect2(0, 0, E, ts.y))
	ci.draw_texture_rect_region(t, Rect2(x + E * k - 0.5, top, mid + 1.0, hh), Rect2(E, 0, ts.x - E * 2.0, ts.y))
	ci.draw_texture_rect_region(t, Rect2(x + w - E * k, top, E * k, hh), Rect2(ts.x - E, 0, E, ts.y))

# ---------- the scenes' moving parts ----------
## Returns true when base is one of these worlds' picture folders (the map can draw other worlds than the current one).
static func live(ci: CanvasItem, base: String, W: float, H: float, t: float) -> bool:
	for n in NAMES:
		if base.ends_with("/%s/" % n):
			var c := RegionsMore._cover(W, H)
			match n:
				"treetop": _live_treetop(ci, base, c[0], c[1], t)
				"jungle": _live_jungle(ci, base, c[0], c[1], t)
				"dino": _live_dino(ci, base, c[0], c[1], t)
				"pumpkin": _live_pumpkin(ci, base, c[0], c[1], t)
				_: _live_parts(ci, base, n, c[0], c[1], t)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return true
	return false

## A sprite of width w (picture pixels) centered at p (picture pixels), turned by rot and flipped by fx.
static func _spr(ci: CanvasItem, tx: Texture2D, s: float, o: Vector2, p: Vector2, w: float, rot := 0.0, fx := 1.0, a := 1.0, pivot := Vector2(0.5, 0.5)) -> void:
	var sz := Vector2(w, w * tx.get_size().y / tx.get_size().x) * s
	ci.draw_set_transform(o + p * s, rot, Vector2(fx, 1.0))
	ci.draw_texture_rect(tx, Rect2(-sz * pivot, sz), false, Color(1, 1, 1, a))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Leaves drifting down across the picture, swaying as they fall.
static func _falling(ci: CanvasItem, tx: Texture2D, s: float, o: Vector2, t: float, n: int, w: float, speed: float, seed: int) -> void:
	for i in n:
		var per := (13.0 + _h(i, seed) * 6.0) / speed
		var u := fposmod(t / per + _h(i, seed + 1), 1.0)
		var x := 180.0 + _h(i, seed + 2) * 660.0 + sin(u * TAU * 2.0 + i) * 60.0
		var y := -60.0 + u * 1650.0
		var a := clampf(minf(u * 8.0, (1.0 - u) * 8.0), 0.0, 1.0) * 0.95
		_spr(ci, tx, s, o, Vector2(x, y), w * (0.8 + _h(i, seed + 3) * 0.4), sin(u * TAU * 1.5 + i) * 0.9, 1.0 if i % 2 == 0 else -1.0, a)

static func _live_treetop(ci: CanvasItem, base: String, s: float, o: Vector2, t: float) -> void:
	# the little basket rides the far rope line between the treehouses, then rests and rides back
	var bk := tex(base + "basket.png")
	var cyc := fposmod(t, 22.0)
	var u := smoothstep(2.0, 9.0, cyc) - smoothstep(13.0, 20.0, cyc)
	var bp := Vector2(250.0, 905.0).lerp(Vector2(790.0, 880.0), u)
	_spr(ci, bk, s, o, bp, 46.0, sin(t * 2.2) * 0.12 * (1.0 if (cyc > 2.0 and cyc < 20.0) else 0.3), 1.0, 0.9, Vector2(0.5, 0.0))
	# the rope swing under the left balcony sways in the breeze
	var sw := tex(base + "swing.png")
	_spr(ci, sw, s, o, Vector2(200.0, 600.0), 80.0, sin(t * 1.1) * 0.13, 1.0, 1.0, Vector2(0.5, 0.0))
	_falling(ci, tex(base + "leaf.png"), s, o, t, 3, 42.0, 1.0, 11)

static func _live_jungle(ci: CanvasItem, base: String, s: float, o: Vector2, t: float) -> void:
	# a liana hangs from the left pillar and sways
	var ln := tex(base + "liana.png")
	_spr(ci, ln, s, o, Vector2(215.0, 40.0), 95.0, sin(t * 0.9) * 0.08, 1.0, 1.0, Vector2(0.5, 0.0))
	# a toucan flies across the sky now and then, flapping
	var cyc := fposmod(t, 15.0)
	if cyc < 7.0:
		var u := cyc / 7.0
		var dir := 1.0 if int(t / 15.0) % 2 == 0 else -1.0
		var x := lerpf(80.0, 950.0, u) if dir > 0.0 else lerpf(950.0, 80.0, u)
		var flapv := 0.85 + 0.15 * sin(t * 12.0)
		var tc := tex(base + "toucan.png")
		var sz := Vector2(110.0, 110.0 * tc.get_size().y / tc.get_size().x) * s
		ci.draw_set_transform(o + Vector2(x, 300.0 + sin(u * PI * 3.0) * 25.0) * s, 0.0, Vector2(dir, flapv))
		ci.draw_texture_rect(tc, Rect2(-sz * 0.5, sz), false)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# a dragonfly darts about over the temple steps
	var df := tex(base + "dragonfly.png")
	var dp := Vector2(512.0 + 260.0 * sin(t * 0.37) + 30.0 * sin(t * 2.3), 1170.0 + 50.0 * sin(t * 0.61) + 15.0 * sin(t * 3.1))
	var dsz := Vector2(56.0, 56.0 * df.get_size().y / df.get_size().x) * s
	ci.draw_set_transform(o + dp * s, cos(t * 0.37) * 0.5, Vector2(1.0, 0.85 + 0.15 * absf(sin(t * 25.0))))
	ci.draw_texture_rect(df, Rect2(-dsz * 0.5, dsz), false, Color(1, 1, 1, 0.95))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _live_dino(ci: CanvasItem, base: String, s: float, o: Vector2, t: float) -> void:
	# a baby pterosaur glides across the sky, beating its wings now and then
	var cyc := fposmod(t, 18.0)
	if cyc < 9.0:
		var u := cyc / 9.0
		var dir := -1.0 if int(t / 18.0) % 2 == 0 else 1.0
		var x := lerpf(1000.0, 40.0, u) if dir < 0.0 else lerpf(40.0, 1000.0, u)
		var pt := tex(base + "ptero.png")
		var sz := Vector2(130.0, 130.0 * pt.get_size().y / pt.get_size().x) * s
		var beat := 1.0 if fmod(cyc, 3.0) > 1.2 else 0.8 + 0.2 * sin(t * 14.0)
		ci.draw_set_transform(o + Vector2(x, 330.0 + sin(u * PI * 2.0) * 40.0) * s, sin(u * PI * 2.0) * 0.08 * -dir, Vector2(-dir, beat))
		ci.draw_texture_rect(pt, Rect2(-sz * 0.5, sz), false)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# little puffs of sand rise from the big footprints, as if something just stepped there
	var du := tex(base + "dust.png")
	var spots := [Vector2(330.0, 1345.0), Vector2(650.0, 1380.0), Vector2(520.0, 1250.0)]
	for i in spots.size():
		var v := fposmod(t / 4.5 + i * 0.37, 1.0)
		if v < 0.45:
			var q := v / 0.45
			_spr(ci, du, s, o, spots[i] + Vector2(0, -q * 25.0), 70.0 + q * 50.0, 0.0, 1.0, sin(q * PI) * 0.7)

static func _live_pumpkin(ci: CanvasItem, base: String, s: float, o: Vector2, t: float) -> void:
	# a curly vine tendril waves from the pumpkins on the left
	var td := tex(base + "tendril.png")
	_spr(ci, td, s, o, Vector2(235.0, 1150.0), 85.0, sin(t * 1.2) * 0.12, 1.0, 1.0, Vector2(0.2, 1.0))
	# dandelion seeds drift up and across on the warm evening air
	var sd := tex(base + "seed.png")
	for i in 3:
		var per := 16.0 + _h(i, 5) * 6.0
		var u := fposmod(t / per + _h(i, 6), 1.0)
		var p := Vector2(lerpf(170.0, 880.0, u), 1000.0 - u * 500.0 - _h(i, 7) * 300.0 + sin(u * TAU * 2.0 + i) * 30.0)
		_spr(ci, sd, s, o, p, 34.0, sin(t * 1.5 + i) * 0.3, 1.0, clampf(minf(u * 6.0, (1.0 - u) * 6.0), 0.0, 1.0) * 0.9)
	_falling(ci, tex(base + "mleaf.png"), s, o, t, 4, 46.0, 1.1, 23)

## Chapters 15-30: each scene's three moving parts, from PARTS.
static func _live_parts(ci: CanvasItem, base: String, n: String, s: float, o: Vector2, t: float) -> void:
	var list: Array = PARTS.get(n, [])
	for k in list.size():
		var e: Array = list[k]
		var tx := tex(base + str(e[0]) + ".png")
		if tx == null:
			continue
		var w: float = e[2]
		var seed := 31 + k * 7 + n.length() * 3
		match str(e[1]):
			"fly":   # crosses the sky now and then, flapping a little
				var per := 17.0 + k * 3.0
				var cyc := fposmod(t + k * 5.0, per)
				var dur := 8.0 + w / 60.0
				if cyc < dur:
					var u := cyc / dur
					var dir := 1.0 if int((t + k * 5.0) / per) % 2 == 0 else -1.0
					var x := lerpf(-80.0, 1100.0, u) if dir > 0.0 else lerpf(1100.0, -80.0, u)
					var y := 260.0 + _h(int((t + k * 5.0) / per), seed) * 260.0 + sin(u * PI * 3.0) * 22.0
					var sz := Vector2(w, w * tx.get_size().y / tx.get_size().x) * s
					ci.draw_set_transform(o + Vector2(x, y) * s, sin(u * PI * 2.0) * 0.06, Vector2(dir, 0.92 + 0.08 * sin(t * 9.0)))
					ci.draw_texture_rect(tx, Rect2(-sz * 0.5, sz), false)
					ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"drift":   # two float slowly across, bobbing
				for i in 2:
					var per := 34.0 + _h(i, seed) * 12.0
					var u := fposmod(t / per + _h(i, seed + 1), 1.0)
					var dir := 1.0 if i == 0 else -1.0
					var x := lerpf(-120.0, 1144.0, u) if dir > 0.0 else lerpf(1144.0, -120.0, u)
					var y := 200.0 + _h(i, seed + 2) * 380.0 + sin(t * 0.8 + i * 2.0) * 18.0
					_spr(ci, tx, s, o, Vector2(x, y), w * (0.85 + _h(i, seed + 3) * 0.3), sin(t * 0.9 + i) * 0.12, dir, 0.92)
			"fall":
				_falling(ci, tx, s, o, t, 3, w, 1.0, seed)
			"rise":   # float up from the lower part of the scene and fade away
				for i in 3:
					var per := (11.0 + _h(i, seed) * 6.0)
					var u := fposmod(t / per + _h(i, seed + 1), 1.0)
					var x := 140.0 + _h(i, seed + 2) * 744.0 + sin(u * TAU + i) * 30.0
					var y := 1380.0 - u * 700.0 - _h(i, seed + 3) * 300.0
					var a := sin(u * PI) * 0.85
					_spr(ci, tx, s, o, Vector2(x, y), w * (0.8 + _h(i, seed + 4) * 0.4), sin(t * 0.7 + i) * 0.3, 1.0, a)
