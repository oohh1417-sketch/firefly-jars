extends Control
## The chapter map: a winding firefly trail with one glowing stone per level, climbing
## through each chapter's scene (level 1 at the bottom). Opens when the player taps Play.
## Same map as the web version (web/firefly-jars.html: drawMap).

signal play_requested
signal replay_requested(lv: int)   # an older, finished stone was tapped: play that level again

const NUM_FONT := preload("res://fonts/Baloo2-ExtraBold.woff2")
const NAME_FONT := preload("res://fonts/Baloo2-Bold.woff2")

var scroll := 0.0
var _vel := 0.0
var _drag := {}
var _anim := {}
var _burst: Array = []
var _banner := {}
var _now := 0.0
var _flap := 0.0
var _flies: Array = []
var _stars := {}   # chapter -> star list
## Each chapter's moving parts live on their own layer behind the trail and stones, so they can fade:
## they fade in while that chapter fills a good part of the screen and fade out smoothly as you scroll
## away (Hatem, 2026-12-03). Two chapters can show theirs at once while both are on screen.
var _bg: Control
var _live := {}    # chapter -> its moving-parts layer
var _alpha := {}   # chapter -> how visible its moving parts are now (0..1)
const LIVE_FADE := 1.6   # per second
var _stone_tex := {}   # Hatem's painted level stones (kept here so they stay loaded)

func _pic(name: String) -> Texture2D:
	if not _stone_tex.has(name):
		var path := "res://art/map/%s.png" % name
		_stone_tex[name] = load(path) if ResourceLoader.exists(path) else null
	return _stone_tex[name]

## Draw a painted stone of radius rr; false when the picture is missing.
func _stone_pic(name: String, p: Vector2, rr: float) -> bool:
	var tx := _pic(name)
	if tx == null:
		return false
	draw_texture_rect(tx, Rect2(p - Vector2(rr, rr), Vector2(rr, rr) * 2.0), false)
	return true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for i in 14:
		_flies.append({"x": rng.randf(), "y": rng.randf(), "a": rng.randf() * TAU, "b": rng.randf() * TAU, "s": 0.4 + rng.randf() * 0.6, "c": i % 7})
	_bg = _layer()
	_bg.draw.connect(_draw_bg)

func _layer() -> Control:
	var c := Control.new()
	c.show_behind_parent = true   # under the map's own drawing (trail, signs, stones), in the order added
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	return c

## How much of chapter i's band is on screen, as a share of the screen.
func _on_screen(G: Dictionary, i: int) -> float:
	var y0: float = band_top(G, i) - scroll
	var y1: float = y0 + G.band
	return maxf(0.0, minf(y1, size.y) - maxf(y0, 0.0)) / maxf(1.0, size.y)

func _fade_live(G: Dictionary, delta: float) -> void:
	for i in G.n:
		var want := 1.0 if _on_screen(G, i) > 0.3 else 0.0
		var a: float = _alpha.get(i, 0.0)
		a = move_toward(a, want, delta * LIVE_FADE)
		_alpha[i] = a
		if a > 0.0 and not _live.has(i):
			var L := _layer()
			L.clip_contents = true
			L.draw.connect(_draw_live.bind(L, i))
			_live[i] = L
		if _live.has(i):
			var L: Control = _live[i]
			L.visible = a > 0.0
			# the layer covers just this chapter's band, so its moving parts never spill into the next scene
			var bh: float = G.band + (maxf(0.0, scroll + size.y - G.total) + 4.0 if i == 0 else 0.0)
			L.set_anchors_preset(Control.PRESET_TOP_LEFT)
			L.position = Vector2(0, band_top(G, i) - scroll)
			L.size = Vector2(G.W, bh)
			L.modulate.a = a * a * (3.0 - 2.0 * a)   # eased
			if L.visible:
				L.queue_redraw()

func _draw_live(L: Control, i: int) -> void:
	var G := geom()
	var T: Dictionary = Art.THEMES[i % Art.THEMES.size()]
	var bh: float = G.band + (maxf(0.0, scroll + size.y - G.total) + 4.0 if i == 0 else 0.0)
	Scenes.live(L, T, G.W, bh, _now, "sky")
	Scenes.live(L, T, G.W, bh, _now, "ground")

## Layout: each chapter is one band; stones fill its top, its sign sits at the bottom where you enter it.
func geom() -> Dictionary:
	var W := size.x
	var step := roundf(clampf(W * 0.2, 62.0, 200.0))
	var sign_h := roundf(step * 1.3)
	var band := step * 10.0 + sign_h
	var n: int = Save.LAST_LEVEL / 10   # only this version's chapters; a "coming soon" sign sits above the last
	return {"W": W, "step": step, "sign": sign_h, "band": band, "n": n, "total": band * n, "r": step * 0.27}

func band_top(G: Dictionary, i: int) -> float:
	return (G.n - 1 - i) * G.band

func stop_pos(G: Dictionary, lv: int) -> Vector2:
	var i := (lv - 1) / 10
	var j := (lv - 1) % 10
	return Vector2(G.W * (0.5 + 0.3 * sin((lv - 1) * 0.8)), band_top(G, i) + (9 - j + 0.5) * G.step)

func _clamp(G: Dictionary, y: float) -> float:
	return clampf(y, -280.0, G.total - size.y + 280.0)   # room above the last chapter for "coming soon"

func _centre(G: Dictionary, lv: int) -> float:
	return _clamp(G, stop_pos(G, lv).y - size.y * 0.55)

static func chapter_name(i: int) -> String:
	var name: String = TranslationServer.translate(Art.CHAPTERS[i % Art.CHAPTERS.size()])
	if i >= Art.CHAPTERS.size():
		name += " %d" % (i / Art.CHAPTERS.size() + 1)
	return name

func new_chapter_waiting() -> bool:
	return not Save.all_done() and Art.chapter_of(Save.level).num > maxi(1, Save.map_ch)

## Called each time the map opens. Returns true when a new chapter opening is celebrated.
func open() -> bool:
	var G := geom()
	_vel = 0.0
	_anim = {}
	_burst = []
	_banner = {}
	_drag = {}
	var ch: int = Art.chapter_of(Save.shown_level()).num
	if Save.map_ch == 0:
		Save.map_ch = ch
		Save.save_game()
	if ch > Save.map_ch and Save.level > 1:
		# a chapter was just finished: start at the old chapter's last stone, then climb to the new one
		scroll = _centre(G, Save.level - 1)
		_anim = {"from": scroll, "to": _centre(G, Save.level), "t0": _now + 0.7, "dur": 1.5, "ch": ch - 1}
		Save.map_ch = ch
		Save.save_game()
		return true
	scroll = _centre(G, Save.shown_level())
	return false

func _celebrate(i: int) -> void:
	var G := geom()
	var sy: float = band_top(G, i) + G.step * 10.0 + G.sign * 0.5
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for k in 46:
		var a := rng.randf() * TAU
		var v: float = (80.0 + rng.randf() * 220.0) * G.W / 390.0
		_burst.append({"p": Vector2(G.W * 0.5 + cos(a) * 30.0, sy), "v": Vector2(cos(a) * v, sin(a) * v - 80.0), "life": 0.0, "max": 1.0 + rng.randf() * 0.8, "c": Art.COLORS[k % 7]})
	_banner = {"ch": i, "t0": _now}
	Sound.play("unlock")
	Analytics.log_event("chapter_open", {"chapter": i + 1})

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_now += delta
	_flap += 0.3
	var G := geom()
	if not _anim.is_empty():
		var k := clampf((_now - _anim.t0) / _anim.dur, 0.0, 1.0)
		var e := 2.0 * k * k if k < 0.5 else 1.0 - pow(-2.0 * k + 2.0, 2.0) / 2.0
		scroll = lerpf(_anim.from, _anim.to, e)
		if k >= 1.0:
			var ch: int = _anim.get("ch", -1)
			_anim = {}
			if ch >= 0:
				_celebrate(ch)
	elif _drag.is_empty() and absf(_vel) > 1.0:
		scroll += _vel * delta
		_vel *= pow(0.93, delta * 60.0)
	scroll = _clamp(G, scroll)
	_fade_live(G, delta)
	_bg.queue_redraw()
	for b in _burst:
		b.life += delta
		b.p += b.v * delta
		b.v.y += 60.0 * delta
	_burst = _burst.filter(func(b): return b.life < b.max)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed:
				_anim = {}
				_vel = 0.0
				scroll += -60.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 60.0
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_drag = {"y0": mb.position.y, "x0": mb.position.x, "s0": scroll, "ly": mb.position.y, "lt": _now, "moved": 0.0}
			_vel = 0.0
			_anim = {}
		elif not _drag.is_empty():
			var d := _drag
			_drag = {}
			if _now - d.lt > 0.12:
				_vel = 0.0
			if d.moved < 14.0:
				_vel = 0.0
				var G := geom()
				var tap := mb.position + Vector2(0, scroll)
				if not Save.all_done() and stop_pos(G, Save.level).distance_to(tap) < G.r * 1.8:
					play_requested.emit()
				else:
					var lv := _stone_at(G, tap)
					if Save.can_replay(lv):
						replay_requested.emit(lv)
		accept_event()
	elif event is InputEventMouseMotion and not _drag.is_empty():
		var mm := event as InputEventMouseMotion
		var d := _drag
		d.moved = max(d.moved, absf(mm.position.y - d.y0) + absf(mm.position.x - d.x0))
		scroll = d.s0 - (mm.position.y - d.y0)
		var dt: float = max(0.001, _now - d.lt)
		_vel = _vel * 0.5 + (-(mm.position.y - d.ly) / dt) * 0.5
		d.ly = mm.position.y
		d.lt = _now
		accept_event()

## The finished stone under a tap (map coordinates), or 0. Only the nearest stone within reach counts.
func _stone_at(G: Dictionary, tap: Vector2) -> int:
	var best := 0
	var best_d: float = G.r * 1.5
	var i := clampi(int((G.total - tap.y) / G.band), 0, G.n - 1)   # the chapter band under the tap, and its neighbours
	for c in range(maxi(0, i - 1), mini(G.n, i + 2)):
		for j in 10:
			var lv := c * 10 + j + 1
			var d := stop_pos(G, lv).distance_to(tap)
			if d < best_d:
				best_d = d
				best = lv
	return best

func _star_list(i: int, W: float, H: float) -> Array:
	if not _stars.has(i):
		var rng := RandomNumberGenerator.new()
		rng.seed = i * 97 + 13
		var l := []
		for k in 70:
			l.append([rng.randf() * W, rng.randf() * H * 0.7, 0.6 + rng.randf() * 1.4, 0.25 + rng.randf() * 0.5])
		_stars[i] = l
	return _stars[i]

func _draw_bg() -> void:
	var G := geom()
	var W: float = G.W
	var H := size.y
	var k_scale := W / 390.0
	var C := _bg
	C.draw_rect(Rect2(Vector2.ZERO, size), Color("#050716"))
	for i in _visible(G):
		var T: Dictionary = Art.THEMES[i % Art.THEMES.size()]
		var y0: float = band_top(G, i) - scroll
		if _stars.size() > 40:
			_stars.clear()
		# the first chapter reaches below the map's end too, so its scene fills the screen behind the Play button
		var bh: float = G.band + (maxf(0.0, scroll + H - G.total) + 4.0 if i == 0 else 0.0)
		C.draw_set_transform(Vector2(0, y0))
		Scenes.sky(C, T, W, bh, false)
		for s in ([] if T.has("custom") else _star_list(i, W, G.band)):
			C.draw_rect(Rect2(s[0], s[1], s[2] * k_scale, s[2] * k_scale), Color(1, 0.98, 0.9, s[3]))
		Scenes.land(C, T, W, bh)
		C.draw_set_transform(Vector2.ZERO)

func _visible(G: Dictionary) -> Array:
	var vis: Array = []
	var H := size.y
	for i in range(maxi(0, G.n - 1 - int(floor((scroll + H) / G.band))), mini(G.n - 1, G.n - 1 - int(floor(scroll / G.band))) + 1):
		vis.append(i)
	return vis

func _draw() -> void:
	var G := geom()
	var W: float = G.W
	var H := size.y
	var t := _now
	var cur := Save.level
	var cur_ch := (cur - 1) / 10
	var k_scale := W / 390.0
	var vis := _visible(G)
	for i in vis:   # chapters not reached yet are dimmed, over their scene and its moving parts
		if i > cur_ch:
			draw_rect(Rect2(0, band_top(G, i) - scroll, W, G.band), Color(0.016, 0.024, 0.063, 0.45))
	for i in vis:   # soften the seam between two scenes
		var y0: float = band_top(G, i) - scroll
		var a := Color(0.012, 0.016, 0.047, 0.0)
		var b := Color(0.012, 0.016, 0.047, 0.45)
		var h1 := 70.0 * k_scale
		var h2 := 90.0 * k_scale
		draw_polygon(PackedVector2Array([Vector2(0, y0 - h1), Vector2(W, y0 - h1), Vector2(W, y0), Vector2(0, y0)]), PackedColorArray([a, a, b, b]))
		draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(W, y0), Vector2(W, y0 + h2), Vector2(0, y0 + h2)]), PackedColorArray([b, b, a, a]))
	# the trail: dotted, golden where you've been
	var lo: int = maxi(1, vis[0] * 10 - 1)
	var hi: int = mini((vis[vis.size() - 1] + 1) * 10 + 1, Save.LAST_LEVEL)
	var pts: Array = []
	for lv in range(lo, hi + 1):
		pts.append([lv, stop_pos(G, lv) - Vector2(0, scroll)])
	for k in pts.size() - 1:
		var a: Vector2 = pts[k][1]
		var b: Vector2 = pts[k + 1][1]
		var lit: bool = pts[k + 1][0] <= cur
		var my := (a.y + b.y) * 0.5
		var gap := 14.0 * k_scale
		var steps := 40
		var prev := a
		var run := gap   # dots evenly spaced along the curve
		for s in steps + 1:
			var p := a.bezier_interpolate(Vector2(a.x, my), Vector2(b.x, my), b, float(s) / steps)
			run += p.distance_to(prev)
			prev = p
			if run < gap:
				continue
			run = 0.0
			if lit:
				Art.glow(self, p, 7.0 * k_scale, Color("#ffc83c"), 0.35)
				draw_circle(p, 3.0 * k_scale, Color(1, 0.85, 0.23, 0.9))
			else:
				draw_circle(p, 2.5 * k_scale, Color(0.78, 0.84, 1, 0.28))
	# chapter signs
	for i in vis:
		var T: Dictionary = Art.THEMES[i % Art.THEMES.size()]
		var c := Vector2(W * 0.5, band_top(G, i) - scroll + G.step * 10.0 + G.sign * 0.5)
		var w: float = min(W * 0.8, 330.0 * k_scale)
		var h: float = G.sign * 0.62
		var locked: bool = i > cur_ch
		var done: bool = i < cur_ch
		if not _banner.is_empty() and _banner.ch == i:
			var bl: float = max(0.0, 1.0 - (_now - _banner.t0) / 2.6)
			Art.glow(self, c, w * 0.8, Color(T.glow), 0.5 * bl)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.047, 0.055, 0.118, 0.82) if locked else Color(0.04, 0.055, 0.14, 0.78)
		sb.border_color = Color(0.63, 0.67, 0.78, 0.3) if locked else Color(Color(T.glow), 0.75)
		sb.set_border_width_all(int(max(2.0, 2.0 * k_scale)))
		sb.set_corner_radius_all(int(16 * k_scale))
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)))
		var fs1 := int(h * 0.2)
		var fs2 := int(h * 0.34)
		draw_string(NUM_FONT, Vector2(c.x - w * 0.5, c.y - h * 0.2 + fs1 * 0.35), I18n.up(I18n.t("Chapter {0}", [i + 1])), HORIZONTAL_ALIGNMENT_CENTER, w, fs1, Color(0.67, 0.7, 0.82, 0.55) if locked else Color(0.78, 0.82, 0.94, 0.85))
		draw_string(NAME_FONT, Vector2(c.x - w * 0.5, c.y + h * 0.17 + fs2 * 0.35), chapter_name(i), HORIZONTAL_ALIGNMENT_CENTER, w, fs2, Color(0.78, 0.8, 0.88, 0.5) if locked else Color("#fff6d0"))
		if locked:
			_lock(Vector2(c.x - w * 0.5 + h * 0.45, c.y), h * 0.38, Color(0.75, 0.78, 0.88, 0.6))
		if done:
			var cc := Vector2(c.x + w * 0.5 - h * 0.42, c.y)
			draw_circle(cc, h * 0.2, Color("#7dff6b"))
			draw_polyline(PackedVector2Array([cc + Vector2(-h * 0.08, 0), cc + Vector2(-h * 0.02, h * 0.07), cc + Vector2(h * 0.09, -h * 0.08)]), Color("#0a2a10"), max(2.0, 2.5 * k_scale))
	# the stones
	var r: float = G.r
	for e in pts:
		var lv: int = e[0]
		var p: Vector2 = e[1]
		if p.y < -r * 3.0 or p.y > H + r * 3.0:
			continue
		var T: Dictionary = Art.THEMES[((lv - 1) / 10) % Art.THEMES.size()]
		var hard := Puzzle.is_hard(lv)
		var ext := Puzzle.is_extreme(lv)
		var num_col: Color
		var won_before := lv != cur and Save.stars_of(lv) > 0   # won earlier (e.g. in the TestFlight unlock)
		if lv < cur or won_before:
			Art.glow(self, p, r * 2.4, Color(T.glow), 0.3)
			if not _stone_pic("stone_done", p, r * 1.08):
				draw_circle(p, r, Color("#ff6b4a") if ext else (Color("#ff8fc8") if hard else Color("#ffb830")))
				draw_circle(p - Vector2(r, r) * 0.12, r * 0.82, Color("#ffb39c") if ext else (Color("#ffc8e4") if hard else Color("#ffd36a")))
				draw_circle(p - Vector2(r, r) * 0.25, r * 0.45, Color(1, 0.97, 0.8, 0.6))
			num_col = Color("#3a2205")
		elif lv == cur:
			var pu := 0.5 + 0.5 * sin(t * 3.0)
			Art.glow(self, p, r * (3.0 + pu), Color("#ffd93b"), 0.55)
			draw_arc(p, r * (1.25 + 0.15 * pu), 0, TAU, 48, Color(1, 0.94, 0.7, 0.35 + 0.4 * pu), 3.0 * k_scale, true)
			if _stone_pic("stone_current", p, r * 1.2):
				num_col = Color("#fffaf0")
			else:
				draw_circle(p, r * 1.12, Color("#ff3b2e") if ext else (Color("#ff5ca8") if hard else Color("#ffd93b")))
				draw_circle(p - Vector2(r, r) * 0.15, r * 0.85, Color("#ff8a70") if ext else (Color("#ff9fcf") if hard else Color("#ffec8a")))
				draw_circle(p - Vector2(r, r) * 0.3, r * 0.42, Color(1, 1, 1, 0.75))
				num_col = Color("#3a2205")
		else:
			if ext:
				Art.glow(self, p, r * 1.8, Color("#ff3b2e"), 0.22 + 0.08 * sin(t * 2.0 + lv))
			# open (playable, not won yet) is the wooden token; locked is the grey pebble
			var open_lv := lv <= Save.TEST_ALL_LEVELS
			if _stone_pic("stone_open" if open_lv else "stone_locked", p, r * 1.05):
				num_col = Color("#fff3da") if open_lv else Color(0.22, 0.27, 0.36, 0.85)
			else:
				draw_circle(p, r, Color(T.get("stone", "#101633e0")))
				draw_arc(p, r, 0, TAU, 40, Color(1, 0.35, 0.24, 0.7) if ext else (Color(1, 0.47, 0.75, 0.55) if hard else Color(0.78, 0.84, 1, 0.25)), (2.5 if ext else 2.0) * k_scale, true)
				num_col = Color(0.78, 0.82, 0.94, 0.6)
		var fs := int(r * (0.72 if lv >= 100 else 0.85))
		draw_string(NUM_FONT, Vector2(p.x - r * 1.5, p.y + fs * 0.36), str(lv), HORIZONTAL_ALIGNMENT_CENTER, r * 3.0, fs, num_col)
		var crown_tex := Art.painted_icon("crown")
		if ext and crown_tex != null:   # Hatem's painted crown marks each Extreme level (the chapter's last)
			var cw := r * 1.25
			var ch := cw * float(crown_tex.get_height()) / float(crown_tex.get_width())
			draw_texture_rect(crown_tex, Rect2(p.x - cw * 0.5, p.y - r * 0.82 - ch, cw, ch), false)
		elif ext:   # a small gold crown marks each Extreme level (the chapter's last)
			var w := r * 0.8
			var h := w * 0.62
			var cy := p.y - r * 1.05
			# three soft points with a little glowing orb on each, sitting on a darker band (same as the web crown)
			var bh := h * 0.26
			var b := cy + h * 0.5
			var tips := [Vector2(p.x - w * 0.5, cy - h * 0.32), Vector2(p.x, cy - h * 0.54), Vector2(p.x + w * 0.5, cy - h * 0.32)]
			var crown := PackedVector2Array([Vector2(p.x - w * 0.46, b - bh), tips[0] + Vector2(w * 0.02, 0), Vector2(p.x - w * 0.22, cy + h * 0.04), tips[1],
				Vector2(p.x + w * 0.22, cy + h * 0.04), tips[2] - Vector2(w * 0.02, 0), Vector2(p.x + w * 0.46, b - bh)])
			var line := Color(0.43, 0.2, 0, 0.65)
			draw_colored_polygon(crown, Color("#ffcf3a"))
			crown.append(crown[0])
			draw_polyline(crown, line, 1.5 * k_scale, true)
			var band := Rect2(p.x - w * 0.5, b - bh, w, bh)
			draw_rect(band, Color("#e0961f"))
			draw_rect(band, line, false, 1.5 * k_scale)
			for tip in tips:
				draw_circle(tip, w * 0.07, Color("#fff8d0"))
		elif hard:
			var sc := p + Vector2(r, -r) * 0.85
			draw_colored_polygon(Art.star_points(sc, r * 0.42, r * 0.19), Color("#ff5ca8") if lv < cur else Color("#ff8fc8"))
		if lv < cur or won_before:
			_stone_stars(p, r, Save.stars_of(lv), k_scale)
		if lv == cur:
			Art.fly(self, p + Vector2(sin(t * 1.3) * r * 0.4, -r * 2.0 + sin(t * 2.1) * 4.0), r * 0.42, Art.COLORS[0], _flap, true, true, 7.0, _now)
			draw_set_transform(Vector2.ZERO)
	# above the last chapter of this version: more is on the way
	var top_y := -scroll   # the top edge of the last chapter
	if top_y > -G.step:
		var fs := int(30 * k_scale)
		Art.glow(self, Vector2(W * 0.5, top_y - 70.0), fs * 3.0, Color("#ffc83c"), 0.2)
		draw_string(NAME_FONT, Vector2(0, top_y - 70.0 + fs * 0.35), tr("More levels coming soon"), HORIZONTAL_ALIGNMENT_CENTER, W, fs, Color("#fff6d0"))
	# sparkles when a new chapter opens
	for b in _burst:
		var a: float = 1.0 - b.life / b.max
		var bp: Vector2 = b.p - Vector2(0, scroll)
		Art.glow(self, bp, 10.0 * k_scale, b.c, 0.7 * a)
		draw_rect(Rect2(bp - Vector2(1.5, 1.5) * k_scale, Vector2(3, 3) * k_scale), Color(1, 1, 0.94, a))
	if not _banner.is_empty() and _now - _banner.t0 < 3.2:
		var e: float = _now - _banner.t0
		var a: float = clampf(min(e / 0.3, (3.2 - e) / 0.5), 0.0, 1.0)
		var fs := int(34 * k_scale)
		Art.glow(self, Vector2(W * 0.5, H * 0.3), fs * 3.0, Color("#ffc83c"), 0.25 * a)
		draw_string(NAME_FONT, Vector2(0, H * 0.3 + fs * 0.35), tr("New chapter!"), HORIZONTAL_ALIGNMENT_CENTER, W, fs, Color(1, 0.95, 0.77, a))
	for f in _flies:
		var p := Vector2((f.x + sin(t * 0.25 * f.s + f.a) * 0.1) * W, (f.y + cos(t * 0.2 * f.s + f.b) * 0.05) * H)
		var tw := 0.3 + 0.7 * absf(sin(t * 1.2 * f.s + f.a))
		Art.glow(self, p, 12.0 * k_scale, Art.COLORS[f.c], 0.3 * tw)
		draw_circle(p, 1.6 * k_scale, Color(1, 0.98, 0.78, 0.8 * tw))

## Three little stars under a finished stone: gold for each star won (best try), dark for the rest.
func _stone_stars(p: Vector2, r: float, won: int, k: float) -> void:
	var sr := r * 0.36
	var gap := sr * 2.15
	var cy := p.y + r * 1.42
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.03, 0.09, 0.55)
	sb.set_corner_radius_all(int(sr * 1.2))
	sb.anti_aliasing = true
	draw_style_box(sb, Rect2(p.x - gap - sr * 1.35, cy - sr * 1.25, (gap + sr * 1.35) * 2.0, sr * 2.45))
	for i in 3:
		var c := Vector2(p.x + (i - 1) * gap, cy - (sr * 0.22 if i == 1 else 0.0))
		var pts := Art.star_points(c, sr, sr * 0.48)
		var on := i < won
		draw_colored_polygon(pts, Color("#ffcf3a") if on else Color(0.16, 0.19, 0.33, 0.9))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.5, 0.27, 0.02, 0.95) if on else Color(0.78, 0.84, 1, 0.35), maxf(1.0, 1.3 * k), true)

func _lock(c: Vector2, s: float, col: Color) -> void:
	draw_arc(c + Vector2(0, -s * 0.2), s * 0.3, PI, TAU, 16, col, s * 0.16)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(s * 0.12))
	draw_style_box(sb, Rect2(c.x - s * 0.45, c.y - s * 0.2, s * 0.9, s * 0.7))
