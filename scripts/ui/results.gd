extends CanvasLayer
## End-of-level results and navigation.

var root: Control
var content: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 44
	visible = false


func show_result(result: Dictionary, level_id: int) -> void:
	visible = true
	get_tree().paused = true
	if content and is_instance_valid(content):
		content.queue_free()
	content = Control.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(content)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.04, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_child(dim)

	var frame := UI.make_panel(Rect2(72, 26, 336, 218), Color.WHITE)
	content.add_child(frame)
	var inner := Panel.new()
	inner.position = Vector2(74, 28)
	inner.size = Vector2(332, 214)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#20182a"), UI.BORDER))
	content.add_child(inner)

	var l := Data.get_level(level_id)
	var title := UI.make_title("NIVELI U PËRFUNDUA", 17, UI.GOLD)
	title.position = Vector2(84, 34)
	title.size = Vector2(312, 24)
	content.add_child(title)

	var name_label := UI.make_label(str(l.get("name", "Niveli %d" % level_id)), 9, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	name_label.position = Vector2(84, 58)
	name_label.size = Vector2(312, 14)
	content.add_child(name_label)

	var world_label := UI.make_label(str(l.get("world_name", "")), 7, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	world_label.position = Vector2(84, 72)
	world_label.size = Vector2(312, 12)
	content.add_child(world_label)

	var rows := [
		["Monedha", str(int(result.get("coins", 0)))],
		["Kristale", str(int(result.get("crystals", 0)))],
		["Koha", Game.format_time(float(result.get("time", 0.0)))],
		["Dëmi i marrë", str(int(result.get("damage", 0)))],
		["Armiq të mposhtur", str(int(result.get("kills", 0)))],
		["Sekret", "Po" if bool(result.get("secret", false)) else "Jo"],
	]
	var y := 92
	for row in rows:
		var key := UI.make_label(str(row[0]), 8, UI.MUTED)
		key.position = Vector2(112, y)
		key.size = Vector2(160, 13)
		content.add_child(key)
		var value := UI.make_label(str(row[1]), 9, UI.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		value.position = Vector2(274, y - 1)
		value.size = Vector2(94, 14)
		content.add_child(value)
		y += 18

	if bool(result.get("perfect", false)):
		var perfect := UI.make_label("★ PERFEKTE — pa asnjë dëm ★", 8, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		perfect.position = Vector2(84, 196)
		perfect.size = Vector2(312, 14)
		content.add_child(perfect)

	var row := HBoxContainer.new()
	row.position = Vector2(96, 216)
	row.size = Vector2(288, 22)
	row.add_theme_constant_override("separation", 4)
	content.add_child(row)

	var next := UI.make_button("Niveli Tjetër", 9, Vector2(112, 22))
	next.pressed.connect(_next)
	row.add_child(next)
	var retry := UI.make_button("Provo Përsëri", 9, Vector2(96, 22))
	retry.pressed.connect(_retry)
	row.add_child(retry)
	var map := UI.make_button("Harta", 9, Vector2(68, 22))
	map.pressed.connect(_map)
	row.add_child(map)
	next.grab_focus()


func _game() -> Node:
	return get_tree().get_first_node_in_group("game_controller")


func _next() -> void:
	Audio.sfx("click")
	visible = false
	var game := _game()
	if game and game.has_method("next_level"):
		game.next_level()


func _retry() -> void:
	Audio.sfx("click")
	visible = false
	var game := _game()
	if game and game.has_method("retry_level"):
		game.retry_level()


func _map() -> void:
	Audio.sfx("click")
	visible = false
	var game := _game()
	if game and game.has_method("go_map"):
		game.go_map()
