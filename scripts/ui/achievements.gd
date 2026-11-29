extends CanvasLayer
## Achievement list with saved progress.

var root: Control
var list_box: VBoxContainer
var was_paused := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 45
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

	var frame := UI.make_panel(Rect2(14, 10, 452, 250), Color.WHITE)
	root.add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(16, 12)
	inner.size = Vector2(448, 246)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#20182a"), UI.BORDER))
	root.add_child(inner)

	var title := UI.make_title("ARRITJET", 16, UI.GOLD)
	title.position = Vector2(28, 18)
	title.size = Vector2(220, 20)
	root.add_child(title)

	var unlocked: int = Save.data.get("achievements", {}).size()
	var hint := UI.make_label("%d nga %d arritje të zhbllokuara." % [unlocked, Data.achievements.size()], 7, UI.MUTED)
	hint.position = Vector2(28, 38)
	hint.size = Vector2(330, 12)
	root.add_child(hint)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(26, 56)
	scroll.size = Vector2(428, 178)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 3)
	scroll.add_child(list_box)

	var close := UI.make_button("Mbyll", 9, Vector2(80, 20))
	close.position = Vector2(364, 238)
	close.pressed.connect(close_achievements)
	root.add_child(close)


func open() -> void:
	was_paused = get_tree().paused
	get_tree().paused = true
	visible = true
	_refresh()


func close_achievements() -> void:
	Audio.sfx("click")
	visible = false
	get_tree().paused = was_paused


func _refresh() -> void:
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()
	for a in Data.achievements:
		_add_achievement(a)


func _add_achievement(a: Dictionary) -> void:
	var aid := str(a.get("id", ""))
	var done := Save.achievement_unlocked(aid)
	var goal := int(a.get("goal", 1))
	var progress := Save.achievement_progress(a)
	var color := UI.GOLD if done else UI.MUTED

	var row := Panel.new()
	row.custom_minimum_size = Vector2(420, 42)
	row.add_theme_stylebox_override("panel", UI.panel_style(Color("#2a2036"), Color("#4a3a54")))
	list_box.add_child(row)

	var icon := UI.make_icon(Data.item_icon_path({"icon": str(a.get("icon", "star"))}), Vector2(16, 16))
	icon.position = Vector2(8, 12)
	row.add_child(icon)

	var name_label := UI.make_label(str(a.get("name", aid)), 9, color)
	name_label.position = Vector2(30, 4)
	name_label.size = Vector2(250, 14)
	row.add_child(name_label)

	var desc := UI.make_label(str(a.get("desc", "")), 7, UI.MUTED)
	desc.position = Vector2(30, 18)
	desc.size = Vector2(300, 12)
	row.add_child(desc)

	var status := UI.make_label("★" if done else "%d/%d" % [progress, goal], 8, color, HORIZONTAL_ALIGNMENT_RIGHT)
	status.position = Vector2(340, 4)
	status.size = Vector2(72, 12)
	row.add_child(status)

	var bar := UI.make_bar(float(progress), float(goal), UI.GOLD if done else UI.TEAL, Vector2(160, 4))
	bar.position = Vector2(252, 33)
	row.add_child(bar)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_achievements()
