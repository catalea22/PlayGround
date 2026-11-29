extends Node
## Development screenshot harness.

var out_dir := "/tmp/opencode/shots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	Save.data["story"]["intro_1"] = true
	Save.data["story"]["world_intro_1"] = true
	Save.data["last_level"] = 1
	Save.data["unlocked_level"] = 50
	Save.data["coins"] = 480
	Save.data["crystals"] = 18
	Save.data["inventory"]["outfit_pyllit"] = true
	Save.data["inventory"]["hat_lule"] = true
	Save.data["postgame_unlocked"] = true
	Save.data["settings"]["touch"] = false
	Save.data["settings"]["shake"] = false

	await _shot("res://scenes/main/main.tscn", "main", 1.6)
	await _shot("res://scenes/ui/world_map.tscn", "world_map", 1.0)

	# --- level 1 gameplay --------------------------------------------------
	Router.payload = {"level_id": 1}
	var game = load("res://scenes/world/game.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(1.4).timeout
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.global_position.x += 260
	await get_tree().create_timer(1.0).timeout
	await _capture("gameplay")
	game.show_dialogue([
		{"speaker": "Elara", "portrait": "elara_worried",
			"text": "Shtëpia është e heshtur. Derë e hapur, çaji i ftohur, dhe asnjë gjurmë e Melissa-s përveç kësaj fjongoje të kuqe."},
		{"speaker": "Melissa", "portrait": "melissa_neutral",
			"text": "Mos e kërko, Elara. Ka gjëra që duhet t'i lëmë të shkojnë."},
	])
	await get_tree().create_timer(0.9).timeout
	await _capture("dialogue")
	game.dialogue._close()
	await get_tree().process_frame
	game.queue_free()
	await get_tree().process_frame

	# --- boss level --------------------------------------------------------
	Router.payload = {"level_id": 10}
	var boss_game = load("res://scenes/world/game.tscn").instantiate()
	add_child(boss_game)
	await get_tree().create_timer(1.2).timeout
	var p2 := get_tree().get_first_node_in_group("player")
	if p2 and boss_game.builder and boss_game.builder.boss:
		p2.global_position = Vector2(boss_game.builder.boss_arena_start + 30, 200)
	await get_tree().create_timer(1.6).timeout
	await _capture("boss_intro")
	if boss_game.dialogue:
		boss_game.dialogue._close()
	await get_tree().process_frame
	if boss_game.builder and boss_game.builder.boss:
		boss_game.builder.boss.activate()
	await get_tree().create_timer(1.0).timeout
	await _capture("boss_fight")
	boss_game.queue_free()
	await get_tree().process_frame

	# --- overlays ----------------------------------------------------------
	var inv = load("res://scenes/ui/inventory.tscn").instantiate()
	add_child(inv)
	inv.open("outfit")
	await get_tree().create_timer(0.5).timeout
	await _capture("inventory")
	inv.close_inventory()
	inv.queue_free()
	await get_tree().process_frame

	var shop = load("res://scenes/ui/shop.tscn").instantiate()
	add_child(shop)
	shop.open("tregetari")
	await get_tree().create_timer(0.5).timeout
	await _capture("shop")
	shop.close_shop()
	shop.queue_free()
	await get_tree().process_frame

	var settings = load("res://scenes/ui/settings.tscn").instantiate()
	add_child(settings)
	settings.open()
	await get_tree().create_timer(0.5).timeout
	await _capture("settings")
	settings.close_settings()
	settings.queue_free()
	await get_tree().process_frame

	var quests = load("res://scenes/ui/quests.tscn").instantiate()
	add_child(quests)
	quests.open()
	await get_tree().create_timer(0.5).timeout
	await _capture("quests")
	quests.close_quests()
	quests.queue_free()
	await get_tree().process_frame

	var ach = load("res://scenes/ui/achievements.tscn").instantiate()
	add_child(ach)
	ach.open()
	await get_tree().create_timer(0.5).timeout
	await _capture("achievements")
	ach.close_achievements()
	ach.queue_free()
	await get_tree().process_frame

	var results = load("res://scenes/ui/results.tscn").instantiate()
	add_child(results)
	results.show_result({"coins": 34, "crystals": 3, "time": 96.0, "damage": 0,
		"kills": 7, "secret": true, "perfect": true}, 4)
	await get_tree().create_timer(0.5).timeout
	await _capture("results")
	results.queue_free()
	get_tree().paused = false
	await get_tree().process_frame

	await _shot("res://scenes/ui/credits.tscn", "credits", 0.9)
	await _shot("res://scenes/ui/ending.tscn", "ending", 1.4)
	get_tree().quit()


func _shot(path: String, name: String, wait: float) -> void:
	var node = load(path).instantiate()
	add_child(node)
	await get_tree().create_timer(wait).timeout
	await _capture(name)
	node.queue_free()
	await get_tree().process_frame


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("NO IMAGE ", name)
		return
	img.save_png("%s/%s.png" % [out_dir, name])
	print("saved ", name, " ", img.get_width(), "x", img.get_height())
