extends Area2D
## Campfire checkpoint. Interact to make it the respawn point.

var lit := false
var sprite: Sprite2D
var glow: CPUParticles2D
var enabled := true


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/props/common/checkpoint.png")
	sprite.position = Vector2(0, -20)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	glow = CPUParticles2D.new()
	glow.texture = load("res://assets/effects/p_ember.png")
	glow.amount = 5
	glow.lifetime = 0.8
	glow.direction = Vector2(0, -1)
	glow.spread = 25.0
	glow.initial_velocity_min = 5.0
	glow.initial_velocity_max = 14.0
	glow.gravity = Vector2(0, -8)
	glow.position = Vector2(0, -28)
	glow.emitting = false
	add_child(glow)


func prompt() -> String:
	return "Pika e kontrollit është aktive" if lit else "Aktivizo pikën e kontrollit"


func interact(_player: Node) -> void:
	if lit:
		Audio.sfx("select", 0.9, 0.4)
		return
	lit = true
	enabled = false
	sprite.texture = load("res://assets/props/common/checkpoint_lit.png")
	glow.emitting = true
	Game.set_checkpoint(global_position)
	Audio.sfx("checkpoint")
	_sparkle()


func _sparkle() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_star.png")
	p.amount = 12
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 60.0
	p.gravity = Vector2(0, -20)
	p.position = Vector2(0, -24)
	p.emitting = true
	add_child(p)
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)
