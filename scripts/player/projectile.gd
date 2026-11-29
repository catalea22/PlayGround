extends Area2D
## Star bolt fired by Elara.

var direction := Vector2.RIGHT
var speed := 230.0
var damage := 2
var life := 1.5
var from_player := true
var sprite: Sprite2D
var trail: CPUParticles2D


func _ready() -> void:
	z_index = 8
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/effects/fx_bolt.png")
	sprite.scale = Vector2(0.9, 0.9)
	add_child(sprite)
	trail = CPUParticles2D.new()
	trail.texture = load("res://assets/effects/p_spark.png")
	trail.amount = 12
	trail.lifetime = 0.3
	trail.direction = Vector2(-1, 0)
	trail.spread = 40.0
	trail.initial_velocity_min = 8.0
	trail.initial_velocity_max = 22.0
	trail.gravity = Vector2.ZERO
	trail.scale_amount_min = 0.6
	trail.scale_amount_max = 1.4
	trail.emitting = true
	add_child(trail)
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()
	get_tree().create_timer(life).timeout.connect(_expire)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	rotation += delta * 8.0


func _on_body_entered(body: Node) -> void:
	if body.has_method("hit"):
		body.hit(damage, "magic", global_position)
	_spawn_burst()
	queue_free()


func _expire() -> void:
	if is_instance_valid(self) and is_inside_tree():
		_spawn_burst()
		queue_free()


func _spawn_burst() -> void:
	if not is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_star.png")
	p.amount = 8
	p.lifetime = 0.28
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 60.0
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	p.global_position = global_position
	p.z_index = 9
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.5).timeout.connect(p.queue_free)
