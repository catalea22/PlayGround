extends Control
## The ending cinematic: the sisters reunite and the world heals.

var bg: TextureRect
var bg_mid: TextureRect
var portrait: TextureRect
var speaker_label: Label
var text_label: Label
var hint: Label
var panel: Panel
var final_panel: Control

var lines: Array = []
var index := 0
var char_count := 0.0
var typing := false
var finished := false
var current_bg := ""
var blip := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Save.data["ending_seen"] = true
	Save.data["postgame_unlocked"] = true
	Save.save_game()
	lines = Data.story.get("ending", [])
	_build()
	Audio.play_music("ending")
	if lines.is_empty():
		_show_final()
	else:
		_show_line(0)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.6)


func _build() -> void:
	var base := ColorRect.new()
	base.color = Color("#0a0810")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)

	bg = TextureRect.new()
	bg.position = Vector2.ZERO
	bg.size = Vector2(480, 270)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)

	bg_mid = TextureRect.new()
	bg_mid.position = Vector2.ZERO
	bg_mid.size = Vector2(480, 270)
	bg_mid.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_mid.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg_mid.modulate = Color(1, 1, 1, 0.55)
	add_child(bg_mid)

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.04, 0.34)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var title := UI.make_title("MOTRAT E HUMBURA", 14, UI.GOLD)
	title.position = Vector2(120, 12)
	title.size = Vector2(240, 18)
	add_child(title)

	var frame := UI.make_panel(Rect2(10, 162, 460, 102), Color.WHITE)
	add_child(frame)
	panel = Panel.new()
	panel.position = Vector2(12, 164)
	panel.size = Vector2(456, 98)
	panel.add_theme_stylebox_override("panel", UI.panel_style(Color("#1c1424"), UI.BORDER))
	add_child(panel)

	var pframe := UI.make_panel(Rect2(18, 170, 58, 58), Color.WHITE)
	add_child(pframe)
	portrait = TextureRect.new()
	portrait.position = Vector2(21, 173)
	portrait.size = Vector2(52, 52)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(portrait)

	speaker_label = UI.make_label("", 10, UI.GOLD)
	speaker_label.position = Vector2(84, 168)
	speaker_label.size = Vector2(300, 14)
	add_child(speaker_label)

	text_label = UI.make_label("", 9, UI.TEXT)
	text_label.position = Vector2(84, 184)
	text_label.size = Vector2(372, 60)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(text_label)

	hint = UI.make_label("Kliko ose shtyp E për të vazhduar", 7, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	hint.position = Vector2(300, 246)
	hint.size = Vector2(160, 12)
	add_child(hint)

	final_panel = Control.new()
	final_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	final_panel.visible = false
	add_child(final_panel)
	var fdim := ColorRect.new()
	fdim.color = Color(0.02, 0.01, 0.04, 0.78)
	fdim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	final_panel.add_child(fdim)
	var fframe := UI.make_panel(Rect2(66, 30, 348, 210), Color.WHITE)
	final_panel.add_child(fframe)
	var finner := Panel.new()
	finner.position = Vector2(68, 32)
	finner.size = Vector2(344, 206)
	finner.add_theme_stylebox_override("panel", UI.panel_style(Color("#20182a"), UI.BORDER))
	final_panel.add_child(finner)

	var ftitle := UI.make_title("FUNDI I UDHËTIMIT", 18, UI.GOLD)
	ftitle.position = Vector2(78, 42)
	ftitle.size = Vector2(324, 24)
	final_panel.add_child(ftitle)

	var ftext := UI.make_label("Melissa është në shtëpi. Pylli mban erë çaji dhe shiu.\nElara e mbyll derën, dhe për herë të parë pas shumë kohësh,\naskush nuk mungon në tryezë.", 9, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	ftext.position = Vector2(78, 74)
	ftext.size = Vector2(324, 54)
	final_panel.add_child(ftext)

	var stats := UI.make_label("Nivele: %d/50   •   Monedha: %d   •   Kristale: %d   •   Koha: %s" % [
		Save.data.get("completed", {}).size(), int(Save.data.get("coins", 0)),
		int(Save.data.get("crystals", 0)), Game.format_time(float(Save.data.get("playtime", 0.0)))],
		7, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	stats.position = Vector2(78, 130)
	stats.size = Vector2(324, 12)
	final_panel.add_child(stats)

	var box := VBoxContainer.new()
	box.position = Vector2(146, 150)
	box.size = Vector2(188, 84)
	box.add_theme_constant_override("separation", 3)
	final_panel.add_child(box)

	var credits := UI.make_button("Kreditet", 9, Vector2(188, 18))
	credits.pressed.connect(func(): Router.goto("res://scenes/ui/credits.tscn"))
	box.add_child(credits)
	var map := UI.make_button("Harta e Botëve", 9, Vector2(188, 18))
	map.pressed.connect(func(): Router.world_map())
	box.add_child(map)
	var trials := UI.make_button("Provat e Kujtesës", 9, Vector2(188, 18))
	trials.visible = bool(Save.data.get("postgame_unlocked", false))
	trials.pressed.connect(func(): Router.goto("res://scenes/ui/world_map.tscn", {"postgame": true}))
	box.add_child(trials)
	var menu := UI.make_button("Menuja Kryesore", 9, Vector2(188, 18))
	menu.pressed.connect(func(): Router.menu())
	box.add_child(menu)
	if credits:
		credits.grab_focus()


func _show_line(i: int) -> void:
	if i < 0 or i >= lines.size():
		_show_final()
		return
	index = i
	var line: Dictionary = lines[i]
	var theme := str(line.get("bg", "forest"))
	_set_background(theme)
	var sp := str(line.get("speaker", ""))
	var pkey := str(line.get("portrait", ""))
	if pkey == "":
		pkey = "elara_neutral"
		if sp.to_lower().contains("melissa"):
			pkey = "melissa_neutral"
	var path := "res://assets/portraits/%s.png" % pkey
	if not ResourceLoader.exists(path):
		path = "res://assets/portraits/elara_neutral.png"
	portrait.texture = load(path)
	speaker_label.text = sp.to_upper()
	if sp.to_lower().contains("melissa"):
		speaker_label.add_theme_color_override("font_color", UI.PINK)
	elif sp.to_lower().contains("elara"):
		speaker_label.add_theme_color_override("font_color", UI.TEAL)
	else:
		speaker_label.add_theme_color_override("font_color", UI.GOLD)
	text_label.text = ""
	char_count = 0.0
	typing = true
	blip = 0
	hint.visible = false


func _set_background(theme: String) -> void:
	if theme == current_bg:
		return
	current_bg = theme
	var sky := "res://assets/backgrounds/%s/sky.png" % theme
	var mid := "res://assets/backgrounds/%s/mid.png" % theme
	if ResourceLoader.exists(sky):
		bg.texture = load(sky)
	if ResourceLoader.exists(mid):
		bg_mid.texture = load(mid)


func _process(delta: float) -> void:
	if finished or lines.is_empty():
		return
	var line: Dictionary = lines[index]
	var full := str(line.get("text", ""))
	if typing:
		char_count += delta * 46.0
		var n := mini(int(char_count), full.length())
		text_label.text = full.substr(0, n)
		blip += 1
		if blip % 5 == 0:
			Audio.sfx("dialogue", randf_range(1.0, 1.3), 0.10)
		if n >= full.length():
			typing = false
			hint.visible = true
	if not typing:
		hint.modulate.a = 0.55 + sin(Time.get_ticks_msec() * 0.004) * 0.35


func _advance() -> void:
	if finished:
		return
	if typing:
		typing = false
		text_label.text = str(lines[index].get("text", ""))
		hint.visible = true
		return
	Audio.sfx("click")
	if index + 1 >= lines.size():
		_show_final()
	else:
		_show_line(index + 1)


func _show_final() -> void:
	finished = true
	panel.visible = false
	portrait.visible = false
	speaker_label.visible = false
	text_label.visible = false
	hint.visible = false
	final_panel.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		_advance()
	elif event is InputEventScreenTouch and event.pressed:
		get_viewport().set_input_as_handled()
		_advance()
