extends Control
## World and level selection map. All 50 levels plus the three post-game trials.

var selected_world := 1
var postgame_mode := false
var world_buttons: Array[Button] = []
var level_box: VBoxContainer
var world_title: Label
var world_desc: Label
var background: TextureRect
var postgame_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	selected_world = clampi(int((int(Save.data.get("last_level", 1)) - 1) / 5) + 1, 1, 10)
	_build()
	_select_world(selected_world)
	Audio.play_music("menu")
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.28)


func _build() -> void:
	var base := ColorRect.new()
	base.color = Color("#12101a")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	background = TextureRect.new()
	background.position = Vector2.ZERO
	background.size = Vector2(480, 270)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.modulate = Color(0.55, 0.55, 0.65, 0.7)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.03, 0.07, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var back := UI.make_button("‹ Kthehu", 8, Vector2(70, 18))
	back.position = Vector2(10, 8)
	back.pressed.connect(func(): Router.menu())
	add_child(back)

	var title := UI.make_title("HARTA E BOTËVE", 16, UI.GOLD)
	title.position = Vector2(84, 8)
	title.size = Vector2(300, 20)
	add_child(title)

	postgame_button = UI.make_button("Provat", 8, Vector2(72, 18))
	postgame_button.position = Vector2(398, 8)
	postgame_button.visible = bool(Save.data.get("postgame_unlocked", false))
	postgame_button.pressed.connect(_open_postgame)
	add_child(postgame_button)

	# --- world list ---------------------------------------------------------
	var list_panel := UI.make_panel(Rect2(8, 36, 152, 226), Color.WHITE)
	add_child(list_panel)
	var list_inner := Panel.new()
	list_inner.position = Vector2(10, 38)
	list_inner.size = Vector2(148, 222)
	list_inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#1c1626"), UI.BORDER))
	add_child(list_inner)

	var list := VBoxContainer.new()
	list.position = Vector2(14, 42)
	list.size = Vector2(140, 214)
	list.add_theme_constant_override("separation", 1)
	add_child(list)

	for w in Data.worlds:
		var wid := int(w["id"])
		var b := UI.make_button("%d  %s" % [wid, str(w["name"])], 7, Vector2(140, 19))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = str(w.get("desc", ""))
		b.pressed.connect(func(): _select_world(wid))
		list.add_child(b)
		world_buttons.append(b)
		if not Save.is_world_unlocked(wid):
			b.disabled = true
			b.text = "%d  ???" % wid

	# --- selected world -----------------------------------------------------
	var panel := UI.make_panel(Rect2(166, 36, 306, 226), Color.WHITE)
	add_child(panel)
	var inner := Panel.new()
	inner.position = Vector2(168, 38)
	inner.size = Vector2(302, 222)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#1c1626"), UI.BORDER))
	add_child(inner)

	world_title = UI.make_title("", 12, UI.GOLD)
	world_title.position = Vector2(176, 44)
	world_title.size = Vector2(286, 18)
	add_child(world_title)

	world_desc = UI.make_label("", 7, UI.MUTED)
	world_desc.position = Vector2(176, 62)
	world_desc.size = Vector2(286, 30)
	add_child(world_desc)

	level_box = VBoxContainer.new()
	level_box.position = Vector2(176, 94)
	level_box.size = Vector2(286, 156)
	level_box.add_theme_constant_override("separation", 2)
	add_child(level_box)

	var hint := UI.make_label("Zgjidh një nivel. Yjet tregojnë nivelet e përfunduara.", 7,
		Color(0.68, 0.62, 0.72), HORIZONTAL_ALIGNMENT_CENTER)
	hint.position = Vector2(168, 248)
	hint.size = Vector2(302, 12)
	add_child(hint)


func _select_world(wid: int) -> void:
	if wid < 1 or wid > 10:
		return
	postgame_mode = false
	selected_world = wid
	if wid > 1 and not Save.is_world_unlocked(wid):
		return
	for i in range(world_buttons.size()):
		var b := world_buttons[i]
		b.add_theme_color_override("font_color", UI.GOLD if i + 1 == wid else UI.TEXT)
		b.add_theme_color_override("font_focus_color", UI.GOLD)

	var w: Dictionary = Data.world_by_id.get(wid, {})
	world_title.text = str(w.get("name", "BOTA %d" % wid))
	world_desc.text = str(w.get("desc", ""))
	var theme := str(w.get("theme", "forest"))
	var bg_path := "res://assets/backgrounds/%s/sky.png" % theme
	if ResourceLoader.exists(bg_path):
		background.texture = load(bg_path)
	if postgame_button:
		postgame_button.disabled = false
	_clear_levels()

	for l in Data.levels_in_world(wid):
		_add_level_button(l)


func _open_postgame() -> void:
	if not bool(Save.data.get("postgame_unlocked", false)):
		Game.toast.emit("Përfundo historinë për të hapur provat.", Color("#ff8a6a"))
		return
	postgame_mode = true
	selected_world = 11
	for b in world_buttons:
		b.add_theme_color_override("font_color", UI.TEXT)
	world_title.text = "PROVAT E KUJTESËS"
	world_desc.text = "Tre prova të vështira pas fundit. Vetëm kujtimet dhe mjeshtëria të mbajnë gjallë."
	var bg_path := "res://assets/backgrounds/storm/sky.png"
	if ResourceLoader.exists(bg_path):
		background.texture = load(bg_path)
	_clear_levels()
	for id in [51, 52, 53]:
		var l := Data.get_level(id)
		if not l.is_empty():
			_add_level_button(l, true)


func _clear_levels() -> void:
	for c in level_box.get_children():
		c.queue_free()


func _add_level_button(l: Dictionary, postgame: bool = false) -> void:
	var id := int(l["id"])
	var locked := not Save.is_level_unlocked(id)
	var completed := Save.is_level_completed(id)
	var prefix := "★ " if completed else ("· " if not locked else "× ")
	var label := "%s%s" % [prefix, str(l.get("name", "Nivel"))]
	if postgame:
		label = "%s%s" % [prefix, str(l.get("name", "Provë"))]
	var b := UI.make_button(label, 8, Vector2(286, 26))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.tooltip_text = str(l.get("objective", ""))
	b.disabled = locked
	if completed:
		b.add_theme_color_override("font_color", UI.GOLD)
	if locked:
		b.text = "×  ???  (Niveli %d)" % id
	b.pressed.connect(func():
		Audio.sfx("click")
		Router.game(id))
	level_box.add_child(b)
