extends CharacterBody2D
## Elara — responsive platforming, staff combat and star magic.

signal prompt_changed(text: String)
signal shook(strength: float)

const ProjectileScene := preload("res://scenes/player/projectile.tscn")

const SPEED := 98.0
const ACCEL := 920.0
const FRICTION := 1250.0
const AIR_ACCEL := 620.0
const GRAVITY := 820.0
const MAX_FALL := 460.0
const JUMP := 300.0

var body: AnimatedSprite2D
var hair_sprite: AnimatedSprite2D
var hat_sprite: AnimatedSprite2D
var staff_sprite: AnimatedSprite2D
var skirt: Polygon2D
var overlays: Array[AnimatedSprite2D] = []

var attack_area: Area2D
var attack_shape: CollisionShape2D
var feet_area: Area2D
var interact_area: Area2D

var facing := 1
var jumps_left := 2
var coyote := 0.0
var jump_buffer := 0.0
var was_on_floor := false
var land_timer := 0.0
var hurt_timer := 0.0
var attack_timer := 0.0
var attack_cd := 0.0
var cast_timer := 0.0
var magic_cd := 0.0
var invuln := 0.0
var dead := false
var spawn_point := Vector2.ZERO
var attack_hit: Dictionary = {}
var nearby: Area2D = null
var footstep := 0.0
var last_safe := Vector2.ZERO


func _ready() -> void:
	add_to_group("player")
	spawn_point = global_position
	last_safe = global_position
	_build_visuals()
	_build_areas()
	Game.player_died.connect(_on_game_died)
	Game.health_changed.connect(_on_health_changed)
	_refresh_customization()


func _build_visuals() -> void:
	var anims: Array = Data.characters.get("animations", [])
	skirt = Polygon2D.new()
	skirt.polygon = PackedVector2Array([
		Vector2(-6, -13), Vector2(6, -13), Vector2(8, -3),
		Vector2(5, -1), Vector2(0, -2), Vector2(-5, -1), Vector2(-8, -3),
	])
	skirt.color = Game.equipped_outfit_color()
	skirt.z_index = -1
	add_child(skirt)

	body = AnimatedSprite2D.new()
	body.sprite_frames = SpriteFramesFactory.from_character("res://assets/characters/elara_body.png", anims)
	body.position = Vector2(0, -16)
	body.z_index = 2
	body.material = SpriteFramesFactory.outfit_material(Game.equipped_outfit_color())
	add_child(body)
	body.play("idle")

	_build_accessories(anims)


func _build_accessories(anims: Array) -> void:
	for o in overlays:
		if is_instance_valid(o):
			o.queue_free()
	overlays.clear()
	hair_sprite = null
	staff_sprite = null
	hat_sprite = null

	hair_sprite = AnimatedSprite2D.new()
	hair_sprite.sprite_frames = SpriteFramesFactory.from_character(Game.equipped_hair_texture(), anims)
	hair_sprite.position = Vector2(0, -16)
	hair_sprite.z_index = 3
	add_child(hair_sprite)
	hair_sprite.play(body.animation if body else "idle")
	hair_sprite.material = SpriteFramesFactory.hair_material(Game.equipped_hair_color())
	overlays.append(hair_sprite)

	staff_sprite = AnimatedSprite2D.new()
	staff_sprite.sprite_frames = SpriteFramesFactory.from_character(Game.equipped_staff_texture(), anims)
	staff_sprite.position = Vector2(0, -16)
	staff_sprite.z_index = 4
	staff_sprite.material = SpriteFramesFactory.staff_material(Game.equipped_staff_color())
	add_child(staff_sprite)
	staff_sprite.play(body.animation if body else "idle")
	overlays.append(staff_sprite)

	var hat_path := Game.equipped_hat_texture()
	if hat_path != "" and ResourceLoader.exists(hat_path):
		hat_sprite = AnimatedSprite2D.new()
		hat_sprite.sprite_frames = SpriteFramesFactory.from_character(hat_path, anims)
		hat_sprite.position = Vector2(0, -16)
		hat_sprite.z_index = 5
		add_child(hat_sprite)
		hat_sprite.play(body.animation if body else "idle")
		overlays.append(hat_sprite)


func refresh_look() -> void:
	var anims: Array = Data.characters.get("animations", [])
	if body == null:
		return
	_build_accessories(anims)
	if skirt:
		skirt.color = Game.equipped_outfit_color()
	_sync_overlays()


func _refresh_customization() -> void:
	if body:
		body.material = SpriteFramesFactory.outfit_material(Game.equipped_outfit_color())
	if hair_sprite:
		hair_sprite.material = SpriteFramesFactory.hair_material(Game.equipped_hair_color())
	if staff_sprite:
		staff_sprite.material = SpriteFramesFactory.staff_material(Game.equipped_staff_color())
	if skirt:
		skirt.color = Game.equipped_outfit_color()


func _build_areas() -> void:
	attack_area = Area2D.new()
	attack_area.collision_layer = 0
	attack_area.collision_mask = 4
	attack_area.monitoring = false
	attack_area.monitorable = false
	var a_shape := RectangleShape2D.new()
	a_shape.size = Vector2(22, 18)
	attack_shape = CollisionShape2D.new()
	attack_shape.shape = a_shape
	attack_shape.position = Vector2(14, -14)
	attack_area.add_child(attack_shape)
	add_child(attack_area)

	feet_area = Area2D.new()
	feet_area.collision_layer = 0
	feet_area.collision_mask = 4
	feet_area.monitoring = true
	feet_area.monitorable = false
	var f_shape := CircleShape2D.new()
	f_shape.radius = 7
	var f_col := CollisionShape2D.new()
	f_col.shape = f_shape
	f_col.position = Vector2(0, -3)
	feet_area.add_child(f_col)
	add_child(feet_area)

	interact_area = Area2D.new()
	interact_area.collision_layer = 0
	interact_area.collision_mask = 8
	interact_area.monitoring = true
	interact_area.monitorable = false
	var i_shape := CircleShape2D.new()
	i_shape.radius = 22
	var i_col := CollisionShape2D.new()
	i_col.shape = i_shape
	i_col.position = Vector2(0, -12)
	interact_area.add_child(i_col)
	add_child(interact_area)


func _physics_process(delta: float) -> void:
	if dead:
		velocity = Vector2.ZERO
		return
	if Game.dialogue_active or Game.hud_locked:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
		velocity.y += GRAVITY * delta
		move_and_slide()
		_update_animation()
		return

	_tick_timers(delta)
	if invuln > 0:
		modulate.a = 0.45 if int(invuln * 18) % 2 == 0 else 1.0
	else:
		modulate.a = 1.0

	var dir := Input.get_axis("move_left", "move_right")
	if absf(dir) > 0.1:
		facing = 1 if dir > 0 else -1
		var accel := ACCEL if is_on_floor() else AIR_ACCEL
		velocity.x = move_toward(velocity.x, dir * SPEED, accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	velocity.y = minf(MAX_FALL, velocity.y + GRAVITY * delta)

	var on_floor := is_on_floor()
	if on_floor:
		if not was_on_floor:
			land_timer = 0.11
			_spawn_dust()
			Audio.sfx("land", 0.95, 0.5)
		jumps_left = 2
		coyote = 0.1
		last_safe = global_position
	else:
		coyote -= delta
		if was_on_floor and jumps_left > 1:
			jumps_left = 1

	if Input.is_action_just_pressed("jump"):
		jump_buffer = 0.13
	jump_buffer -= delta

	if jump_buffer > 0.0:
		if on_floor or coyote > 0.0:
			velocity.y = -JUMP
			jumps_left = 1
			jump_buffer = 0.0
			coyote = 0.0
			_spawn_dust()
			Audio.sfx("jump", 1.0, 0.7)
		elif jumps_left > 0:
			jumps_left -= 1
			velocity.y = -JUMP * 0.93
			jump_buffer = 0.0
			_spawn_ring()
			Audio.sfx("double_jump", 1.0, 0.75)

	if Input.is_action_just_released("jump") and velocity.y < -50:
		velocity.y *= 0.55

	move_and_slide()
	was_on_floor = is_on_floor()

	if global_position.y > 420:
		hazard_hit()

	_check_stomp()
	_check_interaction()
	_handle_actions(delta)
	_update_animation()
	_sync_overlays()
	_footsteps(delta)

	if Input.is_action_just_pressed("attack"):
		_attack()
	if Input.is_action_just_pressed("magic"):
		_magic()
	if Input.is_action_just_pressed("interact") and nearby:
		_interact()


func _tick_timers(delta: float) -> void:
	land_timer = maxf(0.0, land_timer - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	attack_cd = maxf(0.0, attack_cd - delta)
	magic_cd = maxf(0.0, magic_cd - delta)
	invuln = maxf(0.0, invuln - delta)
	if attack_timer > 0:
		attack_timer -= delta
		if attack_timer <= 0:
			attack_area.monitoring = false
	if cast_timer > 0:
		cast_timer -= delta


func _handle_actions(_delta: float) -> void:
	if attack_timer > 0:
		_apply_attack()


func _attack() -> void:
	if attack_cd > 0 or dead:
		return
	attack_cd = 0.32
	attack_timer = 0.15
	cast_timer = 0.18
	attack_hit.clear()
	attack_shape.position = Vector2(facing * 14, -14)
	attack_area.monitoring = true
	Audio.sfx("magic_bolt", 1.55, 0.35)
	shook.emit(0.8)


func _apply_attack() -> void:
	for b in attack_area.get_overlapping_bodies():
		if b == self or attack_hit.has(b):
			continue
		if b.has_method("hit"):
			attack_hit[b] = true
			b.hit(1, "melee", global_position)
			Audio.sfx("hit", 1.0, 0.65)
			_spawn_hit_spark(b.global_position)
			shook.emit(1.6)


func _magic() -> void:
	if magic_cd > 0 or dead:
		return
	if not Game.spend_magic(12.0):
		return
	magic_cd = Game.magic_cooldown()
	cast_timer = 0.24
	var p := ProjectileScene.instantiate()
	p.global_position = global_position + Vector2(facing * 14, -18)
	p.direction = Vector2(facing, 0)
	p.damage = Game.magic_damage()
	p.from_player = true
	get_parent().add_child(p)
	Audio.sfx("magic_star", 1.0, 0.8)
	shook.emit(1.2)
	_spawn_ring()


func _check_stomp() -> void:
	if velocity.y <= 20.0:
		return
	for b in feet_area.get_overlapping_bodies():
		if b.has_method("hit") and not b.get("dead"):
			b.hit(1, "stomp", global_position)
			velocity.y = -215.0
			Audio.sfx("double_jump", 1.2, 0.7)
			_spawn_dust()
			shook.emit(1.8)
			break


func _check_interaction() -> void:
	var best: Area2D = null
	var best_dist := 9999.0
	for a in interact_area.get_overlapping_areas():
		if a.has_method("interact") and a.get("enabled") != false:
			var d := global_position.distance_to(a.global_position)
			if d < best_dist:
				best_dist = d
				best = a
	if best != nearby:
		nearby = best
		if nearby and nearby.has_method("prompt"):
			prompt_changed.emit(str(nearby.prompt()))
		else:
			prompt_changed.emit("")


func _interact() -> void:
	if nearby and nearby.has_method("interact"):
		nearby.interact(self)


func _update_animation() -> void:
	if body == null:
		return
	var anim := "idle"
	if dead:
		anim = "death"
	elif hurt_timer > 0:
		anim = "hurt"
	elif cast_timer > 0 or attack_timer > 0:
		anim = "cast"
	elif not is_on_floor():
		anim = "jump" if velocity.y < 0 else "fall"
	elif land_timer > 0:
		anim = "land"
	elif absf(velocity.x) > 8:
		anim = "walk"
	if body.animation != anim:
		body.play(anim)
		for o in overlays:
			o.play(anim)
	body.flip_h = facing < 0


func _sync_overlays() -> void:
	for o in overlays:
		if o.animation != body.animation:
			o.play(body.animation)
		o.frame = body.frame
		o.flip_h = body.flip_h
	if hat_sprite:
		hat_sprite.flip_h = body.flip_h


func _footsteps(delta: float) -> void:
	if is_on_floor() and absf(velocity.x) > 35:
		footstep -= delta
		if footstep <= 0:
			footstep = 0.27
			Audio.sfx("land", randf_range(1.5, 1.8), 0.18)
	else:
		footstep = 0.08


func hurt(amount: int, from: Vector2 = Vector2.ZERO) -> void:
	if invuln > 0 or dead:
		return
	invuln = 1.15
	hurt_timer = 0.32
	Game.take_damage(amount, from)
	var dir := 1
	if from != Vector2.ZERO:
		dir = 1 if global_position.x >= from.x else -1
	velocity = Vector2(dir * 120, -115)
	shook.emit(3.0)
	_spawn_hit_spark(global_position + Vector2(0, -14))


func hazard_hit() -> void:
	if invuln > 0 or dead:
		return
	invuln = 1.1
	Game.take_damage(1)
	Audio.sfx("splash", 1.0, 0.6)
	if Game.health > 0:
		_respawn_at_checkpoint()
	else:
		# Game.die() has already emitted player_died.
		pass


func _respawn_at_checkpoint() -> void:
	var pos := spawn_point
	if Game.checkpoint_active:
		pos = Game.checkpoint_pos
	else:
		pos = last_safe
	global_position = pos
	velocity = Vector2.ZERO
	shook.emit(4.0)


func _on_game_died() -> void:
	if dead:
		return
	dead = true
	velocity = Vector2.ZERO
	attack_area.monitoring = false
	body.play("death")
	for o in overlays:
		o.play("death")
	await get_tree().create_timer(1.25).timeout
	if not is_inside_tree():
		return
	dead = false
	global_position = Game.checkpoint_pos if Game.checkpoint_active else spawn_point
	velocity = Vector2.ZERO
	Game.respawn()
	invuln = 1.6
	body.play("idle")
	for o in overlays:
		o.play("idle")


func _on_health_changed(_current: int, _maximum: int) -> void:
	pass


func _spawn_dust() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_dust.png")
	p.amount = 7
	p.lifetime = 0.45
	p.one_shot = true
	p.explosiveness = 0.9
	p.direction = Vector2(0, -1)
	p.spread = 65.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 30.0
	p.gravity = Vector2(0, 80)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.1
	p.global_position = global_position + Vector2(0, -3)
	p.z_index = 6
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.7).timeout.connect(p.queue_free)


func _spawn_ring() -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/fx_ring.png")
	p.amount = 6
	p.lifetime = 0.35
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 24.0
	p.initial_velocity_max = 45.0
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	p.global_position = global_position + Vector2(0, -14)
	p.z_index = 6
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.6).timeout.connect(p.queue_free)


func _spawn_hit_spark(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_spark.png")
	p.amount = 9
	p.lifetime = 0.3
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 70.0
	p.gravity = Vector2(0, 140)
	p.global_position = pos + Vector2(0, -10)
	p.z_index = 7
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.5).timeout.connect(p.queue_free)
