extends CanvasLayer
## Inventory, equipment and customization browser.

var root: Control
var list_box: VBoxContainer
var detail_icon: TextureRect
var detail_name: Label
var detail_desc: Label
var detail_state: Label
var action_button: Button
var coins_label: Label
var filter := "all"
var selected_id := ""
var was_paused := false
var tabs: Array[Button] = []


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
	dim.color = Color(0.02, 0.01, 0.04, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var frame := UI.make_panel(Rect2(8, 8, 464, 254), Color.WHITE)
	root.add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(10, 10)
	inner.size = Vector2(460, 250)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#20182a"), UI.BORDER))
	root.add_child(inner)

	var title := UI.make_title("INVENTARI", 16, UI.GOLD)
	title.position = Vector2(20, 16)
	title.size = Vector2(200, 20)
	root.add_child(title)

	coins_label = UI.make_label("", 8, UI.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	coins_label.position = Vector2(300, 20)
	coins_label.size = Vector2(160, 12)
	root.add_child(coins_label)

	var tabs_row := HBoxContainer.new()
	tabs_row.position = Vector2(20, 38)
	tabs_row.size = Vector2(440, 18)
	tabs_row.add_theme_constant_override("separation", 1)
	root.add_child(tabs_row)
	var tab_defs := [
		["Të gjitha", "all"], ["Veshje", "outfit"], ["Kokë", "hat"],
		["Shkopinj", "staff"], ["Flokë", "hair"], ["Ilaçe", "consumable"],
		["Përmirësime", "upgrade"],
	]
	for def in tab_defs:
		var b := UI.make_button(str(def[0]), 7, Vector2(61, 18))
		b.pressed.connect(func(): _set_filter(str(def[1])))
		tabs_row.add_child(b)
		tabs.append(b)

	var list_frame := Panel.new()
	list_frame.position = Vector2(20, 60)
	list_frame.size = Vector2(262, 188)
	list_frame.add_theme_stylebox_override("panel", UI.panel_style(Color("#181220"), Color("#4a3a54")))
	root.add_child(list_frame)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(24, 64)
	scroll.size = Vector2(254, 180)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 2)
	scroll.add_child(list_box)

	var detail_frame := Panel.new()
	detail_frame.position = Vector2(290, 60)
	detail_frame.size = Vector2(170, 188)
	detail_frame.add_theme_stylebox_override("panel", UI.panel_style(Color("#181220"), Color("#4a3a54")))
	root.add_child(detail_frame)

	detail_icon = TextureRect.new()
	detail_icon.position = Vector2(300, 68)
	detail_icon.size = Vector2(32, 32)
	detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(detail_icon)

	detail_name = UI.make_label("", 9, UI.GOLD)
	detail_name.position = Vector2(338, 68)
	detail_name.size = Vector2(114, 30)
	root.add_child(detail_name)

	detail_desc = UI.make_label("", 7, UI.TEXT)
	detail_desc.position = Vector2(300, 106)
	detail_desc.size = Vector2(150, 76)
	root.add_child(detail_desc)

	detail_state = UI.make_label("", 7, UI.MUTED)
	detail_state.position = Vector2(300, 186)
	detail_state.size = Vector2(150, 24)
	root.add_child(detail_state)

	action_button = UI.make_button("Pajis", 8, Vector2(150, 22))
	action_button.position = Vector2(300, 216)
	action_button.disabled = true
	action_button.pressed.connect(_action)
	root.add_child(action_button)

	var close := UI.make_button("Mbyll", 8, Vector2(64, 20))
	close.position = Vector2(396, 18)
	close.pressed.connect(close_inventory)
	root.add_child(close)


func open(category: String = "") -> void:
	was_paused = get_tree().paused
	get_tree().paused = true
	visible = true
	if category != "":
		filter = category
	selected_id = ""
	_refresh()


func close_inventory() -> void:
	Audio.sfx("click")
	visible = false
	get_tree().paused = was_paused


func _set_filter(f: String) -> void:
	filter = f
	selected_id = ""
	_refresh()


func _matches(item: Dictionary) -> bool:
	var cat := str(item.get("cat", ""))
	match filter:
		"all":
			return true
		"hair":
			return cat == "hair_style" or cat == "hair_color"
		_:
			return cat == filter


func _owned(item: Dictionary) -> bool:
	var cat := str(item.get("cat", ""))
	var id := str(item.get("id", ""))
	if cat == "consumable":
		return Game.consumable_count(id) > 0
	if cat == "upgrade":
		return int(Save.data.get("upgrades", {}).get(str(item.get("upgrade", "")), 0)) > 0
	return Save.has_item(id)


func _refresh() -> void:
	coins_label.text = "%d monedha  •  %d kristale" % [int(Save.data.get("coins", 0)), int(Save.data.get("crystals", 0))]
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()
	var shown := 0
	for item in Data.items:
		if not _matches(item):
			continue
		if not _owned(item):
			continue
		_add_item_row(item)
		shown += 1
	if shown == 0:
		var empty := UI.make_label("Asnjë objekt në këtë kategori.", 8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		empty.custom_minimum_size = Vector2(250, 40)
		list_box.add_child(empty)
		_clear_detail()
	elif selected_id == "":
		var first := _first_item()
		if first != "":
			_select(first)


func _first_item() -> String:
	for item in Data.items:
		if _matches(item) and _owned(item):
			return str(item.get("id", ""))
	return ""


func _add_item_row(item: Dictionary) -> void:
	var id := str(item.get("id", ""))
	var status := ""
	var cat := str(item.get("cat", ""))
	if cat == "consumable":
		status = "x%d" % Game.consumable_count(id)
	elif cat == "upgrade":
		status = "Niveli %d" % int(Save.data.get("upgrades", {}).get(str(item.get("upgrade", "")), 0))
	elif _is_equipped(item):
		status = "I pajisur"
	var b := UI.make_button("%s   %s" % [str(item.get("name", id)), status], 8, Vector2(248, 26))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.icon = load(Data.item_icon_path(item))
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 14)
	if _is_equipped(item):
		b.add_theme_color_override("font_color", UI.GOLD)
	b.pressed.connect(func(): _select(id))
	list_box.add_child(b)


func _is_equipped(item: Dictionary) -> bool:
	var cat := str(item.get("cat", ""))
	var slot := cat
	if cat == "hair_style" or cat == "hair_color":
		slot = cat
	var current := str(Save.data.get("equipped", {}).get(slot, ""))
	return current == str(item.get("id", ""))


func _select(id: String) -> void:
	selected_id = id
	var item: Dictionary = Data.item_by_id.get(id, {})
	if item.is_empty():
		_clear_detail()
		return
	detail_icon.texture = load(Data.item_icon_path(item))
	detail_name.text = str(item.get("name", id))
	detail_desc.text = str(item.get("desc", ""))
	var cat := str(item.get("cat", ""))
	var state := ""
	if cat == "consumable":
		state = "Sasia: %d" % Game.consumable_count(id)
	elif cat == "upgrade":
		var key := str(item.get("upgrade", ""))
		state = "Niveli: %d" % int(Save.data.get("upgrades", {}).get(key, 0))
	elif _is_equipped(item):
		state = "I pajisur tani."
	else:
		state = "Në inventar."
	detail_state.text = state

	action_button.disabled = false
	match cat:
		"outfit", "hat", "staff", "hair_style", "hair_color":
			action_button.text = "Hiq" if _is_equipped(item) else "Pajis"
		"consumable":
			action_button.text = "Përdor"
			action_button.disabled = Game.consumable_count(id) <= 0
		"upgrade":
			action_button.text = "I përhershëm"
			action_button.disabled = true
		_:
			action_button.text = "Shiko"
			action_button.disabled = true


func _clear_detail() -> void:
	selected_id = ""
	detail_icon.texture = null
	detail_name.text = "Asnjë objekt"
	detail_desc.text = "Eksploro nivelet për të gjetur veshje, ilaçe dhe thesare."
	detail_state.text = ""
	action_button.text = "Pajis"
	action_button.disabled = true


func _action() -> void:
	if selected_id == "":
		return
	var item: Dictionary = Data.item_by_id.get(selected_id, {})
	if item.is_empty():
		return
	var cat := str(item.get("cat", ""))
	if cat == "consumable":
		if Game.use_consumable(selected_id):
			Audio.sfx("heal")
			_refresh()
		return
	if cat == "upgrade":
		return
	if _is_equipped(item):
		var slot := cat
		Save.equip(slot, "")
	else:
		Game.equip_item(item)
	_refresh()
	_select(selected_id)
	_refresh_player()


func _refresh_player() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("refresh_look"):
		player.refresh_look()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_inventory()
