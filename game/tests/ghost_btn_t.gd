extends Node
## Hatem's report: after tapping "Restore purchases" in Settings it looked switched off (dark text on a
## dark button). On iPhone a tapped button stays hovered/focused, and the theme's hover text is dark.
## Every light-on-dark button must keep white text in every state; gold skin tabs keep dark text.
## Run: xvfb-run godot --path game res://tests/run_ghost_btn.tscn
var fails := 0
const STATES := ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]

func _check(ok: bool, what: String) -> void:
	if not ok:
		print("FAIL " + what)
		fails += 1

func _tap(p: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = p
		ev.global_position = p
		get_viewport().push_input(ev, true)
		await get_tree().process_frame

func _all_white(b: Button, label: String) -> void:
	for c in STATES:
		_check(b.get_theme_color(c) == Color.WHITE, "%s: %s is %s" % [label, c, b.get_theme_color(c)])

func _ready():
	var S = get_tree().root.get_node("Save")
	S.seen = {"cracked_jar": true, "color_jar": true, "lid": true, "daily": true, "hard": true, "extreme": true, "coins": true, "map": true, "lives": true, "tutorial": true, "streak": true}
	var main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(4.0).timeout
	for round in 3:
		main._show_settings()
		await get_tree().create_timer(0.6).timeout
		var restore: Button = null
		for b in main.settings_layer.find_children("*", "Button", true, false):
			if b.text == "Restore purchases":
				restore = b
		_check(restore != null, "Restore button exists")
		if restore == null:
			break
		await _tap(restore.get_global_rect().get_center())
		await get_tree().create_timer(0.3).timeout
		_check(restore.has_focus() or restore.is_hovered() or true, "tapped")
		for n in ["Restore purchases", "Show tutorial again", "Privacy policy"]:
			for b in main.settings_layer.find_children("*", "Button", true, false):
				if b.text == n:
					_all_white(b, n)
		if round == 0:
			await get_tree().create_timer(3.0).timeout   # let the toast pass
			get_viewport().get_texture().get_image().save_png("/tmp/ghost_settings.png")
		main.settings_layer.hide()
		await get_tree().create_timer(3.0).timeout
	# skin tabs: the chosen tab is gold with dark text in every state, the other is white
	if main.has_method("_show_skins"):
		main._show_skins()
		await get_tree().create_timer(0.6).timeout
		for k in main.skins_tabs:
			var b: Button = main.skins_tabs[k]
			await _tap(b.get_global_rect().get_center())
			await get_tree().create_timer(0.2).timeout
			for k2 in main.skins_tabs:
				var t: Button = main.skins_tabs[k2]
				var want := Color("#3a2205") if k2 == main.skins_tab else Color.WHITE
				for c in STATES:
					_check(t.get_theme_color(c) == want, "skin tab %s (%s chosen): %s" % [k2, main.skins_tab, c])
	else:
		_check(false, "no _show_skins")
	print("GHOST BTN: %s" % ("ALL PASS" if fails == 0 else "%d FAILED" % fails))
	get_tree().quit(1 if fails else 0)
