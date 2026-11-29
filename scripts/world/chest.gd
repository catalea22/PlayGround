extends Area2D
## Treasure chest. Secret chests award a symbol and count toward exploration.

var secret := false
var opened := false
var reward := 20
var sprite: Sprite2D
var enabled := true


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/props/common/chest.png")
	sprite.position = Vector2(0, -10)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	if secret:
		var glow := CPUParticles2D.new()
		glow.texture = load("res://assets/effects/p_star.png")
		glow.amount = 5
		glow.lifetime = 1.0
		glow.direction = Vector2(0, -1)
		glow.spread = 180.0
		glow.initial_velocity_min = 3.0
		glow.initial_velocity_max = 10.0
		glow.gravity = Vector2(0, -4)
		glow.position = Vector2(0, -10)
		glow.emitting = true
		add_child(glow)


func prompt() -> String:
	return "Arka është e hapur" if opened else ("Hap arkën sekrete" if secret else "Hap arkën")


func interact(_player: Node) -> void:
	if opened:
		return
	opened = true
	enabled = false
	sprite.texture = load("res://assets/props/common/chest_open.png")
	Game.add_coins(reward)
	if secret:
		Game.add_secret()
	Audio.sfx("chest")
	_sparkle()


func _sparkle() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_star.png")
	p.amount = 14
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 70.0
	p.gravity = Vector2(0, 120)
	p.position = Vector2(0, -14)
	p.emitting = true
	add_child(p)
	get_tree().create_timer(0.9).timeout.connect(p.queue_free)
