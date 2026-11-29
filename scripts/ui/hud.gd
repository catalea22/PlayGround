extends CanvasLayer
## In-game HUD: hearts, magic, currency, objective, boss bar and touch controls.

var root: Control
var hearts: Array[TextureRect] = []
var magic_bar: ProgressBar
var coin_label: Label
var crystal_label: Label
var level_label: Label
var objective_label: Label
var banner: Label
var banner_sub: Label
var prompt_label: Label
var boss_panel: Panel
var boss_name: Label
var boss_bar: ProgressBar
var toast_label: Label
var toast_queue: Array = []
var toast_busy := false
var touch_root: Control
var pause_button: Button

var heart_full: Texture2D
var heart_empty: Texture2D
var touch_held: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("hud")
	heart_full = load("res://assets/ui/icon_heart.png")
	heart_empty = load("res://assets/ui/icon_heart_empty.png")
	_build()
	_connect_signals()
	_refresh_all()


func _build() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- status panel -------------------------------------------------------
	var status := UI.make_panel(Rect2(6, 6, 132, 40), Color.WHITE)
	status.modulate = Color(1, 1, 1, 0.92)
	root.add_child(status)
	var heart_row := HBoxContainer.new()
	heart_row.position = Vector2(11, 9)
	heart_row.add_theme_constant_override("separation", 0)
	root.add_child(heart_row)
	for i in range(8):
		var h := TextureRect.new()
		h.texture = heart_full
		h.custom_minimum_size = Vector2(14, 14)
		h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		heart_row.add_child(h)
		hearts.append(h)
	var magic_icon := UI.make_icon("res://assets/ui/icon_bolt.png", Vector2(12, 12))
	magic_icon.position = Vector2(11, 26)
	root.add_child(magic_icon)
	magic_bar = UI.make_bar(100, 100, UI.BLUE, Vector2(104, 6))
	magic_bar.position = Vector2(25, 29)
	root.add_child(magic_bar)

	# --- currency -----------------------------------------------------------
	var coin_icon := UI.make_icon("res://assets/ui/icon_coin.png", Vector2(12, 12))
	coin_icon.position = Vector2(326, 10)
	root.add_child(coin_icon)
	coin_label = UI.make_label("0", 9, UI.GOLD)
	coin_label.position = Vector2(340, 8)
	coin_label.size = Vector2(48, 14)
	root.add_child(coin_label)
	var cry_icon := UI.make_icon("res://assets/ui/icon_crystal.png", Vector2(13, 13))
	cry_icon.position = Vector2(390, 9)
	root.add_child(cry_icon)
	crystal_label = UI.make_label("0", 9, UI.BLUE)
	crystal_label.position = Vector2(405, 8)
	crystal_label.size = Vector2(40, 14)
	root.add_child(crystal_label)

	pause_button = UI.make_button("II", 8, Vector2(24, 18))
	pause_button.position = Vector2(450, 7)
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.tooltip_text = "Pauzë"
	pause_button.pressed.connect(_pause_pressed)
	root.add_child(pause_button)

	# --- level name / objective --------------------------------------------
	level_label = UI.make_label("", 8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	level_label.position = Vector2(145, 7)
	level_label.size = Vector2(170, 12)
	root.add_child(level_label)
	objective_label = UI.make_label("", 8, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	objective_label.position = Vector2(90, 52)
	objective_label.size = Vector2(300, 22)
	objective_label.visible = false
	root.add_child(objective_label)

	banner = UI.make_title("", 18, UI.GOLD)
	banner.position = Vector2(40, 82)
	banner.size = Vector2(400, 28)
	banner.visible = false
	root.add_child(banner)
	banner_sub = UI.make_label("", 9, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	banner_sub.position = Vector2(40, 112)
	banner_sub.size = Vector2(400, 16)
	banner_sub.visible = false
	root.add_child(banner_sub)

	# --- boss bar -----------------------------------------------------------
	boss_panel = Panel.new()
	boss_panel.position = Vector2(112, 20)
	boss_panel.size = Vector2(256, 30)
	boss_panel.add_theme_stylebox_override("panel", UI.panel_style(Color(0.09, 0.05, 0.1, 0.9), Color("#8a4a4a")))
	boss_panel.visible = false
	root.add_child(boss_panel)
	boss_name = UI.make_label("", 8, UI.RED, HORIZONTAL_ALIGNMENT_CENTER)
	boss_name.position = Vector2(6, 2)
	boss_name.size = Vector2(244, 12)
	boss_panel.add_child(boss_name)
	boss_bar = UI.make_bar(1, 1, UI.RED, Vector2(236, 7))
	boss_bar.position = Vector2(10, 18)
	boss_panel.add_child(boss_bar)

	# --- prompt / toast -----------------------------------------------------
	prompt_label = UI.make_label("", 9, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	prompt_label.position = Vector2(120, 214)
	prompt_label.size = Vector2(240, 16)
	prompt_label.visible = false
	prompt_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.06))
	prompt_label.add_theme_constant_override("outline_size", 4)
	root.add_child(prompt_label)

	toast_label = UI.make_label("", 8, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	toast_label.position = Vector2(120, 62)
	toast_label.size = Vector2(240, 16)
	toast_label.visible = false
	toast_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.07))
	toast_label.add_theme_constant_override("outline_size", 3)
	root.add_child(toast_label)

	# --- touch controls -----------------------------------------------------
	touch_root = Control.new()
	touch_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(touch_root)
	_touch_button("◀", "move_left", Vector2(8, 232), Vector2(36, 30))
	_touch_button("▶", "move_right", Vector2(48, 232), Vector2(36, 30))
	_touch_button("▲", "jump", Vector2(436, 230), Vector2(38, 34))
	_touch_button("✕", "attack", Vector2(394, 236), Vector2(34, 30))
	_touch_button("✦", "magic", Vector2(394, 200), Vector2(34, 30))
	_touch_button("E", "interact", Vector2(436, 194), Vector2(34, 30))
	touch_root.visible = bool(Save.data["settings"].get("touch", true))


func apply_settings() -> void:
	if touch_root:
		touch_root.visible = bool(Save.data["settings"].get("touch", true))


func _touch_button(text: String, action: String, pos: Vector2, size: Vector2) -> void:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", UI.font)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", UI.TEXT)
	b.add_theme_color_override("font_pressed_color", UI.GOLD)
	b.add_theme_stylebox_override("normal", UI.button_style(Color(0.08, 0.06, 0.12, 0.5), Color(0.7, 0.6, 0.75, 0.35)))
	b.add_theme_stylebox_override("hover", UI.button_style(Color(0.12, 0.09, 0.18, 0.7), UI.GOLD))
	b.add_theme_stylebox_override("pressed", UI.button_style(Color(0.2, 0.12, 0.26, 0.8), UI.GOLD))
	b.button_down.connect(func(): _touch_press(action))
	b.button_up.connect(func(): _touch_release(action))
	touch_root.add_child(b)


func _touch_press(action: String) -> void:
	touch_held[action] = true
	Input.action_press(action)


func _touch_release(action: String) -> void:
	touch_held.erase(action)
	Input.action_release(action)


func _connect_signals() -> void:
	Game.coins_changed.connect(_on_coins)
	Game.crystals_changed.connect(_on_crystals)
	Game.health_changed.connect(_on_health)
	Game.magic_changed.connect(_on_magic)
	Game.boss_started.connect(_on_boss_started)
	Game.boss_health_changed.connect(_on_boss_health)
	Game.boss_ended.connect(_on_boss_ended)
	Game.toast.connect(show_toast)
	Game.achievement_unlocked.connect(_on_achievement)
	Game.objective_changed.connect(_on_objective)
	Game.level_finished.connect(_on_level_finished)


func _refresh_all() -> void:
	_on_coins(int(Save.data["coins"]))
	_on_crystals(int(Save.data["crystals"]))
	_on_health(Game.health, Game.max_health())
	_on_magic(Game.magic, Game.magic_max())
	if not Game.level_data.is_empty():
		var l: Dictionary = Game.level_data
		var world := int(l.get("world", 1))
		var num := ((int(l["id"]) - 1) % 5) + 1
		if int(l["id"]) >= 51:
			level_label.text = "PROVË %d  •  %s" % [int(l["id"]) - 50, str(l.get("name", ""))]
		else:
			level_label.text = "%d-%d  •  %s" % [world, num, str(l.get("name", ""))]
		banner.text = str(l.get("name", "")).to_upper()
		banner_sub.text = str(l.get("world_name", ""))
		banner.visible = true
		banner_sub.visible = true
		var tw := create_tween()
		tw.tween_interval(2.4)
		tw.tween_property(banner, "modulate:a", 0.0, 0.5)
		tw.parallel().tween_property(banner_sub, "modulate:a", 0.0, 0.5)
		tw.tween_callback(_hide_banner)
	_on_objective(str(Game.level_data.get("objective", "")))


func _on_coins(total: int) -> void:
	coin_label.text = str(total)


func _on_crystals(total: int) -> void:
	crystal_label.text = str(total)


func _on_health(current: int, maximum: int) -> void:
	for i in range(hearts.size()):
		hearts[i].visible = i < maximum
		hearts[i].texture = heart_full if i < current else heart_empty


func _on_magic(current: float, maximum: float) -> void:
	magic_bar.max_value = maximum
	magic_bar.value = current


func _on_boss_started(bname: String, current: int, maximum: int) -> void:
	boss_panel.visible = true
	boss_name.text = bname.to_upper()
	boss_bar.max_value = maximum
	boss_bar.value = current


func _on_boss_health(_bname: String, current: int, maximum: int) -> void:
	boss_bar.max_value = maximum
	boss_bar.value = current


func _on_boss_ended() -> void:
	var tw := create_tween()
	tw.tween_property(boss_panel, "modulate:a", 0.0, 0.5)
	tw.tween_callback(_hide_boss_panel)


func _on_objective(text: String) -> void:
	if text == "":
		return
	objective_label.text = text
	objective_label.visible = true
	objective_label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(objective_label, "modulate:a", 1.0, 0.25)
	tw.tween_interval(3.2)
	tw.tween_property(objective_label, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func(): objective_label.visible = false)


func show_prompt(text: String) -> void:
	prompt_label.text = ("E  " + text) if text != "" else ""
	prompt_label.visible = text != ""


func show_toast(text: String, color: Color = UI.GOLD) -> void:
	toast_queue.append({"text": text, "color": color})
	if not toast_busy:
		_next_toast()


func _next_toast() -> void:
	if toast_queue.is_empty():
		toast_busy = false
		return
	toast_busy = true
	var item: Dictionary = toast_queue.pop_front()
	toast_label.text = str(item["text"])
	toast_label.add_theme_color_override("font_color", item["color"])
	toast_label.visible = true
	toast_label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(toast_label, "modulate:a", 1.0, 0.18)
	tw.tween_interval(1.9)
	tw.tween_property(toast_label, "modulate:a", 0.0, 0.35)
	tw.tween_callback(_toast_finished)


func _on_achievement(ach: Dictionary) -> void:
	show_toast("★ ARRITJE: " + str(ach.get("name", "")), UI.GOLD)


func _on_level_finished(_result: Dictionary) -> void:
	prompt_label.visible = false


func _pause_pressed() -> void:
	var game := get_tree().get_first_node_in_group("game_controller")
	if game and game.has_method("toggle_pause"):
		game.toggle_pause()


func _hide_banner() -> void:
	banner.visible = false
	banner_sub.visible = false


func _hide_boss_panel() -> void:
	boss_panel.visible = false
	boss_panel.modulate.a = 1.0


func _toast_finished() -> void:
	toast_label.visible = false
	_next_toast()


func _exit_tree() -> void:
	for action in touch_held.keys():
		Input.action_release(action)
	touch_held.clear()
