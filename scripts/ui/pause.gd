extends CanvasLayer
## Pause menu — resume, inventory, settings, restart and navigation.

var root: Control
var panel: Panel
var opened := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	visible = false
	_build()


func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.04, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var frame := UI.make_panel(Rect2(120, 34, 240, 202), Color.WHITE)
	root.add_child(frame)
	panel = Panel.new()
	panel.position = Vector2(122, 36)
	panel.size = Vector2(236, 198)
	panel.add_theme_stylebox_override("panel", UI.panel_style(Color("#241a2e"), UI.BORDER))
	root.add_child(panel)

	var title := UI.make_title("PAUZË", 18, UI.GOLD)
	title.position = Vector2(130, 44)
	title.size = Vector2(220, 24)
	root.add_child(title)

	var subtitle := UI.make_label("Elara pushon një çast. Melissa pret.", 7, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	subtitle.position = Vector2(130, 68)
	subtitle.size = Vector2(220, 12)
	root.add_child(subtitle)

	var box := VBoxContainer.new()
	box.position = Vector2(146, 88)
	box.size = Vector2(188, 136)
	box.add_theme_constant_override("separation", 2)
	root.add_child(box)

	var entries := [
		["Vazhdo", _resume],
		["Inventari", _inventory],
		["Cilësimet", _settings],
		["Ruaj Lojën", _save],
		["Rihap Nivelin", _retry],
		["Harta e Botëve", _map],
		["Menuja Kryesore", _menu],
	]
	for entry in entries:
		var b := UI.make_button(str(entry[0]), 9, Vector2(188, 18))
		b.pressed.connect(entry[1])
		box.add_child(b)
	if box.get_child_count() > 0:
		(box.get_child(0) as Button).grab_focus()


func open() -> void:
	visible = true
	opened = true
	get_tree().paused = true
	var first := _first_button()
	if first:
		first.grab_focus()


func close() -> void:
	visible = false
	opened = false
	get_tree().paused = false


func _first_button() -> Button:
	for c in get_children():
		if c is Control:
			for n in c.find_children("*", "Button", true, false):
				return n as Button
	return null


func _resume() -> void:
	Audio.sfx("click")
	close()


func _game() -> Node:
	return get_tree().get_first_node_in_group("game_controller")


func _inventory() -> void:
	Audio.sfx("click")
	var game := _game()
	if game and game.has_method("open_inventory"):
		game.open_inventory()


func _settings() -> void:
	Audio.sfx("click")
	var game := _game()
	if game and game.has_method("open_settings"):
		game.open_settings()


func _save() -> void:
	Save.save_game()
	Game.toast.emit("Loja u ruajt", Color("#c9d86a"))
	Audio.sfx("checkpoint")


func _retry() -> void:
	Audio.sfx("click")
	get_tree().paused = false
	var game := _game()
	if game and game.has_method("retry_level"):
		game.retry_level()


func _map() -> void:
	Audio.sfx("click")
	get_tree().paused = false
	var game := _game()
	if game and game.has_method("go_map"):
		game.go_map()
	else:
		Router.world_map()


func _menu() -> void:
	Audio.sfx("click")
	get_tree().paused = false
	Game.leave_level()
	Save.save_game()
	Router.menu()


func _unhandled_input(event: InputEvent) -> void:
	if not opened:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
