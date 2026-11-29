extends Node
## Development smoke test: builds every level and opens every menu once.

var failures: Array[String] = []


func _ready() -> void:
	print("=== MOTRAT E HUMBURA smoke test ===")
	await get_tree().process_frame
	_test_data()
	await _test_levels()
	await _test_menus()
	await _test_gameplay()
	print("=== RESULT ===")
	if failures.is_empty():
		print("ALL CHECKS PASSED")
	else:
		for f in failures:
			print("FAIL: " + f)
	get_tree().quit(1 if not failures.is_empty() else 0)


func _test_data() -> void:
	if Data.levels.size() != 50:
		failures.append("levels.json has %d entries, expected 50" % Data.levels.size())
	if Data.worlds.size() != 10:
		failures.append("worlds.json has %d entries, expected 10" % Data.worlds.size())
	if Data.items.is_empty():
		failures.append("items.json is empty")
	if Data.quests.size() < 8:
		failures.append("quests.json has fewer than 8 quests")
	if Data.achievements.size() < 15:
		failures.append("achievements.json has fewer than 15 achievements")
	for id in range(1, 51):
		var l := Data.get_level(id)
		if l.is_empty():
			failures.append("missing level data %d" % id)
		elif str(l.get("name", "")) == "":
			failures.append("level %d has no name" % id)
	for id in [51, 52, 53]:
		if Data.get_level(id).is_empty():
			failures.append("missing postgame level %d" % id)


func _test_levels() -> void:
	for id in range(1, 54):
		var data := Data.get_level(id)
		if data.is_empty():
			continue
		var builder := LevelBuilder.new()
		add_child(builder)
		builder.build(data)
		if builder.portal == null:
			failures.append("level %d has no portal" % id)
		if data.get("boss", null) != null and builder.boss == null:
			failures.append("level %d is missing its boss" % id)
		if builder.spawn_point == Vector2.ZERO:
			failures.append("level %d has no spawn point" % id)
		builder.queue_free()
		await get_tree().process_frame
	print("built all levels")


func _test_menus() -> void:
	var scenes := [
		"res://scenes/main/main.tscn",
		"res://scenes/ui/world_map.tscn",
		"res://scenes/ui/credits.tscn",
	]
	for path in scenes:
		var scene: PackedScene = load(path)
		if scene == null:
			failures.append("could not load " + path)
			continue
		var node := scene.instantiate()
		add_child(node)
		await get_tree().process_frame
		node.queue_free()
		await get_tree().process_frame

	var inventory = load("res://scenes/ui/inventory.tscn").instantiate()
	add_child(inventory)
	inventory.open("outfit")
	await get_tree().process_frame
	inventory.close_inventory()
	inventory.queue_free()
	await get_tree().process_frame

	var settings = load("res://scenes/ui/settings.tscn").instantiate()
	add_child(settings)
	settings.open()
	await get_tree().process_frame
	settings.close_settings()
	settings.queue_free()
	await get_tree().process_frame

	var shop = load("res://scenes/ui/shop.tscn").instantiate()
	add_child(shop)
	shop.open("tregetari")
	await get_tree().process_frame
	shop.close_shop()
	shop.queue_free()
	await get_tree().process_frame

	var quests = load("res://scenes/ui/quests.tscn").instantiate()
	add_child(quests)
	quests.open()
	await get_tree().process_frame
	quests.close_quests()
	quests.queue_free()
	await get_tree().process_frame

	var ach = load("res://scenes/ui/achievements.tscn").instantiate()
	add_child(ach)
	ach.open()
	await get_tree().process_frame
	ach.close_achievements()
	ach.queue_free()
	await get_tree().process_frame

	get_tree().paused = false
	print("opened all menus")


func _test_gameplay() -> void:
	Save.data["last_level"] = 1
	Save.data["story"]["intro_1"] = true
	Save.data["story"]["world_intro_1"] = true
	Router.payload = {"level_id": 1}
	var game_scene: PackedScene = load("res://scenes/world/game.tscn")
	var game = game_scene.instantiate()
	add_child(game)
	await get_tree().create_timer(1.2).timeout
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		failures.append("gameplay scene spawned no player")
		game.queue_free()
		return
	var start_x: float = player.global_position.x
	Input.action_press("move_right")
	await get_tree().create_timer(1.0).timeout
	Input.action_release("move_right")
	if player.global_position.x <= start_x + 4.0:
		failures.append("player did not move right")
	Input.action_press("jump")
	await get_tree().create_timer(0.1).timeout
	Input.action_release("jump")
	await get_tree().create_timer(0.25).timeout
	if player.global_position.y >= 224.0:
		failures.append("player did not jump")
	game.queue_free()
	await get_tree().process_frame


func fail(msg: String) -> void:
	failures.append(msg)
