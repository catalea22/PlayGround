extends Area2D
## Hostile projectile used by enemies and bosses.

var direction := Vector2.LEFT
var speed := 105.0
var damage := 1
var color := Color("#ffb8d0")
var life := 2.4
var gravity_force := 0.0
var velocity := Vector2.ZERO
var sprite: Sprite2D
var spin := 0.0


func _ready() -> void:
	z_index = 8
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/effects/fx_bolt.png")
	sprite.modulate = color
	sprite.scale = Vector2(0.75, 0.75)
	add_child(sprite)
	var trail := CPUParticles2D.new()
	trail.texture = load("res://assets/effects/p_ember.png")
	trail.amount = 7
	trail.lifetime = 0.3
	trail.direction = Vector2(-1, 0)
	trail.spread = 30.0
	trail.initial_velocity_min = 6.0
	trail.initial_velocity_max = 18.0
	trail.gravity = Vector2.ZERO
	trail.scale_amount_min = 0.5
	trail.scale_amount_max = 1.0
	trail.color = color
	trail.emitting = true
	add_child(trail)
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(life).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	if gravity_force != 0.0:
		velocity.y += gravity_force * delta
		position += velocity * delta
	else:
		position += direction * speed * delta
	spin += delta * 6.0
	rotation = spin


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("hurt"):
		body.hurt(damage, global_position)
	queue_free()
