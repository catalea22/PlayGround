extends CharacterBody2D
## Data-driven enemy with patrol, chase, flight, shooting, ambush and jumping.

const EnemyProjectileScene := preload("res://scenes/enemies/enemy_projectile.tscn")
const HealthBarScript := preload("res://scripts/world/health_bar.gd")

var enemy_id := "kerpudha"
var meta: Dictionary = {}
var hp := 3
var max_hp := 3
var speed := 30.0
var damage := 1
var behavior := "walker"
var is_flyer := false
var dead := false

var sprite: AnimatedSprite2D
var contact: Area2D
var bar
var floor_ray: RayCast2D

var home := Vector2.ZERO
var dir := -1
var shoot_cd := 1.0
var jump_cd := 1.4
var hurt_flash := 0.0
var hit_cd := 0.0
var anim_timer := 0.0
var hover_t := 0.0
var aggro := false
var lunge_cd := 0.0
var patrol_range := 54.0


func _ready() -> void:
	meta = Data.enemies.get(enemy_id, {})
	if meta.is_empty():
		meta = {"hp": 3, "speed": 30, "damage": 1, "behavior": "walker", "frames": 6, "frame_w": 32, "frame_h": 32,
			"anims": {"idle": [0, 2, 5], "move": [2, 2, 9], "attack": [4, 2, 8]}}
	max_hp = int(meta.get("hp", 3))
	hp = max_hp
	speed = float(meta.get("speed", 30))
	damage = int(meta.get("damage", 1))
	behavior = str(meta.get("behavior", "walker"))
	is_flyer = behavior == "flyer" or behavior == "floater"
	home = global_position
	dir = -1 if randf() < 0.5 else 1
	z_index = 3
	_build_visuals()
	_build_contact()
	if not is_flyer:
		floor_ray = RayCast2D.new()
		floor_ray.position = Vector2(0, -4)
		floor_ray.target_position = Vector2(0, 18)
		floor_ray.collision_mask = 1
		floor_ray.enabled = true
		add_child(floor_ray)
		if meta.get("behavior", "") == "armored":
			modulate = Color(0.9, 0.95, 1.0)


func _build_visuals() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = SpriteFramesFactory.from_enemy_meta(Data.enemy_texture(enemy_id), meta)
	sprite.position = Vector2(0, -16)
	add_child(sprite)
	if sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
	bar = Node2D.new()
	bar.set_script(HealthBarScript)
	bar.position = Vector2(0, -36)
	add_child(bar)
	bar.setup(20.0, Color("#ff8a6a"))
	bar.set_ratio(1.0)
	bar.visible = false


func _build_contact() -> void:
	contact = Area2D.new()
	contact.collision_layer = 0
	contact.collision_mask = 2
	contact.monitorable = false
	var shape := RectangleShape2D.new()
	shape.size = Vector2(18, 20) if not is_flyer else Vector2(20, 18)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -11)
	contact.add_child(col)
	add_child(contact)
	contact.body_entered.connect(_on_contact)


func _physics_process(delta: float) -> void:
	if dead:
		return
	if Game.dialogue_active or Game.hud_locked:
		velocity = Vector2.ZERO
		return
	hurt_flash = maxf(0.0, hurt_flash - delta)
	hit_cd = maxf(0.0, hit_cd - delta)
	shoot_cd -= delta
	jump_cd -= delta
	lunge_cd -= delta
	anim_timer += delta
	sprite.modulate = Color(2.2, 2.2, 2.2) if hurt_flash > 0 else Color.WHITE

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var dist := 9999.0
	if player and is_instance_valid(player):
		dist = global_position.distance_to(player.global_position)
	aggro = dist < 150.0

	if is_flyer:
		_fly(delta, player, dist)
	else:
		_ground(delta, player, dist)
	_move_anim()
	if bar.visible:
		bar.set_ratio(float(hp) / float(max_hp))


func _fly(delta: float, player: Node2D, dist: float) -> void:
	hover_t += delta
	var target := home + Vector2(sin(hover_t * 1.7) * 26.0, cos(hover_t * 2.2) * 10.0)
	if player and dist < 150.0:
		target = player.global_position + Vector2(0, -20)
	var delta_v := target - global_position
	velocity = velocity.lerp(delta_v.normalized() * speed, delta * 3.0)
	if delta_v.length() > 2.0:
		dir = 1 if delta_v.x > 0 else -1
	move_and_slide()
	sprite.flip_h = dir < 0
	if dist < 170.0 and shoot_cd <= 0 and meta.get("extra", {}).get("proj", "") != "":
		_shoot(player)
		shoot_cd = 2.1


func _ground(delta: float, player: Node2D, dist: float) -> void:
	velocity.y = minf(420.0, velocity.y + 780.0 * delta)
	var chase := dist < 135.0 and player != null
	var want := 0.0
	match behavior:
		"shooter":
			want = 0.0
			if player and dist < 190.0:
				dir = 1 if player.global_position.x > global_position.x else -1
				if shoot_cd <= 0:
					_shoot(player)
					shoot_cd = 2.0
		"charger":
			if chase:
				dir = 1 if player.global_position.x > global_position.x else -1
				want = dir * speed * 1.5
			else:
				want = _patrol(delta)
		"ambusher":
			if dist < 80.0 and lunge_cd <= 0:
				lunge_cd = 2.0
				dir = 1 if player.global_position.x > global_position.x else -1
				velocity.y = -190.0
				velocity.x = dir * speed * 1.8
				_attack_anim()
			want = velocity.x
		"jumper":
			if jump_cd <= 0 and (chase or dist < 160.0):
				jump_cd = 1.6
				velocity.y = -220.0
				if player:
					dir = 1 if player.global_position.x > global_position.x else -1
				velocity.x = dir * speed * 1.2
				_attack_anim()
			want = velocity.x
		"armored":
			if chase:
				dir = 1 if player.global_position.x > global_position.x else -1
				want = dir * speed
			else:
				want = _patrol(delta)
		_:
			if chase:
				dir = 1 if player.global_position.x > global_position.x else -1
				want = dir * speed
			else:
				want = _patrol(delta)
	velocity.x = move_toward(velocity.x, want, 380.0 * delta)
	move_and_slide()
	sprite.flip_h = dir < 0
	if is_on_floor():
		_turn_at_edge()
		if behavior == "jumper" and jump_cd > 0.6 and velocity.x != 0:
			pass


func _patrol(_delta: float) -> float:
	if global_position.x < home.x - patrol_range:
		dir = 1
	elif global_position.x > home.x + patrol_range:
		dir = -1
	return dir * speed * 0.7


func _turn_at_edge() -> void:
	if floor_ray == null:
		return
	floor_ray.position.x = dir * 10.0
	if not floor_ray.is_colliding():
		dir *= -1
		velocity.x = dir * speed * 0.5


func _shoot(player: Node2D) -> void:
	if player == null:
		return
	_attack_anim()
	var p := EnemyProjectileScene.instantiate()
	p.global_position = global_position + Vector2(dir * 10, -16)
	p.direction = (player.global_position + Vector2(0, -12) - p.global_position).normalized()
	p.damage = damage
	p.color = _projectile_color()
	get_parent().add_child(p)
	Audio.sfx("magic_bolt", 0.75, 0.4)


func _projectile_color() -> Color:
	var proj := str(meta.get("extra", {}).get("proj", ""))
	match proj:
		"spore": return Color("#c9d86a")
		"web": return Color("#e8e0d0")
		"rock": return Color("#b98a56")
		"ice": return Color("#bfefff")
		"fire": return Color("#ff8a4a")
		"poison": return Color("#9fd86a")
		_: return Color("#ffb8d0")


func _attack_anim() -> void:
	if sprite.sprite_frames.has_animation("attack"):
		sprite.play("attack")
		anim_timer = 0.0


func _move_anim() -> void:
	if anim_timer < 0.28:
		return
	if sprite.sprite_frames.has_animation("move") and absf(velocity.x) > 5:
		sprite.play("move")
	elif sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
	anim_timer = 0.0


func _on_contact(body: Node) -> void:
	if dead or not body.is_in_group("player"):
		return
	if body.has_method("hurt"):
		body.hurt(damage, global_position)


func hit(amount: int, kind: String = "melee", from: Vector2 = Vector2.ZERO) -> void:
	if dead or hit_cd > 0:
		return
	hit_cd = 0.12
	hp -= amount
	hurt_flash = 0.12
	bar.visible = true
	bar.set_ratio(float(hp) / float(max_hp))
	Audio.sfx("hit", randf_range(0.95, 1.1), 0.65)
	if from != Vector2.ZERO:
		var away := (global_position - from).normalized()
		velocity += away * 55.0
		if not is_flyer:
			velocity.y = minf(velocity.y, -60.0)
	if hp <= 0:
		_die(kind)


func _die(kind: String) -> void:
	dead = true
	Game.register_kill(kind)
	contact.monitoring = false
	set_collision_layer_value(3, false)
	Game.add_coins(1 + (1 if max_hp >= 5 else 0))
	Audio.sfx("enemy_die", randf_range(0.9, 1.15), 0.8)
	_spawn_death()
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.28)
	tw.tween_property(sprite, "scale", Vector2(1.3, 0.7), 0.28)
	tw.tween_property(bar, "modulate:a", 0.0, 0.15)
	await tw.finished
	queue_free()


func _spawn_death() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_spark.png")
	p.amount = 12
	p.lifetime = 0.4
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 25.0
	p.initial_velocity_max = 70.0
	p.gravity = Vector2(0, 160)
	p.global_position = global_position + Vector2(0, -12)
	p.z_index = 7
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.7).timeout.connect(p.queue_free)
