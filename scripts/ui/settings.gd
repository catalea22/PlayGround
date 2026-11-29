extends CanvasLayer
## Settings: audio, touch controls, shake, fullscreen and save reset.

var root: Control
var was_paused := false
var modal: Control
var touch_button: Button
var shake_button: Button
var fullscreen_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 46
	visible = false
	_build()


func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.04, 0.80)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var frame := UI.make_panel(Rect2(58, 8, 364, 254), Color.WHITE)
	root.add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(60, 10)
	inner.size = Vector2(360, 250)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#20182a"), UI.BORDER))
	root.add_child(inner)

	var title := UI.make_title("CILËSIMET", 16, UI.GOLD)
	title.position = Vector2(72, 16)
	title.size = Vector2(220, 20)
	root.add_child(title)

	var hint := UI.make_label("Tingulli, kontrollat dhe ekrani. Të gjitha ndryshimet ruhen menjëherë.", 7, UI.MUTED)
	hint.position = Vector2(72, 36)
	hint.size = Vector2(330, 12)
	root.add_child(hint)

	var settings: Dictionary = Save.data.get("settings", {})
	_add_slider_row("Muzika", 54, float(settings.get("music", 0.8)), _on_music)
	_add_slider_row("Efektet", 80, float(settings.get("sfx", 0.9)), _on_sfx)

	touch_button = _add_toggle_row("Butonat me prekje", 106, bool(settings.get("touch", true)), _toggle_touch)
	shake_button = _add_toggle_row("Dridhja e ekranit", 132, bool(settings.get("shake", true)), _toggle_shake)
	fullscreen_button = _add_toggle_row("Ekran i plotë", 158, bool(settings.get("fullscreen", false)), _toggle_fullscreen)

	var lang_label := UI.make_label("Gjuha", 9, UI.TEXT)
	lang_label.position = Vector2(78, 184)
	lang_label.size = Vector2(110, 14)
	root.add_child(lang_label)
	var lang := UI.make_button("Shqip", 9, Vector2(120, 20))
	lang.position = Vector2(196, 182)
	lang.disabled = true
	root.add_child(lang)

	var info := UI.make_label("Kontrollat: A/D ose shigjeta • Z/Hapësirë kërce • X sulm • C magji • E ndërvepro • Esc pauzë",
		7, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	info.position = Vector2(66, 206)
	info.size = Vector2(348, 24)
	root.add_child(info)

	var reset := UI.make_button("Fshi progresin", 8, Vector2(118, 20))
	reset.position = Vector2(76, 232)
	reset.pressed.connect(_confirm_reset)
	root.add_child(reset)

	var close := UI.make_button("Kthehu", 9, Vector2(92, 20))
	close.position = Vector2(314, 232)
	close.pressed.connect(close_settings)
	root.add_child(close)


func _add_slider_row(text: String, y: float, value: float, callback: Callable) -> void:
	var label := UI.make_label(text, 9, UI.TEXT)
	label.position = Vector2(78, y)
	label.size = Vector2(110, 14)
	root.add_child(label)
	var slider := UI.make_slider(value, 0.0, 1.0, 0.05)
	slider.position = Vector2(196, y + 2)
	slider.size = Vector2(190, 14)
	slider.value_changed.connect(callback)
	root.add_child(slider)
	var pct := UI.make_label("%d%%" % int(value * 100.0), 7, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	pct.position = Vector2(390, y)
	pct.size = Vector2(24, 12)
	root.add_child(pct)
	slider.value_changed.connect(func(v: float): pct.text = "%d%%" % int(v * 100.0))


func _add_toggle_row(text: String, y: float, value: bool, callback: Callable) -> Button:
	var label := UI.make_label(text, 9, UI.TEXT)
	label.position = Vector2(78, y)
	label.size = Vector2(130, 14)
	root.add_child(label)
	var b := UI.make_button("PO" if value else "JO", 8, Vector2(70, 20))
	b.position = Vector2(196, y - 3)
	b.pressed.connect(callback)
	root.add_child(b)
	return b


func open() -> void:
	was_paused = get_tree().paused
	get_tree().paused = true
	visible = true
	_refresh_toggles()


func close_settings() -> void:
	Audio.sfx("click")
	visible = false
	get_tree().paused = was_paused


func _refresh_toggles() -> void:
	var settings: Dictionary = Save.data.get("settings", {})
	if touch_button:
		touch_button.text = "PO" if bool(settings.get("touch", true)) else "JO"
	if shake_button:
		shake_button.text = "PO" if bool(settings.get("shake", true)) else "JO"
	if fullscreen_button:
		fullscreen_button.text = "PO" if bool(settings.get("fullscreen", false)) else "JO"


func _on_music(value: float) -> void:
	Save.data["settings"]["music"] = value
	Audio.apply_volumes(value, float(Save.data["settings"].get("sfx", 0.9)))
	Save.save_game()


func _on_sfx(value: float) -> void:
	Save.data["settings"]["sfx"] = value
	Audio.apply_volumes(float(Save.data["settings"].get("music", 0.8)), value)
	Save.save_game()


func _toggle_touch() -> void:
	var v := not bool(Save.data["settings"].get("touch", true))
	Save.data["settings"]["touch"] = v
	Save.save_game()
	_refresh_toggles()
	_apply_hud()


func _toggle_shake() -> void:
	Save.data["settings"]["shake"] = not bool(Save.data["settings"].get("shake", true))
	Save.save_game()
	_refresh_toggles()


func _toggle_fullscreen() -> void:
	var v := not bool(Save.data["settings"].get("fullscreen", false))
	Save.data["settings"]["fullscreen"] = v
	Save.save_game()
	_refresh_toggles()
	Save.apply_settings()


func _apply_hud() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("apply_settings"):
		hud.apply_settings()


func _confirm_reset() -> void:
	if modal and is_instance_valid(modal):
		modal.queue_free()
	modal = Control.new()
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(modal)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.01, 0.02, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(dim)

	var frame := UI.make_panel(Rect2(100, 82, 280, 108), Color.WHITE)
	modal.add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(102, 84)
	inner.size = Vector2(276, 104)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#2a1420"), Color("#8a4a4a")))
	modal.add_child(inner)

	var label := UI.make_label("Fshi të gjithë progresin?\nKjo nuk mund të kthehet.", 9, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	label.position = Vector2(112, 96)
	label.size = Vector2(256, 42)
	modal.add_child(label)

	var yes := UI.make_button("Fshi", 9, Vector2(92, 22))
	yes.position = Vector2(146, 150)
	yes.pressed.connect(_do_reset)
	modal.add_child(yes)
	var no := UI.make_button("Anulo", 9, Vector2(92, 22))
	no.position = Vector2(246, 150)
	no.pressed.connect(func():
		modal.queue_free()
		modal = null)
	modal.add_child(no)
	yes.grab_focus()


func _do_reset() -> void:
	Save.reset_game()
	get_tree().paused = false
	Game.leave_level()
	Router.menu()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_settings()
