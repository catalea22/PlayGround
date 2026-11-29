extends Control
## Credits screen with the story team and technology notes.

var scroll: ScrollContainer
var auto_t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	Audio.play_music("menu")
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.3)


func _build() -> void:
	var base := ColorRect.new()
	base.color = Color("#0e0c14")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)

	var bg := TextureRect.new()
	bg.texture = load("res://assets/backgrounds/forest/sky.png")
	bg.position = Vector2.ZERO
	bg.size = Vector2(480, 270)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.4, 0.4, 0.5, 0.55)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.05, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var title := UI.make_title("KREDITET", 20, UI.GOLD)
	title.position = Vector2(40, 16)
	title.size = Vector2(400, 26)
	add_child(title)

	var frame := UI.make_panel(Rect2(44, 48, 392, 178), Color.WHITE)
	add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(46, 50)
	inner.size = Vector2(388, 174)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#1c1626"), UI.BORDER))
	add_child(inner)

	scroll = ScrollContainer.new()
	scroll.position = Vector2(54, 56)
	scroll.size = Vector2(372, 162)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)

	var lines := [
		["MOTRAT E HUMBURA", UI.GOLD, 12],
		["Një udhëtim përtej frikës, për dashurinë që nuk humbet kurrë.", UI.MUTED, 8],
		["", UI.TEXT, 6],
		["DIZAJNI DHE ZHVILLIMI", UI.TEAL, 9],
		["Ekipi i pavarur i MOTRAT E HUMBURA", UI.TEXT, 8],
		["Dizajn loje, programim, nivelim, narrativë dhe balancim.", UI.MUTED, 7],
		["", UI.TEXT, 6],
		["ARTI PIXEL", UI.TEAL, 9],
		["Elara, Melissa, armiqtë, bosët, peizazhet, objektet dhe ndërfaqja.", UI.MUTED, 7],
		["Çdo sprite është vizatuar posaçërisht për këtë lojë.", UI.MUTED, 7],
		["", UI.TEXT, 6],
		["MUZIKA DHE TINGUJT", UI.TEAL, 9],
		["Partitura origjinale për dhjetë botë, bosë dhe fundin.", UI.MUTED, 7],
		["Efektet zanore u sintetizuan enkas për lojën.", UI.MUTED, 7],
		["", UI.TEXT, 6],
		["NARRATIVA", UI.TEAL, 9],
		["Historia e Elarës dhe Melissa-s, e shkruar në shqip.", UI.MUTED, 7],
		["Falënderim të veçantë për çdo motër që nuk e lë motrën vetëm.", UI.MUTED, 7],
		["", UI.TEXT, 6],
		["TEKNOLOGJIA", UI.TEAL, 9],
		["Godot Engine 4.3  •  GDScript  •  GL Compatibility", UI.TEXT, 8],
		["Rezolucion i brendshëm 480×270  •  Piksel i pastër", UI.MUTED, 7],
		["", UI.TEXT, 6],
		["FALEMINDERIT QË LUAJT.", UI.GOLD, 10],
		["Elara do ta gjejë Melissa-n. Gjithmonë.", UI.PINK, 8],
	]
	for line in lines:
		var l := UI.make_label(str(line[0]), int(line[2]), line[1], HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(356, 0)
		box.add_child(l)

	var back := UI.make_button("Kthehu", 9, Vector2(90, 20))
	back.position = Vector2(195, 238)
	back.pressed.connect(func(): Router.menu())
	add_child(back)


func _process(delta: float) -> void:
	if scroll:
		auto_t += delta
		if auto_t > 1.2:
			scroll.scroll_vertical += int(18 * delta)
			if scroll.scroll_vertical >= int(scroll.get_v_scroll_bar().max_value) - 10:
				scroll.scroll_vertical = 0
				auto_t = -6.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		Router.menu()
