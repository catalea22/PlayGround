extends CanvasLayer
## Quest log — main and side missions with live progress.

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

	var title := UI.make_title("MISIONET", 16, UI.GOLD)
	title.position = Vector2(28, 18)
	title.size = Vector2(220, 20)
	root.add_child(title)

	var hint := UI.make_label("Misionet anësore janë opsionale, por shpërblejnë besnikërinë.", 7, UI.MUTED)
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
	list_box.add_theme_constant_override("separation", 4)
	scroll.add_child(list_box)

	var close := UI.make_button("Mbyll", 9, Vector2(80, 20))
	close.position = Vector2(364, 238)
	close.pressed.connect(close_quests)
	root.add_child(close)


func open() -> void:
	was_paused = get_tree().paused
	get_tree().paused = true
	visible = true
	_refresh()


func close_quests() -> void:
	Audio.sfx("click")
	visible = false
	get_tree().paused = was_paused


func _refresh() -> void:
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()
	for q in Data.quests:
		_add_quest(q)


func _add_quest(q: Dictionary) -> void:
	var qid := str(q.get("id", ""))
	var state: Dictionary = Save.quest_state(qid)
	var st := str(state.get("state", "new"))
	var need := int(q.get("need", 1))
	var count := int(state.get("count", 0))
	if st == "done":
		count = need
	var color := UI.MUTED
	var status := "I RI"
	if st == "active":
		color = UI.GOLD
		status = "NË VAZHDIM"
	elif st == "done":
		color = UI.GREEN
		status = "PËRFUNDUAR"

	var row := Panel.new()
	row.custom_minimum_size = Vector2(420, 52)
	row.add_theme_stylebox_override("panel", UI.panel_style(Color("#2a2036"), Color("#4a3a54")))
	list_box.add_child(row)

	var name_label := UI.make_label(str(q.get("name", qid)), 9, color)
	name_label.position = Vector2(8, 4)
	name_label.size = Vector2(260, 14)
	row.add_child(name_label)

	var npc := UI.make_label("Npc: %s  •  Niveli %d" % [str(q.get("npc", "")), int(q.get("level", 0))], 7, UI.MUTED)
	npc.position = Vector2(8, 18)
	npc.size = Vector2(250, 12)
	row.add_child(npc)

	var desc := UI.make_label(str(q.get("desc", "")), 7, UI.TEXT)
	desc.position = Vector2(8, 31)
	desc.size = Vector2(320, 18)
	row.add_child(desc)

	var status_label := UI.make_label(status, 8, color, HORIZONTAL_ALIGNMENT_RIGHT)
	status_label.position = Vector2(320, 4)
	status_label.size = Vector2(92, 12)
	row.add_child(status_label)

	var bar := UI.make_bar(float(count), float(need), color, Vector2(150, 5))
	bar.position = Vector2(262, 42)
	row.add_child(bar)
	var progress := UI.make_label("%d/%d" % [count, need], 7, color, HORIZONTAL_ALIGNMENT_RIGHT)
	progress.position = Vector2(350, 30)
	progress.size = Vector2(60, 12)
	row.add_child(progress)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_quests()
