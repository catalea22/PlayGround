extends Control
## Main menu — the title screen for MOTRAT E HUMBURA.

const InventoryScene := preload("res://scenes/ui/inventory.tscn")
const SettingsScene := preload("res://scenes/ui/settings.tscn")
const QuestsScene := preload("res://scenes/ui/quests.tscn")
const AchievementsScene := preload("res://scenes/ui/achievements.tscn")

var overlays: Dictionary = {}
var modal: Control
var continue_button: Button
var progress_label: Label
var _elara: AnimatedSprite2D
var _melissa: AnimatedSprite2D
var _float_t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_background()
	_build_characters()
	_build_menu()
	_build_footer()
	Audio.play_music("menu")
	_animate_in()


func _build_background() -> void:
	var sky := TextureRect.new()
	sky.texture = load("res://assets/backgrounds/forest/sky.png")
	sky.position = Vector2.ZERO
	sky.size = Vector2(480, 270)
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sky)

	for layer_name in ["far", "mid", "near"]:
		var path := "res://assets/backgrounds/forest/%s.png" % layer_name
		if not ResourceLoader.exists(path):
			continue
		var tr := TextureRect.new()
		tr.texture = load(path)
		tr.position = Vector2.ZERO
		tr.size = Vector2(480, 270)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.modulate = Color(1, 1, 1, 0.85 if layer_name == "far" else 0.95)
		add_child(tr)

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.06, 0.38)
	shade.position = Vector2.ZERO
	shade.size = Vector2(480, 270)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var glow := ColorRect.new()
	glow.color = Color(0.95, 0.76, 0.38, 0.06)
	glow.position = Vector2(250, 0)
	glow.size = Vector2(230, 270)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)

	if ResourceLoader.exists("res://assets/effects/p_firefly.png"):
		var fire := CPUParticles2D.new()
		fire.texture = load("res://assets/effects/p_firefly.png")
		fire.amount = 24
		fire.lifetime = 5.0
		fire.preprocess = 2.0
		fire.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		fire.emission_rect_extents = Vector2(230, 120)
		fire.direction = Vector2(0, -1)
		fire.spread = 180.0
		fire.initial_velocity_min = 2.0
		fire.initial_velocity_max = 7.0
		fire.gravity = Vector2.ZERO
		fire.scale_amount_min = 0.4
		fire.scale_amount_max = 0.9
		fire.position = Vector2(300, 130)
		fire.z_index = 1
		add_child(fire)


func _build_characters() -> void:
	var anims: Array = Data.characters.get("animations", [])
	var stage := Node2D.new()
	stage.position = Vector2(370, 224)
	stage.scale = Vector2(3.0, 3.0)
	add_child(stage)

	_add_shadow(stage, -31)
	_add_shadow(stage, 31)

	_elara = AnimatedSprite2D.new()
	_elara.sprite_frames = SpriteFramesFactory.from_character("res://assets/characters/elara_body.png", anims)
	_elara.position = Vector2(-31, -16)
	_elara.z_index = 2
	stage.add_child(_elara)
	_elara.play("idle")
	var elara_hair := AnimatedSprite2D.new()
	elara_hair.sprite_frames = SpriteFramesFactory.from_character("res://assets/characters/hair_bob.png", anims)
	elara_hair.position = Vector2(-31, -16)
	elara_hair.z_index = 3
	stage.add_child(elara_hair)
	elara_hair.play("idle")

	_melissa = AnimatedSprite2D.new()
	_melissa.sprite_frames = SpriteFramesFactory.from_character("res://assets/characters/melissa_body.png", anims)
	_melissa.position = Vector2(31, -16)
	_melissa.z_index = 2
	stage.add_child(_melissa)
	_melissa.play("idle")
	var melissa_hair := AnimatedSprite2D.new()
	melissa_hair.sprite_frames = SpriteFramesFactory.from_character("res://assets/characters/melissa_hair.png", anims)
	melissa_hair.position = Vector2(31, -16)
	melissa_hair.z_index = 3
	melissa_hair.modulate = Color("#b08068")
	stage.add_child(melissa_hair)
	melissa_hair.play("idle")

	# A soft warm light between the sisters.
	var halo := ColorRect.new()
	halo.color = Color(1.0, 0.82, 0.45, 0.10)
	halo.position = Vector2(322, 94)
	halo.size = Vector2(96, 130)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	halo.z_index = -1
	add_child(halo)


func _add_shadow(stage: Node2D, x: float) -> void:
	var shadow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(12):
		var a := TAU * float(i) / 12.0
		pts.append(Vector2(x + cos(a) * 8.0, 0.0 + sin(a) * 2.0))
	shadow.polygon = pts
	shadow.color = Color(0.02, 0.01, 0.04, 0.45)
	shadow.z_index = 0
	stage.add_child(shadow)


func _build_menu() -> void:
	var title := UI.make_title("MOTRAT E HUMBURA", 26, UI.GOLD)
	title.position = Vector2(20, 14)
	title.size = Vector2(440, 34)
	add_child(title)

	var sub := UI.make_label("Një udhëtim përtej frikës, për dashurinë që nuk humbet kurrë.",
		8, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(20, 48)
	sub.size = Vector2(440, 14)
	add_child(sub)

	var rule := ColorRect.new()
	rule.color = Color(0.96, 0.84, 0.42, 0.45)
	rule.position = Vector2(156, 64)
	rule.size = Vector2(168, 1)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rule)

	var menu := VBoxContainer.new()
	menu.position = Vector2(26, 72)
	menu.size = Vector2(172, 192)
	menu.add_theme_constant_override("separation", 1)
	add_child(menu)

	var entries := [
		["Lojë e Re", _new_game],
		["Vazhdo", _continue_game],
		["Zgjidh Nivelin", _open_world_map],
		["Inventari", _open_inventory],
		["Veshjet", _open_outfits],
		["Misionet", _open_quests],
		["Arritjet", _open_achievements],
		["Cilësimet", _open_settings],
		["Kreditet", _open_credits],
		["Dil", _quit_game],
	]
	for entry in entries:
		var b := UI.make_button(str(entry[0]), 8, Vector2(172, 18))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(entry[1])
		menu.add_child(b)
		if str(entry[0]) == "Vazhdo":
			continue_button = b

	if menu.get_child_count() > 0:
		(menu.get_child(0) as Button).grab_focus()


func _build_footer() -> void:
	progress_label = UI.make_label("", 7, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	progress_label.position = Vector2(250, 254)
	progress_label.size = Vector2(220, 12)
	add_child(progress_label)
	_refresh_progress()

	var hint := UI.make_label("Shqip  •  Godot 4.3  •  Versioni 1.0", 7, Color(0.72, 0.64, 0.74), HORIZONTAL_ALIGNMENT_LEFT)
	hint.position = Vector2(26, 254)
	hint.size = Vector2(210, 12)
	add_child(hint)


func _refresh_progress() -> void:
	if progress_label == null:
		return
	var completed: int = Save.data.get("completed", {}).size()
	progress_label.text = "%d/50 nivele  •  %d monedha  •  %d kristale" % [
		completed, int(Save.data.get("coins", 0)), int(Save.data.get("crystals", 0))]
	if continue_button:
		continue_button.text = "Vazhdo  (Niveli %d)" % clampi(int(Save.data.get("last_level", 1)), 1, 50)


func _animate_in() -> void:
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.35)


func _process(delta: float) -> void:
	_float_t += delta
	if _elara:
		_elara.position.y = -16.0 + sin(_float_t * 1.6) * 0.35
	if _melissa:
		_melissa.position.y = -16.0 + sin(_float_t * 1.6 + 1.4) * 0.35


func _new_game() -> void:
	var has_progress: bool = int(Save.data.get("stats", {}).get("levels_done", 0)) > 0 \
		or int(Save.data.get("coins", 0)) > 0 or Save.data.get("completed", {}).size() > 0
	if not has_progress:
		_start_new_game()
		return
	_confirm("Fillo një lojë të re?\nProgresi i ruajtur do të fshihet. Veshjet dhe arritjet gjithashtu.",
		"Fillo", _start_new_game)


func _start_new_game() -> void:
	Audio.sfx("click")
	Save.reset_game()
	Game.leave_level()
	Router.game(1)


func _continue_game() -> void:
	var lvl := clampi(int(Save.data.get("last_level", 1)), 1, 50)
	if not Save.is_level_unlocked(lvl):
		lvl = clampi(int(Save.data.get("unlocked_level", 1)), 1, 50)
	Audio.sfx("click")
	Router.game(lvl)


func _open_world_map() -> void:
	Audio.sfx("click")
	Router.world_map()


func _open_inventory() -> void:
	_open_overlay("inventory", InventoryScene)


func _open_outfits() -> void:
	_open_overlay("inventory", InventoryScene, "outfit")


func _open_settings() -> void:
	_open_overlay("settings", SettingsScene)


func _open_quests() -> void:
	_open_overlay("quests", QuestsScene)


func _open_achievements() -> void:
	_open_overlay("achievements", AchievementsScene)


func _open_credits() -> void:
	Audio.sfx("click")
	Router.goto("res://scenes/ui/credits.tscn")


func _quit_game() -> void:
	Audio.sfx("click")
	Save.save_game()
	get_tree().quit()


func _open_overlay(key: String, scene: PackedScene, category: String = "") -> void:
	Audio.sfx("click")
	var node = overlays.get(key)
	if node == null or not is_instance_valid(node):
		node = scene.instantiate()
		add_child(node)
		overlays[key] = node
	if node.has_method("open"):
		if category != "":
			node.open(category)
		else:
			node.open()


func _confirm(text: String, yes_text: String, on_yes: Callable) -> void:
	if modal and is_instance_valid(modal):
		modal.queue_free()
	modal = Control.new()
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(modal)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.04, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(dim)

	var panel := UI.make_panel(Rect2(90, 74, 300, 122), Color.WHITE)
	modal.add_child(panel)
	var inner := Panel.new()
	inner.position = Vector2(92, 76)
	inner.size = Vector2(296, 118)
	inner.add_theme_stylebox_override("panel", UI.panel_style(Color("#241a2e"), UI.BORDER))
	modal.add_child(inner)

	var label := UI.make_label(text, 9, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	label.position = Vector2(106, 88)
	label.size = Vector2(268, 54)
	modal.add_child(label)

	var row := HBoxContainer.new()
	row.position = Vector2(140, 154)
	row.size = Vector2(200, 24)
	row.add_theme_constant_override("separation", 8)
	modal.add_child(row)

	var yes := UI.make_button(yes_text, 9, Vector2(88, 22))
	yes.pressed.connect(func():
		modal.queue_free()
		modal = null
		on_yes.call())
	row.add_child(yes)
	var no := UI.make_button("Anulo", 9, Vector2(88, 22))
	no.pressed.connect(func():
		modal.queue_free()
		modal = null)
	row.add_child(no)
	yes.grab_focus()
