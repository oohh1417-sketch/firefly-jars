class_name RegionsJourney
extends RefCounted
## The journey's new worlds (Hatem's 30-chapter plan, from the sea up to the black hole), drawn in
## code until their painted art arrives: Pirate Cove, Sandcastle Beach, Barnyard Farm, Tea Garden.
## Each has its own scene, things to sort, jar decoration, lid, shelf, sparks and helper.
## regions.gd hands these worlds to regions_more.gd, which hands them on to the functions here.

const NAMES := ["pirate", "beach", "farm", "tea"]
const ITEMS := ["chest", "beachball", "carrot", "teacup"]
const DECOS := ["rope", "pail", "gingham", "willow"]
const CAPS := ["tricorn", "turret", "hay", "teapot"]

static func _t() -> float:
	return Time.get_ticks_msec() / 1000.0

static func _a(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, c.a * a)

static func _ell(c: Vector2, rx: float, ry: float, rot := 0.0, n := 24) -> PackedVector2Array:
	return Regions._ell(c, rx, ry, rot, n)

static func _move(pts: PackedVector2Array, off: Vector2, rot := 0.0) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p in pts:
		o.append(p.rotated(rot) + off)
	return o

# ---------- the things to sort ----------
static func item(ci: CanvasItem, kind: String, p: Vector2, r: float, col: Color, flap: float, A: float, ph: float) -> bool:
	r *= {"chest": 1.2, "beachball": 1.2, "carrot": 1.3, "teacup": 1.25}.get(kind, 1.0)   # fill the jar like the other worlds' things
	var ol := Color(0.12, 0.08, 0.06, 0.4 * A)
	var lw: float = maxf(1.0, r * 0.07)
	match kind:
		"chest":   # a little treasure chest, its lid lifting now and then to show the gold
			if RegionsMore.art_of("pirate") != "":   # Hatem's painted chest, tinted
				RegionsMore.img_thing(ci, RegionsMore.art_of("pirate"), p, r, col, A, Vector2(1.75, 1.75 * 246.0 / 300.0), sin(flap * 0.1 + ph) * 0.05)
				return true
			ci.draw_set_transform(p, sin(flap * 0.1 + ph) * 0.05, Vector2.ONE)
			var body := Regions._rr(Rect2(-r * 0.72, -r * 0.1, r * 1.44, r * 0.72), r * 0.08)
			Regions._shape(ci, body, _a(col, A), ol, lw)
			var open := maxf(0.0, sin(flap * 0.05 + ph * 1.7)) * r * 0.12
			ci.draw_colored_polygon(Regions._rr(Rect2(-r * 0.6, -r * 0.14 - open * 0.5, r * 1.2, r * 0.1 + open * 0.5), r * 0.04), Color(1, 0.85, 0.3, A))
			var lid := Regions._arc(Vector2(0, -r * 0.12 - open), r * 0.74, r * 0.42, PI, TAU, 16)
			lid.append(Vector2(r * 0.74, -r * 0.08 - open))
			lid.append(Vector2(-r * 0.74, -r * 0.08 - open))
			Regions._shape(ci, lid, _a(col.lightened(0.18), A), ol, lw)
			for sx in [-0.42, 0.42]:
				ci.draw_rect(Rect2(r * sx - r * 0.07, -r * 0.5 - open, r * 0.14, r * 1.1 + open), Color(0.95, 0.75, 0.25, A))
			ci.draw_colored_polygon(Regions._rr(Rect2(-r * 0.12, -r * 0.16, r * 0.24, r * 0.28), r * 0.05), Color(1, 0.84, 0.3, A))
			ci.draw_circle(Vector2(0, -r * 0.03), r * 0.045, Color(0.35, 0.2, 0.05, A))
			ci.draw_colored_polygon(_ell(Vector2(-r * 0.35, -r * 0.38 - open), r * 0.16, r * 0.06, -0.2), Color(1, 1, 1, 0.35 * A))
		"beachball":
			if RegionsMore.art_of("beach") != "":   # Hatem's painted beach ball, tinted
				RegionsMore.img_thing(ci, RegionsMore.art_of("beach"), p, r, col, A, Vector2(1.75, 1.75 * 306.0 / 300.0), sin(flap * 0.1 + ph) * 0.15)
				return true   # a striped beach ball that spins as it bobs
			var rot := flap * 0.03 + ph
			Regions._shape(ci, _ell(p, r * 0.72, r * 0.72), Color(1, 1, 1, A), ol, lw)
			for k in 3:
				var a0 := rot + k * TAU / 3.0
				var seg := PackedVector2Array([p])
				for s in 9:
					var a := a0 + s * (PI / 3.0) / 8.0
					seg.append(p + Vector2(cos(a), sin(a) * 0.98) * r * 0.7)
				ci.draw_colored_polygon(seg, _a(col, A))
			ci.draw_circle(p, r * 0.16, Color(1, 1, 1, A))
			ci.draw_arc(p, r * 0.72, 0, TAU, 32, ol, lw, true)
			ci.draw_colored_polygon(_ell(p + Vector2(-r * 0.3, -r * 0.32), r * 0.16, r * 0.09, -0.6), Color(1, 1, 1, 0.55 * A))
		"carrot":   # a carrot (in every color) with a leafy green top that sways
			if RegionsMore.art_of("farm") != "":   # Hatem's painted carrot, tinted, lying on its side with its leaves kept green
				RegionsMore.img_thing(ci, RegionsMore.art_of("farm"), p, r, col, A, RegionsMore.ITEM_SZ.farm, -PI * 0.5 + 0.3 + sin(flap * 0.08 + ph) * 0.05)
				return true
			ci.draw_set_transform(p, 0.35 + sin(flap * 0.08 + ph) * 0.06, Vector2.ONE)
			for k in 3:   # the leaves fan out from the top end
				var a := PI + (k - 1) * 0.5 + sin(flap * 0.15 + k) * 0.08
				var lc := Vector2(-r * 0.62, 0) + Vector2(cos(a), sin(a)) * r * 0.3
				Regions._shape(ci, _ell(lc, r * 0.3, r * 0.1, a), Color(0.3, 0.7, 0.25, A), Color(0.12, 0.35, 0.1, 0.5 * A), lw * 0.8)
			var body := PackedVector2Array([Vector2(-r * 0.62, -r * 0.3)])
			Regions._quad(body[0], Vector2(r * 0.2, -r * 0.22), Vector2(r * 0.8, 0), body, 8)
			Regions._quad(Vector2(r * 0.8, 0), Vector2(r * 0.2, r * 0.22), Vector2(-r * 0.62, r * 0.3), body, 8)
			Regions._quad(Vector2(-r * 0.62, r * 0.3), Vector2(-r * 0.75, 0), Vector2(-r * 0.62, -r * 0.3), body, 6)
			Regions._shape(ci, body, _a(col, A), ol, lw)
			for k in 3:
				var x := -r * 0.3 + k * r * 0.28
				var hh := r * (0.2 - k * 0.05)
				ci.draw_line(Vector2(x, -hh), Vector2(x + r * 0.06, -hh * 0.3), _a(col.darkened(0.3), A), maxf(1.0, r * 0.05), true)
			ci.draw_colored_polygon(_ell(Vector2(-r * 0.2, -r * 0.12), r * 0.3, r * 0.06, -0.1), Color(1, 1, 1, 0.35 * A))
		"teacup":   # a teacup on its saucer, with a curl of steam
			if RegionsMore.art_of("tea") != "":   # Hatem's painted teacup, tinted
				RegionsMore.img_thing(ci, RegionsMore.art_of("tea"), p, r, col, A, RegionsMore.ITEM_SZ.tea, sin(flap * 0.1 + ph) * 0.05)
				return true
			var sc := p + Vector2(0, r * 0.48)
			Regions._shape(ci, _ell(sc, r * 0.82, r * 0.16), Color(1, 1, 1, A), ol, lw)
			ci.draw_arc(sc, r * 0.6, 0.2, PI - 0.2, 12, _a(col, 0.7 * A), maxf(1.0, r * 0.05), true)
			var cup := PackedVector2Array([Vector2(-r * 0.6, -r * 0.2)])
			Regions._quad(Vector2(-r * 0.6, -r * 0.2), Vector2(-r * 0.55, r * 0.42), Vector2(0, r * 0.44), cup, 8)
			Regions._quad(Vector2(0, r * 0.44), Vector2(r * 0.55, r * 0.42), Vector2(r * 0.6, -r * 0.2), cup, 8)
			cup = _move(cup, p)
			ci.draw_arc(p + Vector2(r * 0.66, r * 0.05), r * 0.17, -PI * 0.6, PI * 0.6, 12, _a(col.darkened(0.15), A), maxf(1.5, r * 0.09), true)
			Regions._shape(ci, cup, _a(col, A), ol, lw)
			ci.draw_colored_polygon(_ell(p + Vector2(0, -r * 0.2), r * 0.6, r * 0.13), Color(0.55, 0.3, 0.12, A))
			ci.draw_line(p + Vector2(-r * 0.5, r * 0.05), p + Vector2(r * 0.5, r * 0.05), Color(1, 1, 1, 0.75 * A), maxf(1.0, r * 0.06), true)
			for k in 3:
				ci.draw_circle(p + Vector2(-r * 0.3 + k * r * 0.3, r * 0.05), r * 0.05, _a(col.lightened(0.5), A))
			var u := fmod(flap * 0.02 + ph * 0.3, 1.0)
			var st := PackedVector2Array()
			for k in 7:
				var v := k / 6.0
				st.append(p + Vector2(sin(v * 5.0 + u * 6.0) * r * 0.12, -r * 0.3 - v * r * 0.55))
			ci.draw_polyline(st, Color(1, 1, 1, 0.5 * A * (1.0 - u * 0.5)), maxf(1.0, r * 0.06), true)
		_:
			return false
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true

# ---------- jars ----------
static func back(ci: CanvasItem, r: Rect2, deco: String, jar: PackedVector2Array) -> void:
	var top := r.position.y
	var bot := r.end.y
	match deco:
		"rope":
			Regions._grad_poly(ci, jar, [[0.0, Color(0.3, 0.75, 0.9, 0.0)], [1.0, Color(0.15, 0.55, 0.8, 0.22)]], top, bot)
		"pail":
			Regions._grad_poly(ci, jar, [[0.0, Color(1, 0.95, 0.8, 0.0)], [0.75, Color(1, 0.9, 0.6, 0.04)], [1.0, Color(1, 0.85, 0.5, 0.28)]], top, bot)
		"gingham":
			Regions._grad_poly(ci, jar, [[0.0, Color(1, 1, 0.9, 0.04)], [1.0, Color(1, 0.95, 0.7, 0.16)]], top, bot)
		"willow":
			Regions._grad_poly(ci, jar, [[0.0, Color(0.85, 0.9, 1.0, 0.06)], [1.0, Color(0.7, 0.8, 1.0, 0.2)]], top, bot)

static func deco(ci: CanvasItem, r: Rect2, deco: String, corked: bool) -> void:
	var x := r.position.x
	var w := r.size.x
	var top := r.position.y
	var bot := r.end.y
	var t := _t()
	var ph := x * 0.05
	var thin: float = maxf(1.0, w * 0.025)
	match deco:
		"rope":   # a twisted rope at the neck, with a little anchor charm swinging from it
			var y := top + w * 0.08
			ci.draw_line(Vector2(x - w * 0.02, y), Vector2(x + w * 1.02, y), Color("#c89a5a"), w * 0.09, true)
			for k in 9:
				var xx := x + w * (0.02 + k * 0.12)
				ci.draw_line(Vector2(xx, y - w * 0.04), Vector2(xx + w * 0.06, y + w * 0.04), Color("#8a6232"), maxf(1.0, w * 0.022), true)
			var sw := sin(t * 1.8 + ph) * 0.18
			var hook := Vector2(x + w * 0.82, y + w * 0.03)
			var ac := hook + Vector2(sin(sw), cos(sw)) * w * 0.2
			ci.draw_line(hook, ac, Color("#8a6232"), thin, true)
			var ac2 := Color("#d9b04a")
			ci.draw_arc(ac + Vector2(0, -w * 0.02), w * 0.035, 0, TAU, 10, ac2, thin, true)
			ci.draw_line(ac, ac + Vector2(sin(sw), cos(sw)) * w * 0.16, ac2, maxf(1.5, w * 0.035), true)
			var foot := ac + Vector2(sin(sw), cos(sw)) * w * 0.16
			ci.draw_arc(foot + Vector2(0, -w * 0.06), w * 0.08, PI * 0.15, PI * 0.85, 8, ac2, maxf(1.5, w * 0.035), true)
			ci.draw_colored_polygon(_ell(Vector2(x + w * 0.5, bot + w * 0.04), w * 0.6, w * 0.07), Color(0.2, 0.5, 0.75, 0.2))
		"pail":   # a bucket-stripe band at the neck, damp sand in the bottom and a tiny spade
			var band := Rect2(x + w * 0.02, top - w * 0.02, w * 0.96, w * 0.12)
			Regions._bar(ci, band, w * 0.04, [[0.0, Color("#3aa8ff")], [1.0, Color("#1a78d0")]], Color(0.05, 0.25, 0.5, 0.6), thin)
			for k in 5:
				ci.draw_rect(Rect2(x + w * (0.08 + k * 0.18), top, w * 0.07, w * 0.08), Color(1, 1, 1, 0.85))
			var sand := PackedVector2Array([Vector2(x + w * 0.06, bot - w * 0.04)])
			Regions._quad(sand[0], Vector2(x + w * 0.3, bot - w * 0.16), Vector2(x + w * 0.55, bot - w * 0.1), sand, 6)
			Regions._quad(Vector2(x + w * 0.55, bot - w * 0.1), Vector2(x + w * 0.8, bot - w * 0.05), Vector2(x + w * 0.94, bot - w * 0.12), sand, 6)
			sand.append(Vector2(x + w * 0.92, bot))
			sand.append(Vector2(x + w * 0.08, bot))
			ci.draw_colored_polygon(sand, Color(0.98, 0.84, 0.55, 0.85))
			var sp := Vector2(x + w * 0.96, bot - w * 0.05)
			ci.draw_line(sp, sp + Vector2(w * 0.12, -w * 0.42), Color("#ff6a3a"), maxf(1.5, w * 0.04), true)
			ci.draw_colored_polygon(_move(PackedVector2Array([Vector2(-w * 0.06, 0), Vector2(w * 0.06, 0), Vector2(w * 0.04, w * 0.12), Vector2(0, w * 0.15), Vector2(-w * 0.04, w * 0.12)]), sp + Vector2(-w * 0.01, -w * 0.06), -0.28), Color("#ff6a3a"))
			ci.draw_colored_polygon(Regions._star(Vector2(x + w * 0.12, bot - w * 0.06), w * 0.09, w * 0.04), Color("#ff9f6a"))
		"gingham":   # a red and white checked cloth tied over the neck with twine
			var cl := Rect2(x - w * 0.04, top - w * 0.04, w * 1.08, w * 0.16)
			ci.draw_colored_polygon(Regions._rr(cl, w * 0.04), Color("#fff6ee"))
			for i in 9:
				for j in 2:
					if (i + j) % 2 == 0:
						ci.draw_rect(Rect2(cl.position.x + i * cl.size.x / 9.0, cl.position.y + j * cl.size.y / 2.0, cl.size.x / 9.0, cl.size.y / 2.0), Color("#e2403a"))
			for sx in [-1.0, 1.0]:
				var e := Vector2(x + w * 0.5 + sx * w * 0.54, top + w * 0.1)
				ci.draw_colored_polygon(PackedVector2Array([e + Vector2(-sx * w * 0.06, -w * 0.02), e + Vector2(sx * w * 0.03, w * 0.12), e + Vector2(-sx * w * 0.1, w * 0.1)]), Color("#e2403a"))
			ci.draw_line(Vector2(x, top + w * 0.11), Vector2(x + w, top + w * 0.11), Color("#c8a060"), maxf(1.5, w * 0.03), true)
			var bow := Vector2(x + w * 0.24, top + w * 0.11)
			for sx in [-1.0, 1.0]:
				ci.draw_arc(bow + Vector2(sx * w * 0.05, 0), w * 0.045, 0, TAU, 10, Color("#c8a060"), thin, true)
			ci.draw_line(bow, bow + Vector2(-w * 0.03, w * 0.14 + sin(t * 2.0 + ph) * w * 0.01), Color("#c8a060"), thin, true)
			ci.draw_line(bow, bow + Vector2(w * 0.04, w * 0.12), Color("#c8a060"), thin, true)
		"willow":   # blue and white china: a gold rim, a painted blue band and a blue-sprig pattern
			var rim := Rect2(x + w * 0.02, top - w * 0.02, w * 0.96, w * 0.1)
			Regions._bar(ci, rim, w * 0.04, [[0.0, Color("#ffffff")], [1.0, Color("#dfe6f5")]], Color(0.75, 0.6, 0.2, 0.8), thin)
			ci.draw_line(Vector2(x + w * 0.05, top + w * 0.07), Vector2(x + w * 0.95, top + w * 0.07), Color("#d9b04a"), thin, true)
			for k in 4:
				var c := Vector2(x + w * (0.17 + k * 0.22), top + w * 0.03)
				ci.draw_arc(c, w * 0.04, PI, TAU, 8, Color("#2a5ab8"), thin, true)
			for k in 2:
				var c := Vector2(x + w * (0.2 + k * 0.6), top + r.size.y * (0.45 + k * 0.2))
				ci.draw_arc(c, w * 0.08, -PI * 0.2, PI * 1.1, 12, Color(0.16, 0.35, 0.72, 0.45), thin, true)
				for s in 3:
					var a := -PI * 0.2 + s * 0.6
					ci.draw_colored_polygon(_ell(c + Vector2(cos(a), sin(a)) * w * 0.11, w * 0.035, w * 0.018, a), Color(0.16, 0.35, 0.72, 0.45))
			Regions._bar(ci, Rect2(x + w * 0.1, bot - w * 0.05, w * 0.8, w * 0.08), w * 0.03, [[0.0, Color("#ffffff")], [1.0, Color("#c9d4ee")]], Color(0.16, 0.35, 0.72, 0.6), thin)

# ---------- shelves ----------
static func shelf(ci: CanvasItem, name: String, x: float, y: float, w: float, h: float, rng: RandomNumberGenerator) -> void:
	var t := _t()
	match name:
		"pirate":   # a ship's plank with nails, and a rope hanging along it
			Regions._bar(ci, Rect2(x, y, w, h), h * 0.2, [[0.0, Color("#b07a44")], [1.0, Color("#6a4222")]], Color(0.25, 0.14, 0.06, 0.7), 1.5)
			ci.draw_line(Vector2(x + 4, y + h * 0.5), Vector2(x + w - 4, y + h * 0.5), Color(0.35, 0.2, 0.08, 0.4), 1.0, true)
			var nx := x + 10.0
			while nx < x + w - 6:
				ci.draw_circle(Vector2(nx, y + h * 0.3), maxf(1.2, h * 0.08), Color("#3a2a1a"))
				nx += 46.0
			var rope := PackedVector2Array()
			for k in 25:
				var u := k / 24.0
				rope.append(Vector2(x + w * u, y + h * 1.1 + sin(u * PI * 3.0) * h * 0.35 + sin(t + u * 6.0) * 1.0))
			ci.draw_polyline(rope, Color("#c89a5a"), maxf(2.0, h * 0.18), true)
		"beach":   # a ledge of packed sand with shells and a starfish
			var top := Regions._rr(Rect2(x, y, w, h * 1.1), h * 0.4)
			Regions._grad_poly(ci, top, [[0.0, Color("#ffe6ac")], [1.0, Color("#e0b56a")]], y, y + h * 1.1)
			for k in int(w / 14.0):
				ci.draw_circle(Vector2(x + rng.randf() * w, y + h * (0.3 + rng.randf() * 0.6)), 0.9, Color(0.75, 0.55, 0.3, 0.6))
			for k in 3:
				var c := Vector2(x + w * (0.15 + k * 0.35), y + h * 0.2)
				ci.draw_colored_polygon(Regions._arc(c, h * 0.35, h * 0.3, PI, TAU, 10), Color("#ffc4b0") if k % 2 == 0 else Color("#fff1e2"))
			ci.draw_colored_polygon(Regions._star(Vector2(x + w * 0.88, y + h * 0.35), h * 0.45, h * 0.2), Color("#ff8a5a"))
		"farm":   # a wooden fence rail with posts
			Regions._bar(ci, Rect2(x, y, w, h * 0.8), h * 0.15, [[0.0, Color("#e9c48a")], [1.0, Color("#b0834a")]], Color(0.35, 0.22, 0.08, 0.6), 1.5)
			var px := x + 6.0
			while px < x + w:
				ci.draw_colored_polygon(Regions._rr(Rect2(px - h * 0.2, y - h * 0.1, h * 0.4, h * 1.5), h * 0.08), Color("#a87a42"))
				ci.draw_line(Vector2(px - h * 0.08, y + h * 0.3), Vector2(px - h * 0.08, y + h * 1.2), Color(0.35, 0.22, 0.08, 0.4), 1.0)
				px += 90.0
			for k in 4:
				ci.draw_line(Vector2(x + w * (0.1 + k * 0.25), y + h * 0.85), Vector2(x + w * (0.12 + k * 0.25), y + h * 1.3), Color("#d9c060"), 1.3, true)
		"tea":   # a table edge with a white lace cloth
			Regions._bar(ci, Rect2(x, y, w, h * 0.9), h * 0.2, [[0.0, Color("#ffffff")], [1.0, Color("#e6e2f0")]], Color(0.6, 0.55, 0.7, 0.5), 1.2)
			var k := 0
			var sx := x
			var lace := h * 0.5
			while sx < x + w:
				ci.draw_colored_polygon(Regions._arc(Vector2(sx + lace * 0.5, y + h * 0.9), lace * 0.5, lace * 0.6, 0, PI, 8), Color("#ffffff"))
				ci.draw_circle(Vector2(sx + lace * 0.5, y + h * 1.15), lace * 0.12, Color(0.85, 0.82, 0.92))
				sx += lace
				k += 1

# ---------- lids ----------
static func cap_shape(ci: CanvasItem, kind: String, cx: float, yb: float, w: float, A: float) -> void:
	var ol: float = maxf(1.0, w * 0.022)
	var t := _t()
	if kind in ["tricorn", "turret", "hay", "teapot"] and Regions.cur().has("img"):   # the painted cork / sandcastle
		RegionsMore.img_lid(ci, cx, yb, w, A)
		return
	match kind:
		"tricorn":   # a captain's three-cornered hat with gold trim and a feather
			var brim := PackedVector2Array([Vector2(cx - w * 0.56, yb - w * 0.12)])
			Regions._quad(brim[0], Vector2(cx, yb + w * 0.08), Vector2(cx + w * 0.56, yb - w * 0.12), brim, 10)
			Regions._quad(Vector2(cx + w * 0.56, yb - w * 0.12), Vector2(cx + w * 0.3, yb - w * 0.2), Vector2(cx, yb - w * 0.4), brim, 8)
			Regions._quad(Vector2(cx, yb - w * 0.4), Vector2(cx - w * 0.3, yb - w * 0.2), Vector2(cx - w * 0.56, yb - w * 0.12), brim, 8)
			ci.draw_colored_polygon(brim, _a(Color("#2a2438"), A))
			ci.draw_polyline(Regions._closed(brim), _a(Color("#e8c25a"), A), maxf(1.5, w * 0.035), true)
			var fl := PackedVector2Array([Vector2(cx + w * 0.18, yb - w * 0.26)])
			Regions._quad(fl[0], Vector2(cx + w * 0.45, yb - w * (0.6 + sin(t * 2.0) * 0.03)), Vector2(cx + w * 0.62, yb - w * 0.52), fl, 8)
			Regions._quad(Vector2(cx + w * 0.62, yb - w * 0.52), Vector2(cx + w * 0.4, yb - w * 0.4), Vector2(cx + w * 0.18, yb - w * 0.26), fl, 8)
			ci.draw_colored_polygon(fl, _a(Color("#ff5a6a"), A))
			ci.draw_circle(Vector2(cx, yb - w * 0.2), w * 0.07, _a(Color("#ffffff"), A))
			ci.draw_circle(Vector2(cx - w * 0.025, yb - w * 0.21), w * 0.015, _a(Color("#2a2438"), A))
			ci.draw_circle(Vector2(cx + w * 0.025, yb - w * 0.21), w * 0.015, _a(Color("#2a2438"), A))
		"turret":   # a sandcastle tower with battlements and a little flag
			var bw := w * 0.92
			var tw := w * 0.6
			ci.draw_colored_polygon(Regions._rr(Rect2(cx - bw * 0.5, yb - w * 0.12, bw, w * 0.14), w * 0.03), _a(Color("#e6bf74"), A))
			var tower := PackedVector2Array([Vector2(cx - tw * 0.5, yb - w * 0.1), Vector2(cx - tw * 0.44, yb - w * 0.42), Vector2(cx + tw * 0.44, yb - w * 0.42), Vector2(cx + tw * 0.5, yb - w * 0.1)])
			Regions._grad_poly(ci, tower, [[0.0, _a(Color("#ffe2a0"), A)], [1.0, _a(Color("#e0b060"), A)]], cx - tw * 0.5, cx + tw * 0.5, false)
			for k in 3:
				ci.draw_colored_polygon(Regions._rr(Rect2(cx - tw * 0.44 + k * tw * 0.34, yb - w * 0.52, tw * 0.2, w * 0.12), w * 0.02), _a(Color("#f2cf88"), A))
			ci.draw_colored_polygon(Regions._arc(Vector2(cx, yb - w * 0.1), w * 0.08, w * 0.14, PI, TAU, 10), _a(Color("#8a6232"), A))
			var fp := Vector2(cx, yb - w * 0.52)
			ci.draw_line(fp, fp + Vector2(0, -w * 0.22), _a(Color("#8a6232"), A), maxf(1.0, w * 0.02), true)
			var fw := sin(t * 5.0) * w * 0.03
			ci.draw_colored_polygon(PackedVector2Array([fp + Vector2(0, -w * 0.22), fp + Vector2(w * 0.16, -w * 0.18 + fw), fp + Vector2(0, -w * 0.13)]), _a(Color("#ff5a4a"), A))
			for k in 6:
				ci.draw_circle(Vector2(cx - tw * 0.3 + (k % 3) * tw * 0.3, yb - w * (0.2 + (k / 3) * 0.1)), w * 0.012, Color(0.7, 0.5, 0.25, 0.6 * A))
		"hay":   # a round hay bale tied with string
			var hb := Rect2(cx - w * 0.5, yb - w * 0.34, w, w * 0.36)
			ci.draw_colored_polygon(Regions._rr(hb, w * 0.14), _a(Color("#e8c45a"), A))
			for k in 9:
				var xx := hb.position.x + w * (0.08 + k * 0.105)
				ci.draw_line(Vector2(xx, hb.position.y + w * 0.05), Vector2(xx + w * 0.03, hb.end.y - w * 0.04), Color(0.7, 0.5, 0.12, 0.6 * A), maxf(1.0, w * 0.015), true)
			for sx in [-0.22, 0.22]:
				ci.draw_line(Vector2(cx + w * sx, hb.position.y), Vector2(cx + w * sx, hb.end.y), _a(Color("#b04a2a"), A), maxf(1.5, w * 0.03), true)
			for k in 3:
				var a := -0.6 + k * 0.6 + sin(t * 1.5 + k) * 0.08
				var b := Vector2(cx + w * (-0.3 + k * 0.3), hb.position.y + w * 0.02)
				ci.draw_line(b, b + Vector2(sin(a), -cos(a)) * w * 0.12, Color(0.85, 0.65, 0.2, A), maxf(1.0, w * 0.015), true)
		"teapot":   # a teapot's lid: a china dome with a rose knob
			var dome := Regions._arc(Vector2(cx, yb - w * 0.04), w * 0.46, w * 0.28, PI, TAU, 18)
			Regions._grad_poly(ci, dome, [[0.0, _a(Color("#ffffff"), A)], [1.0, _a(Color("#d6def2"), A)]], yb - w * 0.32, yb - w * 0.04)
			ci.draw_polyline(Regions._closed(dome), _a(Color("#2a5ab8"), A), ol, true)
			ci.draw_colored_polygon(Regions._rr(Rect2(cx - w * 0.52, yb - w * 0.08, w * 1.04, w * 0.1), w * 0.04), _a(Color("#ffffff"), A))
			ci.draw_line(Vector2(cx - w * 0.48, yb - w * 0.03), Vector2(cx + w * 0.48, yb - w * 0.03), _a(Color("#d9b04a"), A), maxf(1.0, w * 0.02), true)
			for k in 3:
				ci.draw_arc(Vector2(cx - w * 0.22 + k * w * 0.22, yb - w * 0.16), w * 0.05, 0, PI, 8, _a(Color("#2a5ab8"), A), maxf(1.0, w * 0.018), true)
			var kn := Vector2(cx, yb - w * 0.38)
			ci.draw_circle(kn, w * 0.08, _a(Color("#ff8fb0"), A))
			ci.draw_arc(kn, w * 0.045, 0, TAU, 10, _a(Color("#e0507a"), A), maxf(1.0, w * 0.02), true)
			var u := fmod(t * 0.4, 1.0)
			ci.draw_circle(kn + Vector2(w * 0.12 + sin(u * 6.0) * w * 0.03, -w * (0.06 + u * 0.25)), w * (0.03 + u * 0.04), Color(1, 1, 1, 0.5 * (1.0 - u) * A))

# ---------- sparks ----------
static func particle(ci: CanvasItem, kind: String, p: Vector2, col: Color, s: float, a: float, rot: float) -> void:
	match kind:
		"tricorn":   # gold coins
			ci.draw_colored_polygon(_ell(p, s * 0.9 * absf(cos(rot * 2.0)) + s * 0.1, s * 0.9), Color(1, 0.82, 0.3, a))
		"turret":   # sand grains
			ci.draw_circle(p, s * 0.5, Color(0.95, 0.8, 0.5, a))
		"hay":   # bits of straw
			ci.draw_line(p - Vector2(cos(rot), sin(rot)) * s, p + Vector2(cos(rot), sin(rot)) * s, Color(0.92, 0.75, 0.3, a), maxf(1.0, s * 0.3), true)
		"teapot":   # little hearts of steam
			ci.draw_circle(p + Vector2(-s * 0.3, 0), s * 0.35, Color(col.lerp(Color.WHITE, 0.6), a))
			ci.draw_circle(p + Vector2(s * 0.3, 0), s * 0.35, Color(col.lerp(Color.WHITE, 0.6), a))
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.62, s * 0.1), p + Vector2(s * 0.62, s * 0.1), p + Vector2(0, s * 0.75)]), Color(col.lerp(Color.WHITE, 0.6), a))

# ---------- scenes ----------
static func _sun(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	Art.glow(ci, c, r * 4.0, col, 0.45)
	ci.draw_circle(c, r, col)

static func _sea(ci: CanvasItem, W: float, H: float, y: float, t: float, c0: Color, c1: Color) -> void:
	var p := PackedVector2Array()
	var x := 0.0
	while x <= W + 8:
		p.append(Vector2(x, y + sin(x / 30.0 + t * 1.2) * 3.0))
		x += 8.0
	var top := p.duplicate()
	p.append(Vector2(W, H))
	p.append(Vector2(0, H))
	Regions._grad_poly(ci, p, [[0.0, c0], [1.0, c1]], y, H)
	ci.draw_polyline(top, Color(1, 1, 1, 0.5), 2.0, true)

static func sky(ci: CanvasItem, T: Dictionary, W: float, H: float) -> void:
	Art.vgradient(ci, Rect2(0, 0, W, H), Color(T.sky[0]), Color(T.sky[1]), Color(T.sky[2]), 0.55)
	var k := W / 360.0
	match T.name:
		"pirate":
			_sun(ci, Vector2(W * 0.78, H * 0.12), 26.0 * k, Color("#fff1b0"))
			Regions._puff(ci, W * 0.2, H * 0.1, W / 420.0, Color(1, 1, 1, 0.85))
		"beach":
			_sun(ci, Vector2(W * 0.2, H * 0.1), 30.0 * k, Color("#fff6c0"))
			Regions._puff(ci, W * 0.7, H * 0.16, W / 460.0, Color(1, 1, 1, 0.9))
		"farm":
			_sun(ci, Vector2(W * 0.82, H * 0.1), 28.0 * k, Color("#fff0a0"))
			Regions._puff(ci, W * 0.25, H * 0.14, W / 400.0, Color(1, 1, 1, 0.9))
		"tea":
			_sun(ci, Vector2(W * 0.15, H * 0.12), 24.0 * k, Color("#fff4f8"))
			for c in [[0.6, 0.08], [0.9, 0.2]]:
				Regions._puff(ci, W * c[0], H * c[1], W / 520.0, Color(1, 0.94, 0.97, 0.85))

static func land(ci: CanvasItem, T: Dictionary, W: float, H: float) -> void:
	var k: float = minf(1.5, W / 360.0)
	match T.name:
		"pirate":
			# an island with a palm tree on the left, and a treasure flag on the sand
			var isl := Regions._arc(Vector2(W * 0.12, H * 0.8), W * 0.3, H * 0.07, PI, TAU, 20)
			ci.draw_colored_polygon(isl, Color(T.hills[0]))
			var tr := PackedVector2Array([Vector2(W * 0.1, H * 0.76)])
			Regions._quad(tr[0], Vector2(W * 0.06, H * 0.68), Vector2(W * 0.12, H * 0.6), tr, 8)
			ci.draw_polyline(tr, Color("#8a5a2a"), 7.0 * k, true)
			for a in [-2.6, -2.0, -1.2, -0.5]:
				var tip := Vector2(W * 0.12, H * 0.6) + Vector2(cos(a), sin(a) + 0.6) * 46.0 * k
				var fr := PackedVector2Array([Vector2(W * 0.12, H * 0.6)])
				Regions._quad(fr[0], Vector2(W * 0.12, H * 0.6) + Vector2(cos(a), sin(a) - 0.2) * 30.0 * k, tip, fr, 8)
				ci.draw_polyline(fr, Color("#2f9e4a"), 6.0 * k, true)
		"beach":
			Regions._hill(ci, W, H, H * 0.86, H * 0.012, 2.0, 0.4, T.hills[0])
			# a sandcastle on the right
			var bx := W * 0.82
			var by := H * 0.88
			ci.draw_colored_polygon(Regions._rr(Rect2(bx - 34 * k, by - 30 * k, 68 * k, 32 * k), 3), Color("#f0c878"))
			for sx in [-1.0, 1.0]:
				ci.draw_colored_polygon(Regions._rr(Rect2(bx + sx * 28 * k - 9 * k, by - 50 * k, 18 * k, 50 * k), 2), Color("#e6b865"))
			ci.draw_colored_polygon(Regions._arc(Vector2(bx, by), 8 * k, 13 * k, PI, TAU, 8), Color("#b98a4a"))
			# a striped towel on the left
			var tw := Rect2(W * 0.05, H * 0.9, W * 0.24, H * 0.03)
			for i in 6:
				ci.draw_rect(Rect2(tw.position.x + i * tw.size.x / 6.0, tw.position.y, tw.size.x / 6.0, tw.size.y), Color("#ff6a7a") if i % 2 == 0 else Color("#ffffff"))
		"farm":
			Regions._hill(ci, W, H, H * 0.7, H * 0.025, 2.0, 1.0, T.hills[0])
			# the red barn
			var bx := W * 0.18
			var by := H * 0.74
			var bw := 90.0 * k
			ci.draw_rect(Rect2(bx - bw * 0.5, by - bw * 0.6, bw, bw * 0.6), Color("#d8433a"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(bx - bw * 0.58, by - bw * 0.58), Vector2(bx, by - bw * 0.98), Vector2(bx + bw * 0.58, by - bw * 0.58)]), Color("#8a2a24"))
			ci.draw_rect(Rect2(bx - bw * 0.16, by - bw * 0.36, bw * 0.32, bw * 0.36), Color("#fff6ee"))
			ci.draw_line(Vector2(bx - bw * 0.16, by - bw * 0.36), Vector2(bx + bw * 0.16, by), Color("#d8433a"), 3.0 * k)
			ci.draw_line(Vector2(bx + bw * 0.16, by - bw * 0.36), Vector2(bx - bw * 0.16, by), Color("#d8433a"), 3.0 * k)
			Regions._hill(ci, W, H, H * 0.8, H * 0.02, 3.0, 2.0, T.hills[1])
			# rows of crops
			for i in 5:
				var y := H * (0.84 + i * 0.03)
				ci.draw_line(Vector2(0, y), Vector2(W, y + 6), Color(0.35, 0.55, 0.2, 0.5), 3.0 * k, true)
			Regions._hill(ci, W, H, H * 0.97, H * 0.008, 5.0, 0.6, T.hills[2])
		"tea":
			Regions._hill(ci, W, H, H * 0.76, H * 0.02, 3.0, 0.3, T.hills[0])
			# a white gazebo on the right
			var gx := W * 0.8
			var gy := H * 0.8
			var gw := 80.0 * k
			for sx in [-0.4, 0.0, 0.4]:
				ci.draw_rect(Rect2(gx + gw * sx - 3 * k, gy - gw * 0.7, 6 * k, gw * 0.7), Color("#ffffff"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(gx - gw * 0.6, gy - gw * 0.68), Vector2(gx, gy - gw * 1.05), Vector2(gx + gw * 0.6, gy - gw * 0.68)]), Color("#ffd2e0"))
			ci.draw_colored_polygon(Regions._rr(Rect2(gx - gw * 0.56, gy - gw * 0.02, gw * 1.12, gw * 0.08), 3), Color("#f4eef8"))
			# round hedges
			Regions._hill(ci, W, H, H * 0.86, H * 0.02, 4.0, 1.4, T.hills[1])
			for i in 6:
				var c := Vector2(W * (0.05 + i * 0.18), H * 0.86)
				ci.draw_circle(c, 18.0 * k, Color(T.hills[2]))
				ci.draw_circle(c + Vector2(-5, -6) * k, 4.0 * k, Color("#ff9fc0"))
			Regions._hill(ci, W, H, H * 0.93, H * 0.006, 5.0, 2.1, T.hills[1])

static var _petals: Array = []

static func live(ci: CanvasItem, T: Dictionary, W: float, H: float, t: float, part: String) -> void:
	var k: float = minf(1.5, W / 360.0)
	match T.name:
		"pirate":
			if part == "sky":
				_sea(ci, W, H, H * 0.62, t, Color(T.hills[2]), Color("#0e5a8a"))
				# the pirate ship rocking out at sea
				var sp := Vector2(W * 0.68, H * 0.62 + sin(t * 1.1) * 3.0)
				var rk := sin(t * 1.1) * 0.05
				var hull := _move(PackedVector2Array([Vector2(-60, -10), Vector2(60, -14), Vector2(44, 12), Vector2(-46, 12)]), sp, rk)
				for i in hull.size():
					hull[i] = sp + (hull[i] - sp) * k
				ci.draw_colored_polygon(hull, Color("#5a3820"))
				var mast := sp + Vector2(sin(rk), -cos(rk)) * 0.0
				ci.draw_line(mast, mast + Vector2(sin(rk), -cos(rk)) * 90.0 * k, Color("#4a2e18"), 3.0 * k, true)
				for s in 2:
					var c := mast + Vector2(sin(rk), -cos(rk)) * (36.0 + s * 34.0) * k
					var bil := sin(t * 2.0) * 3.0
					ci.draw_colored_polygon(_move(PackedVector2Array([Vector2(-30, -16) * k, Vector2(30, -16) * k, Vector2(26 + bil, 14) * k, Vector2(-26 + bil, 14) * k]), c, rk), Color("#fff6e6"))
				var top := mast + Vector2(sin(rk), -cos(rk)) * 90.0 * k
				ci.draw_colored_polygon(PackedVector2Array([top, top + Vector2(22 * k, 4 * k + sin(t * 4.0) * 2.0), top + Vector2(0, 11 * k)]), Color("#2a2438"))
				ci.draw_circle(top + Vector2(8 * k, 5 * k), 2.5 * k, Color.WHITE)
				# seagulls
				for i in 3:
					var u := fmod(t * 0.04 + i * 0.37, 1.3) - 0.15
					var g := Vector2(u * W, H * (0.2 + i * 0.07) + sin(t * 1.5 + i) * 8.0)
					var fl := sin(t * 6.0 + i * 2.0) * 5.0 * k
					ci.draw_polyline(PackedVector2Array([g + Vector2(-10 * k, -fl), g, g + Vector2(10 * k, -fl)]), Color(1, 1, 1, 0.9), 2.0 * k, true)
		"beach":
			if part == "sky":
				_sea(ci, W, H, H * 0.66, t, Color(T.hills[2]), Color("#1a8ac0"))
				# a sailboat far away
				var bx := fmod(t * 6.0, W + 80) - 40
				var by := H * 0.66 + sin(t) * 1.5
				ci.draw_colored_polygon(PackedVector2Array([Vector2(bx - 14 * k, by - 3), Vector2(bx + 14 * k, by - 3), Vector2(bx + 9 * k, by + 4), Vector2(bx - 9 * k, by + 4)]), Color("#ffffff"))
				ci.draw_colored_polygon(PackedVector2Array([Vector2(bx, by - 30 * k), Vector2(bx, by - 5), Vector2(bx + 14 * k, by - 5)]), Color("#ff6a7a"))
			else:
				# waves washing up on the sand
				for i in 3:
					var u := fmod(t * 0.25 + i * 0.33, 1.0)
					var y := H * (0.84 - 0.03 * sin(u * PI))
					var p := PackedVector2Array()
					var x := 0.0
					while x <= W:
						p.append(Vector2(x, y + sin(x / 26.0 + i) * 3.0))
						x += 10.0
					ci.draw_polyline(p, Color(1, 1, 1, 0.5 * sin(u * PI)), 2.0, true)
		"farm":
			if part == "sky":
				# a windmill turning on the hill
				var c := Vector2(W * 0.84, H * 0.56)
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0) * k, c + Vector2(10, 0) * k, c + Vector2(18, 110) * k, c + Vector2(-18, 110) * k]), Color("#f4ece0"))
				for b in 4:
					var a := t * 0.8 + b * PI * 0.5
					var d := Vector2(cos(a), sin(a))
					ci.draw_colored_polygon(PackedVector2Array([c + d * 6 * k + d.orthogonal() * 4 * k, c + d * 62 * k + d.orthogonal() * 4 * k, c + d * 62 * k + d.orthogonal() * 16 * k, c + d * 14 * k + d.orthogonal() * 14 * k]), Color("#c84a3a"))
				ci.draw_circle(c, 6 * k, Color("#7a3a2a"))
				for i in 2:
					Regions._puff(ci, fmod(t * 4.0 + i * W * 0.6, W + 160) - 80, H * (0.22 + i * 0.1), W / 560.0, Color(1, 1, 1, 0.8))
			else:
				# butterflies over the crops
				for i in 2:
					var p := Vector2(W * (0.3 + i * 0.35) + sin(t * 0.7 + i) * 40.0, H * (0.8 + i * 0.04) + sin(t * 1.3 + i * 2.0) * 14.0)
					var f := absf(sin(t * 10.0 + i))
					for sx in [-1.0, 1.0]:
						ci.draw_colored_polygon(_ell(p + Vector2(sx * 5.0 * f, 0) * k, 5.0 * f * k + 0.5, 6.0 * k), Color("#ffd23a") if i == 0 else Color("#ff9fd0"))
		"tea":
			if part == "sky":
				if _petals.is_empty():
					var rng := RandomNumberGenerator.new()
					rng.seed = 77
					for i in 14:
						_petals.append([rng.randf(), rng.randf(), 0.03 + rng.randf() * 0.04, rng.randf() * TAU])
				for pt in _petals:
					var u: float = fmod(pt[1] + t * pt[2], 1.0)
					var p := Vector2(fmod(pt[0] + sin(t * 0.5 + pt[3]) * 0.05 + 1.0, 1.0) * W, u * H)
					ci.draw_colored_polygon(_ell(p, 4.0 * k, 2.2 * k, t * 1.5 + pt[3]), Color(1, 0.72, 0.82, 0.8))

# ---------- helpers that mend a cracked jar ----------
const HELPER_COL := {"pirate": "#ffe08a", "beach": "#e0f4ff", "farm": "#ffd6e0", "tea": "#fff0f6"}

static func helper(ci: CanvasItem, n: String, p: Vector2, r: float, flap: float, left: bool) -> void:
	var f := -1.0 if left else 1.0
	var wy := 0.35 + 0.65 * absf(sin(flap))
	if Regions.cur().has("img"):   # the painted parrot, in its four poses
		RegionsMore.img_crab(ci, p, r, flap, left)
		return
	match n:
		"pirate":   # a parrot in a red bandana
			Art.glow(ci, p, r * 3.0, Color("#ffe08a"), 0.4)
			for sx in [-1.0, 1.0]:
				ci.draw_colored_polygon(_ell(p + Vector2(sx * r * 0.55, -r * 0.15), r * 0.6 * wy, r * 0.28, sx * 0.5), Color("#2a9e4a"))
				ci.draw_colored_polygon(_ell(p + Vector2(sx * r * 0.75, -r * 0.12), r * 0.25 * wy, r * 0.12, sx * 0.5), Color("#3a7ae0"))
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.12, r * 0.4), p + Vector2(r * 0.12, r * 0.4), p + Vector2(0, r * 0.95)]), Color("#ffd23a"))
			ci.draw_colored_polygon(_ell(p, r * 0.48, r * 0.6), Color("#e63a3a"))
			ci.draw_colored_polygon(_ell(p + Vector2(0, r * 0.15), r * 0.3, r * 0.35), Color("#ffb03a"))
			var bd := Regions._arc(p + Vector2(0, -r * 0.3), r * 0.46, r * 0.32, PI, TAU, 12)
			ci.draw_colored_polygon(bd, Color("#2a5ab8"))
			for k in 3:
				ci.draw_circle(p + Vector2(-r * 0.2 + k * r * 0.2, -r * 0.45), r * 0.05, Color.WHITE)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(f * r * 0.4, -r * 0.42), p + Vector2(f * r * 0.7, -r * 0.55), p + Vector2(f * r * 0.62, -r * 0.3)]), Color("#2a5ab8"))
			Regions._eyes(ci, p + Vector2(0, -r * 0.12), r * 0.1, f)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.1, -r * 0.0), p + Vector2(r * 0.1, -r * 0.0), p + Vector2(f * r * 0.05, r * 0.22)]), Color("#3a3030"))
		"beach":   # a seal pup balancing a ball on its nose
			Art.glow(ci, p, r * 3.0, Color("#e0f4ff"), 0.4)
			var body := _ell(p + Vector2(0, r * 0.15), r * 0.55, r * 0.7)
			ci.draw_colored_polygon(body, Color("#9aaab8"))
			ci.draw_colored_polygon(_ell(p + Vector2(0, r * 0.3), r * 0.32, r * 0.42), Color("#d6e0ea"))
			for sx in [-1.0, 1.0]:
				ci.draw_colored_polygon(_ell(p + Vector2(sx * r * 0.55, r * 0.35), r * 0.28 * wy + 0.5, r * 0.12, sx * 0.6), Color("#7f909e"))
			Regions._eyes(ci, p + Vector2(0, -r * 0.25), r * 0.1, f)
			ci.draw_circle(p + Vector2(0, -r * 0.08), r * 0.08, Color("#2a2a34"))
			for sx in [-1.0, 1.0]:
				ci.draw_line(p + Vector2(sx * r * 0.08, -r * 0.05), p + Vector2(sx * r * 0.32, -r * 0.1), Color(1, 1, 1, 0.8), maxf(1.0, r * 0.03), true)
			var bc := p + Vector2(sin(flap * 0.3) * r * 0.08, -r * 0.88)
			ci.draw_circle(bc, r * 0.26, Color.WHITE)
			ci.draw_colored_polygon(Regions._arc(bc, r * 0.26, r * 0.26, flap * 0.2, flap * 0.2 + 1.2, 8) + PackedVector2Array([bc]), Color("#ff5a6a"))
			ci.draw_colored_polygon(Regions._arc(bc, r * 0.26, r * 0.26, flap * 0.2 + 2.1, flap * 0.2 + 3.3, 8) + PackedVector2Array([bc]), Color("#3aa8ff"))
		"farm":   # a fluffy baby lamb with little wings (Hatem: no pigs anywhere in the game)
			Art.glow(ci, p, r * 3.0, Color("#ffd6e0"), 0.4)
			for sx in [-1.0, 1.0]:
				ci.draw_colored_polygon(_ell(p + Vector2(sx * r * 0.5, -r * 0.5), r * 0.35 * wy, r * 0.2, sx * 0.6), Color(1, 1, 1, 0.85))
				ci.draw_rect(Rect2(p.x + sx * r * 0.3 - r * 0.07, p.y + r * 0.35, r * 0.14, r * 0.3 + sin(flap + sx) * r * 0.04), Color("#4a3a36"))
			for k in 7:   # the woolly cloud of a body
				var a := TAU * k / 7.0
				ci.draw_circle(p + Vector2(cos(a) * r * 0.42, sin(a) * r * 0.3), r * 0.3, Color("#fbf6ee"))
			ci.draw_colored_polygon(_ell(p, r * 0.55, r * 0.42), Color("#fffaf2"))
			var hc := p + Vector2(f * r * 0.42, -r * 0.18)
			for sx in [-1.0, 1.0]:   # floppy ears
				ci.draw_colored_polygon(_ell(hc + Vector2(sx * r * 0.26, -r * 0.02), r * 0.16, r * 0.07, sx * 0.4), Color("#5a4640"))
			ci.draw_colored_polygon(_ell(hc, r * 0.24, r * 0.26), Color("#5a4640"))
			ci.draw_circle(hc + Vector2(0, -r * 0.24), r * 0.13, Color("#fffaf2"))
			for sx in [-1.0, 1.0]:
				ci.draw_circle(hc + Vector2(sx * r * 0.09, -r * 0.03), r * 0.05, Color.WHITE)
				ci.draw_circle(hc + Vector2(sx * r * 0.09 + f * r * 0.015, -r * 0.03), r * 0.028, Color("#1a1430"))
			ci.draw_circle(hc + Vector2(0, r * 0.12), r * 0.03, Color("#ff9fb4"))
		"tea":   # a hedgehog with a flower on its spines
			Art.glow(ci, p, r * 3.0, Color("#fff0f6"), 0.4)
			var sp := PackedVector2Array()
			for k in 15:
				var a := PI * (0.9 + k * 1.2 / 14.0)
				var rr := r * (0.78 if k % 2 == 0 else 0.6)
				sp.append(p + Vector2(cos(a), sin(a)) * rr)
			sp.append(p + Vector2(r * 0.4, r * 0.3))
			ci.draw_colored_polygon(sp, Color("#8a5a3a"))
			ci.draw_colored_polygon(_ell(p + Vector2(f * r * 0.15, r * 0.12), r * 0.48, r * 0.38), Color("#f2d6b0"))
			ci.draw_circle(p + Vector2(f * r * 0.55, r * 0.12), r * 0.07, Color("#3a2a2a"))
			Regions._eyes(ci, p + Vector2(f * r * 0.2, -r * 0.02), r * 0.075, f)
			for sx in [-1.0, 1.0]:
				ci.draw_circle(p + Vector2(sx * r * 0.22, r * 0.5 + sin(flap + sx) * r * 0.05), r * 0.09, Color("#c89a7a"))
			var fl := p + Vector2(-f * r * 0.25, -r * 0.55)
			for k in 5:
				var a := k * TAU / 5.0 + flap * 0.05
				ci.draw_circle(fl + Vector2(cos(a), sin(a)) * r * 0.1, r * 0.08, Color("#ff9fc0"))
			ci.draw_circle(fl, r * 0.06, Color("#ffd23a"))
