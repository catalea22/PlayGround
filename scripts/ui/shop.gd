extends CanvasLayer
## Merchant shop. Purchases are permanent and saved immediately.

var root: Control
var title_label: Label
var coins_label: Label
var list_box: VBoxContainer
var scroll: ScrollContainer
var shop_id := ""
var was_paused := false
var feedback: Label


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
	dim.color = Color(0.02, 0.01, 0.04, 0.76)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var frame := UI.make_panel(Rect2(18, 18, 444, 234), Color.WHITE)
	root.add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(20, 20)
	inner.size = Vector2(440, 230)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#20182a"), UI.BORDER))
	root.add_child(inner)

	title_label = UI.make_title("DYQANI", 15, UI.GOLD)
	title_label.position = Vector2(30, 26)
	title_label.size = Vector2(300, 20)
	root.add_child(title_label)

	var coin_icon := UI.make_icon("res://assets/ui/icon_coin.png", Vector2(12, 12))
	coin_icon.position = Vector2(356, 30)
	root.add_child(coin_icon)
	coins_label = UI.make_label("0", 9, UI.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	coins_label.position = Vector2(372, 28)
	coins_label.size = Vector2(76, 14)
	root.add_child(coins_label)

	var hint := UI.make_label("Bli me monedha. Objektet mbeten të tuat përgjithmonë.", 7, UI.MUTED)
	hint.position = Vector2(30, 48)
	hint.size = Vector2(300, 12)
	root.add_child(hint)

	scroll = ScrollContainer.new()
	scroll.position = Vector2(28, 64)
	scroll.size = Vector2(424, 152)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 3)
	scroll.add_child(list_box)

	feedback = UI.make_label("", 8, UI.GREEN, HORIZONTAL_ALIGNMENT_CENTER)
	feedback.position = Vector2(30, 218)
	feedback.size = Vector2(300, 12)
	root.add_child(feedback)

	var close := UI.make_button("Mbyll", 9, Vector2(80, 20))
	close.position = Vector2(370, 216)
	close.pressed.connect(close_shop)
	root.add_child(close)


func open(id: String = "") -> void:
	if id != "":
		shop_id = id
	was_paused = get_tree().paused
	get_tree().paused = true
	visible = true
	feedback.text = ""
	_refresh()
	if list_box.get_child_count() > 0:
		for c in list_box.get_child(0).get_children():
			if c is Button:
				(c as Button).grab_focus()
				break


func close_shop() -> void:
	Audio.sfx("click")
	visible = false
	get_tree().paused = was_paused


func _shop_data() -> Dictionary:
	if shop_id == "":
		return {}
	if Data.shops.has(shop_id):
		var s: Dictionary = Data.shops[shop_id].duplicate(true)
		s["id"] = shop_id
		return s
	return {}


func _refresh() -> void:
	var shop := _shop_data()
	title_label.text = str(shop.get("name", "Tregtari"))
	coins_label.text = str(int(Save.data.get("coins", 0)))
	for c in list_box.get_children():
		list_box.remove_child(c)
		c.queue_free()
	var items: Array = shop.get("items", [])
	for item_id in items:
		_add_row(str(item_id))


func _add_row(item_id: String) -> void:
	var item: Dictionary = Data.item_by_id.get(item_id, {})
	if item.is_empty():
		return
	var row := Panel.new()
	row.custom_minimum_size = Vector2(414, 36)
	row.add_theme_stylebox_override("panel", UI.panel_style(Color("#2a2036"), Color("#4a3a54")))
	list_box.add_child(row)

	var icon := UI.make_icon(Data.item_icon_path(item), Vector2(16, 16))
	icon.position = Vector2(7, 10)
	row.add_child(icon)

	var name_label := UI.make_label(str(item.get("name", item_id)), 8, UI.TEXT)
	name_label.position = Vector2(30, 4)
	name_label.size = Vector2(210, 12)
	row.add_child(name_label)

	var desc := UI.make_label(str(item.get("desc", "")), 7, UI.MUTED)
	desc.position = Vector2(30, 16)
	desc.size = Vector2(250, 16)
	row.add_child(desc)

	var price := int(item.get("price", 0))
	var state := _state_text(item)
	var state_label := UI.make_label(state, 7, UI.GOLD)
	state_label.position = Vector2(280, 4)
	state_label.size = Vector2(78, 12)
	state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(state_label)

	var buy := UI.make_button("Bli", 8, Vector2(48, 18))
	buy.position = Vector2(360, 9)
	if price <= 0 or _maxed(item):
		buy.disabled = true
		buy.text = "—"
	buy.pressed.connect(func(): _buy(item_id, price))
	row.add_child(buy)


func _maxed(item: Dictionary) -> bool:
	var cat := str(item.get("cat", ""))
	if cat == "upgrade":
		var key := str(item.get("upgrade", ""))
		var count := int(Save.data.get("upgrades", {}).get(key, 0))
		var cap := 3 if key == "heart" else 1
		return count >= cap
	if cat == "consumable":
		return false
	return Save.has_item(str(item.get("id", "")))


func _state_text(item: Dictionary) -> String:
	var cat := str(item.get("cat", ""))
	var price := int(item.get("price", 0))
	if cat == "upgrade":
		var key := str(item.get("upgrade", ""))
		var count := int(Save.data.get("upgrades", {}).get(key, 0))
		var cap := 3 if key == "heart" else 1
		return "Niveli %d/%d" % [count, cap]
	if cat == "consumable":
		return "Keni: %d" % Game.consumable_count(str(item.get("id", "")))
	if Save.has_item(str(item.get("id", ""))):
		return "Zotëruar"
	return "%d monedha" % price


func _buy(item_id: String, price: int) -> void:
	if int(Save.data.get("coins", 0)) < price:
		feedback.text = "Nuk ke mjaft monedha."
		feedback.add_theme_color_override("font_color", UI.RED)
		Audio.sfx("select", 0.7)
		return
	if Game.buy_item(item_id):
		feedback.text = "Bleva: %s" % str(Data.item_by_id.get(item_id, {}).get("name", item_id))
		feedback.add_theme_color_override("font_color", UI.GREEN)
		call_deferred("_refresh")
	else:
		feedback.text = "Ky objekt nuk mund të blihet tani."
		feedback.add_theme_color_override("font_color", UI.RED)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_shop()
