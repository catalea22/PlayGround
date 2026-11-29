extends Node2D
## Level runtime: builds the world, follows the player, runs bosses and story.

const PlayerScene := preload("res://scenes/player/player.tscn")
const HUDScene := preload("res://scenes/ui/hud.tscn")
const DialogueScene := preload("res://scenes/ui/dialogue.tscn")
const PauseScene := preload("res://scenes/ui/pause.tscn")
const ShopScene := preload("res://scenes/ui/shop.tscn")
const InventoryScene := preload("res://scenes/ui/inventory.tscn")
const SettingsScene := preload("res://scenes/ui/settings.tscn")
const ResultsScene := preload("res://scenes/ui/results.tscn")

var level_id := 1
var builder: LevelBuilder
var player
var camera: Camera2D
var hud
var dialogue
var pause_menu
var shop_overlay
var inventory_overlay
var settings_overlay
var results_overlay

var level_completed := false
var boss_intro_shown := false
var boss_triggered := false
var shake_strength := 0.0
var shake_time := 0.0
var playtime_tick := 0.0
var ambience: CPUParticles2D


func _ready() -> void:
	add_to_group("game_controller")
	level_id = int(Router.payload.get("level_id", Save.data.get("last_level", 1)))
	if level_id < 1:
		level_id = 1
	Game.start_level(level_id)
	_build_background()
	builder = LevelBuilder.new()
	add_child(builder)
	builder.build(Game.level_data)
	_spawn_player()
	_setup_camera()
	_build_overlays()
	Audio.play_music(str(Game.level_data.get("music", "forest")))
	Game.player_died.connect(_on_player_died)
	Game.boss_ended.connect(_on_boss_ended)
	Router.fade_in(0.4)
	_show_intro()


func _build_background() -> void:
	var theme := str(Game.level_data.get("theme", "forest"))
	var pb := ParallaxBackground.new()
	add_child(pb)
	var files := ["sky.png", "far.png", "mid.png", "near.png"]
	var scales := [0.0, 0.08, 0.22, 0.42]
	for i in range(files.size()):
		var path := "res://assets/backgrounds/%s/%s" % [theme, files[i]]
		if not ResourceLoader.exists(path):
			continue
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(scales[i], 0.02)
		layer.motion_mirroring = Vector2(480, 0)
		var s := Sprite2D.new()
		s.texture = load(path)
		s.centered = false
		s.position = Vector2.ZERO
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.add_child(s)
		pb.add_child(layer)


func _spawn_player() -> void:
	player = PlayerScene.instantiate()
	player.position = builder.spawn_point
	add_child(player)
	player.prompt_changed.connect(_on_prompt)
	player.shook.connect(shake)


func _setup_camera() -> void:
	camera = Camera2D.new()
	camera.position = Vector2(0, -52)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.5
	camera.limit_left = 0
	camera.limit_right = builder.total * 16
	camera.limit_top = 0
	camera.limit_bottom = 272
	camera.zoom = Vector2.ONE
	player.add_child(camera)
	camera.make_current()
	_add_ambience()


func _add_ambience() -> void:
	var theme := str(Game.level_data.get("theme", "forest"))
	var texture_name := "p_firefly.png"
	var amount := 10
	var gravity := Vector2.ZERO
	var velocity := 8.0
	match theme:
		"snow":
			texture_name = "p_snow.png"
			amount = 26
			gravity = Vector2(0, 14)
			velocity = 10.0
		"desert":
			texture_name = "p_sand.png"
			amount = 24
			gravity = Vector2(18, 4)
			velocity = 18.0
		"storm":
			texture_name = "p_rain.png"
			amount = 34
			gravity = Vector2(-10, 80)
			velocity = 40.0
		"swamp":
			texture_name = "p_bubble.png"
			amount = 12
			gravity = Vector2(0, -6)
			velocity = 5.0
		"castle":
			texture_name = "p_ember.png"
			amount = 16
			gravity = Vector2(0, -10)
			velocity = 10.0
		"meadow":
			texture_name = "p_petal.png"
			amount = 16
			gravity = Vector2(6, 5)
			velocity = 12.0
		"crystal":
			texture_name = "p_star.png"
			amount = 14
			gravity = Vector2.ZERO
			velocity = 6.0
		"ancient":
			texture_name = "p_leaf_warm.png"
			amount = 14
			gravity = Vector2(4, 5)
			velocity = 10.0
		_:
			texture_name = "p_firefly.png"
			amount = 10
			gravity = Vector2.ZERO
			velocity = 8.0
	var path := "res://assets/effects/%s" % texture_name
	if not ResourceLoader.exists(path):
		return
	ambience = CPUParticles2D.new()
	ambience.texture = load(path)
	ambience.amount = amount
	ambience.lifetime = 5.0
	ambience.preprocess = 2.0
	ambience.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ambience.emission_rect_extents = Vector2(280, 160)
	ambience.direction = Vector2(0, -1)
	ambience.spread = 180.0
	ambience.initial_velocity_min = velocity * 0.4
	ambience.initial_velocity_max = velocity
	ambience.gravity = gravity
	ambience.scale_amount_min = 0.4
	ambience.scale_amount_max = 1.0
	ambience.position = Vector2(0, -60)
	ambience.z_index = 12
	ambience.local_coords = false
	camera.add_child(ambience)


func _build_overlays() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)
	dialogue = DialogueScene.instantiate()
	add_child(dialogue)


func _process(delta: float) -> void:
	if Game.run_active and not level_completed:
		playtime_tick += delta
		if playtime_tick > 8.0:
			playtime_tick = 0.0
			Save.add_playtime(8.0)
		if builder and builder.boss and not boss_intro_shown and player:
			if player.global_position.x > builder.boss_arena_start:
				_boss_intro()
	if shake_time > 0.0:
		shake_time -= delta
		if camera:
			camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
		if shake_time <= 0:
			shake_strength = 0.0
			if camera:
				camera.offset = Vector2.ZERO


func _show_intro() -> void:
	await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return
	var lines: Array = []
	var l := Game.level_data
	if int(l.get("id", 1)) >= 51:
		lines.append({"speaker": "Elara", "portrait": "elara_neutral",
			"text": "Provat e Kujtesës. Këtu nuk ka histori — vetëm ajo që mbaj mend dhe ajo që kam harruar."})
	else:
		var world := int(l.get("world", 1))
		if int(l.get("id", 1)) % 5 == 1:
			var wkey := "world_intro_%d" % world
			var wtext := Data.world_story(world, "intro")
			if wtext != "" and Save.mark_seen(wkey):
				lines.append({"speaker": "Elara", "portrait": "elara_neutral", "text": wtext})
		var intro := Data.level_story(int(l.get("id", 1)), "intro")
		if intro != "" and Save.mark_seen("intro_%d" % int(l.get("id", 1))):
			lines.append({"speaker": "Elara", "portrait": "elara_neutral", "text": intro})
	if not lines.is_empty():
		show_dialogue(lines)


func _boss_intro() -> void:
	boss_intro_shown = true
	if builder.boss == null:
		return
	var boss_id := str(builder.boss.boss_id)
	var bname := Data.boss_name(boss_id)
	var intro: Array = Data.boss_story(boss_id, "intro", [])
	var lines: Array = []
	var portrait := _boss_portrait(boss_id)
	for text in intro:
		lines.append({"speaker": bname, "portrait": portrait, "text": str(text)})
	lines.append({"speaker": "Elara", "portrait": "elara_angry", "text": "Nuk kam ardhur të luftoj për lavdi. Kam ardhur për motrën time."})
	Audio.play_music("kucedra")
	show_dialogue(lines, _activate_boss)


func _boss_portrait(boss_id: String) -> String:
	match boss_id:
		"kucedra": return "kucedra"
		"gardiani_fushave", "mbreti_hirit", "kujdestari_lashtë": return "elder"
		"zonja_hijeve", "perbindeshi_kenetes": return "ghost"
		"golemi_kristalor", "dragoi_akullit": return "hermit"
	return "ghost"


func _activate_boss() -> void:
	if builder.boss and is_instance_valid(builder.boss):
		builder.boss.activate()
		boss_triggered = true


func _on_boss_ended() -> void:
	if builder.portal:
		builder.portal.locked = false
	Game.add_memory()
	Audio.play_music(str(Game.level_data.get("music", "forest")))
	var boss_id := str(builder.boss.boss_id) if builder.boss else "kucedra"
	var bname := Data.boss_name(boss_id)
	var defeat := str(Data.boss_story(boss_id, "defeat", ""))
	var lines: Array = []
	if defeat != "":
		lines.append({"speaker": bname, "portrait": _boss_portrait(boss_id), "text": defeat})
	if int(level_id) == 50:
		lines.append({"speaker": "Elara", "portrait": "elara_sad", "text": "Melissa... të gjeta. Tani të lutem, hapu."})
	else:
		lines.append({"speaker": "Elara", "portrait": "elara_neutral", "text": "Fragmenti i kujtimit u bashkua me shkopin tim. Porta është e hapur."})
	show_dialogue(lines, func(): Game.toast.emit("Porta drejt fundit është e hapur", Color("#ffd76a")))


func _on_prompt(text: String) -> void:
	if hud and hud.has_method("show_prompt"):
		hud.show_prompt(text)


func shake(amount: float) -> void:
	if not bool(Save.data["settings"].get("shake", true)):
		return
	shake_strength = maxf(shake_strength, amount)
	shake_time = 0.18


func show_dialogue(lines: Array, callback: Callable = Callable()) -> void:
	if dialogue == null:
		return
	dialogue.show_lines(lines, callback)


func complete_level() -> void:
	if level_completed:
		return
	if Game.boss_active:
		Game.toast.emit("Mposht rojtarin para se të kalosh!", Color("#ff8a6a"))
		return
	level_completed = true
	Game.hud_locked = true
	if player:
		player.velocity = Vector2.ZERO
	var lines: Array = []
	if int(level_id) < 51:
		var end_text := Data.level_story(int(level_id), "end")
		if end_text != "" and Save.mark_seen("end_%d" % int(level_id)):
			lines.append({"speaker": "Elara", "portrait": "elara_happy" if int(level_id) == 50 else "elara_neutral", "text": end_text})
	if int(level_id) == 50:
		lines.append({"speaker": "Melissa", "portrait": "melissa_happy", "text": "Elara... ti erdhe. Të gjeta. Më në fund, të dyja jemi këtu."})
	if not lines.is_empty():
		show_dialogue(lines, _finish_level_sequence)
	else:
		_finish_level_sequence()


func _finish_level_sequence() -> void:
	Game.finish_level()
	var result := {
		"level": level_id,
		"coins": Game.run_coins,
		"crystals": Game.run_crystals,
		"secret": Game.run_secret,
		"pages": Game.run_pages,
		"time": Game.run_time,
		"damage": Game.run_damage,
		"perfect": Game.run_damage == 0,
		"kills": Game.run_kills,
	}
	if level_id == 50:
		Router.goto("res://scenes/ui/ending.tscn")
	else:
		_open_results(result)


func _open_results(result: Dictionary) -> void:
	results_overlay = ResultsScene.instantiate()
	add_child(results_overlay)
	results_overlay.show_result(result, level_id)
	get_tree().paused = true


func next_level() -> void:
	if level_id == 50:
		Router.goto("res://scenes/ui/ending.tscn")
	elif level_id >= 51:
		go_map()
	else:
		Game.leave_level()
		Router.game(level_id + 1)


func retry_level() -> void:
	Game.leave_level()
	Router.game(level_id)


func go_map() -> void:
	Game.leave_level()
	Router.world_map()


func toggle_pause() -> void:
	if Game.dialogue_active or level_completed:
		return
	if shop_overlay and shop_overlay.visible:
		return
	if inventory_overlay and inventory_overlay.visible:
		return
	if settings_overlay and settings_overlay.visible:
		return
	if pause_menu and pause_menu.visible:
		pause_menu.close()
		return
	if pause_menu == null:
		pause_menu = PauseScene.instantiate()
		add_child(pause_menu)
	pause_menu.open()


func open_shop(id: int) -> void:
	var shop := Data.shop_for_level(id)
	if shop.is_empty():
		return
	if shop_overlay == null:
		shop_overlay = ShopScene.instantiate()
		add_child(shop_overlay)
	shop_overlay.open(str(shop["id"]))


func open_inventory() -> void:
	if inventory_overlay == null:
		inventory_overlay = InventoryScene.instantiate()
		add_child(inventory_overlay)
	inventory_overlay.open()


func open_settings() -> void:
	if settings_overlay == null:
		settings_overlay = SettingsScene.instantiate()
		add_child(settings_overlay)
	settings_overlay.open()


func _on_player_died() -> void:
	Game.toast.emit("Kthehu te pika e kontrollit", Color("#ff8a6a"))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if Game.dialogue_active:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()
