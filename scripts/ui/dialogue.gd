extends CanvasLayer
## Albanian dialogue box with typewriter text and portraits.

var root: Control
var panel: NinePatchRect
var portrait_rect: TextureRect
var name_label: Label
var text_label: Label
var hint_label: Label
var arrow: Label
var lines: Array = []
var index := 0
var char_count := 0.0
var typing := false
var active := false
var callback: Callable = Callable()
var was_paused := false
var blip := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	_build()
	visible = false


func _build() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.04, 0.28)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)

	panel = UI.make_panel(Rect2(12, 178, 456, 82))
	panel.modulate = Color.WHITE
	root.add_child(panel)

	var inner := Panel.new()
	inner.position = Vector2(14, 180)
	inner.size = Vector2(452, 78)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#1c1424"), Color("#6a5568")))
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(inner)

	var portrait_frame := UI.make_panel(Rect2(18, 184, 54, 54), Color.WHITE)
	root.add_child(portrait_frame)
	portrait_rect = TextureRect.new()
	portrait_rect.position = Vector2(21, 187)
	portrait_rect.size = Vector2(48, 48)
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(portrait_rect)

	name_label = UI.make_label("", 10, UI.GOLD)
	name_label.position = Vector2(80, 183)
	name_label.size = Vector2(220, 12)
	root.add_child(name_label)

	text_label = UI.make_label("", 9, UI.TEXT)
	text_label.position = Vector2(80, 197)
	text_label.size = Vector2(376, 52)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(text_label)

	hint_label = UI.make_label("E / Kliko për të vazhduar", 7, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	hint_label.position = Vector2(300, 240)
	hint_label.size = Vector2(152, 10)
	root.add_child(hint_label)

	arrow = UI.make_label("▼", 9, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	arrow.position = Vector2(442, 238)
	arrow.size = Vector2(14, 12)
	root.add_child(arrow)


func show_lines(new_lines: Array, on_done: Callable = Callable()) -> void:
	if new_lines.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	lines = new_lines
	index = 0
	callback = on_done
	active = true
	visible = true
	was_paused = get_tree().paused
	Game.dialogue_active = true
	get_tree().paused = true
	_start_line()


func _start_line() -> void:
	var line: Dictionary = lines[index]
	var speaker := str(line.get("speaker", ""))
	var portrait_key := str(line.get("portrait", ""))
	if portrait_key == "":
		portrait_key = _speaker_portrait(speaker)
	var path := "res://assets/portraits/%s.png" % portrait_key
	if not ResourceLoader.exists(path):
		path = "res://assets/portraits/elara_neutral.png"
	portrait_rect.texture = load(path)
	name_label.text = speaker.to_upper()
	name_label.add_theme_color_override("font_color", _speaker_color(speaker))
	text_label.text = ""
	char_count = 0.0
	typing = true
	blip = 0
	hint_label.visible = false
	arrow.visible = false
	Audio.sfx("dialogue", 1.0, 0.4)


func _speaker_portrait(speaker: String) -> String:
	var s := speaker.to_lower()
	if s.contains("elara"):
		return "elara_neutral"
	if s.contains("melissa"):
		return "melissa_neutral"
	if s.contains("kuçedra") or s.contains("kucedra"):
		return "kucedra"
	if s.contains("nona") or s.contains("plaku") or s.contains("mësuesja") or s.contains("mesuesja"):
		return "elder"
	if s.contains("kopshtar") or s.contains("hermit"):
		return "hermit"
	if s.contains("shpirt"):
		return "ghost"
	if s.contains("tregtar") or s.contains("hënor") or s.contains("henor"):
		return "merchant"
	return "elder"


func _speaker_color(speaker: String) -> Color:
	var s := speaker.to_lower()
	if s.contains("elara"):
		return UI.TEAL
	if s.contains("melissa"):
		return UI.PINK
	if s.contains("kuçedra") or s.contains("kucedra"):
		return UI.RED
	return UI.GOLD


func _process(delta: float) -> void:
	if not active:
		return
	var line: Dictionary = lines[index]
	var full := str(line.get("text", ""))
	if typing:
		char_count += delta * 42.0
		var n := mini(int(char_count), full.length())
		text_label.text = full.substr(0, n)
		blip += 1
		if blip % 4 == 0:
			Audio.sfx("dialogue", randf_range(1.1, 1.3), 0.12)
		if n >= full.length():
			typing = false
			hint_label.visible = true
			arrow.visible = true
	if not typing:
		arrow.visible = int(Time.get_ticks_msec() / 400) % 2 == 0


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	var advance := false
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		advance = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance = true
	elif event is InputEventScreenTouch and event.pressed:
		advance = true
	if not advance:
		return
	get_viewport().set_input_as_handled()
	if typing:
		typing = false
		char_count = 999999.0
		var full := str(lines[index].get("text", ""))
		text_label.text = full
		hint_label.visible = true
		arrow.visible = true
		return
	index += 1
	if index >= lines.size():
		_close()
	else:
		_start_line()


func _close() -> void:
	active = false
	visible = false
	Game.dialogue_active = false
	get_tree().paused = was_paused
	lines = []
	if callback.is_valid():
		callback.call()
		callback = Callable()
