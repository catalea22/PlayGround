extends Area2D
## Collectible coin, crystal, heart, quest item, page or memory.

var kind := "coin"
var amount := 1
var item_name := ""
var quest_data: Dictionary = {}
var sprite: Sprite2D
var base_y := 0.0
var t := 0.0
var collected := false
var magnet := false
var glow: CPUParticles2D


func _ready() -> void:
	z_index = 6
	base_y = position.y
	t = randf() * TAU
	_build_sprite()
	body_entered.connect(_on_body_entered)
	if kind == "crystal" or kind == "memory" or kind == "page":
		_build_glow()


func _build_sprite() -> void:
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match kind:
		"coin":
			sprite.texture = load("res://assets/ui/icon_coin.png")
			sprite.scale = Vector2(0.85, 0.85)
		"crystal":
			sprite.texture = load("res://assets/ui/icon_crystal.png")
			sprite.scale = Vector2(0.9, 0.9)
		"heart":
			sprite.texture = load("res://assets/ui/icon_heart.png")
			sprite.scale = Vector2(0.9, 0.9)
		"page":
			sprite.texture = load("res://assets/ui/icon_page.png")
			sprite.scale = Vector2(0.9, 0.9)
		"memory":
			sprite.texture = load("res://assets/ui/icon_memory.png")
			sprite.scale = Vector2(0.9, 0.9)
		"symbol":
			sprite.texture = load("res://assets/ui/icon_symbol.png")
			sprite.scale = Vector2(0.9, 0.9)
		"quest":
			sprite.texture = load("res://assets/ui/icon_quest.png")
			sprite.scale = Vector2(0.9, 0.9)
			sprite.modulate = Color("#ffd76a")
		_:
			sprite.texture = load("res://assets/ui/icon_star.png")
	add_child(sprite)


func _build_glow() -> void:
	glow = CPUParticles2D.new()
	glow.texture = load("res://assets/effects/p_star.png")
	glow.amount = 6
	glow.lifetime = 0.8
	glow.direction = Vector2(0, -1)
	glow.spread = 180.0
	glow.initial_velocity_min = 4.0
	glow.initial_velocity_max = 12.0
	glow.gravity = Vector2.ZERO
	glow.scale_amount_min = 0.4
	glow.scale_amount_max = 0.9
	glow.emitting = true
	add_child(glow)


func _process(delta: float) -> void:
	if collected:
		return
	t += delta
	position.y = base_y + sin(t * 3.0) * 2.5
	if sprite:
		sprite.rotation = sin(t * 2.0) * 0.12
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and is_instance_valid(player):
		var dist := global_position.distance_to(player.global_position + Vector2(0, -12))
		if dist < Game.magnet_radius() and kind in ["coin", "crystal", "heart"]:
			global_position = global_position.move_toward(player.global_position + Vector2(0, -12), delta * 190.0)
		if dist < 9.0:
			_collect()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_collect()


func _collect() -> void:
	if collected:
		return
	collected = true
	match kind:
		"coin":
			Game.add_coins(amount)
		"crystal":
			Game.add_crystals(1)
		"heart":
			Game.heal(1)
		"quest":
			Game.add_quest_item(item_name, quest_data)
			Audio.sfx("quest", 1.2)
		"page":
			Game.add_page()
		"memory":
			Game.add_memory()
		"symbol":
			Game.add_secret()
		_:
			Game.add_coins(1)
	_spawn_sparkle()
	queue_free()


func _spawn_sparkle() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_star.png")
	p.amount = 7
	p.lifetime = 0.35
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 55.0
	p.gravity = Vector2(0, 90)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.1
	p.global_position = global_position
	p.z_index = 9
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.55).timeout.connect(p.queue_free)
