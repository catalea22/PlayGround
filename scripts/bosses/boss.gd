extends CharacterBody2D
## Nine hand-authored bosses, including the four-phase Kuçedra.

const EnemyProjectileScene := preload("res://scenes/enemies/enemy_projectile.tscn")
const EnemyScene := preload("res://scenes/enemies/enemy.tscn")

var boss_id := "gardiani_fushave"
var meta: Dictionary = {}
var stats: Dictionary = {}
var kind := "guardian"
var sprite: AnimatedSprite2D
var contact: Area2D
var collision_shape: CollisionShape2D

var active := false
var dead := false
var hp_total := 1
var hp_max := 1
var phase_hp := 1
var phase_hp_values: Array = []
var phase_index := 0
var phase_count := 1
var speed := 38.0
var contact_damage := 1
var scale_factor := 1.5

var attack_cd := 1.2
var state := "idle"
var state_timer := 0.0
var state_dir := 1
var hurt_flash := 0.0
var hit_cd := 0.0
var anim_timer := 0.0
var minion_ids: Array = []
var arena_left := -99999.0
var arena_right := 99999.0
var intro_done := false


func _ready() -> void:
	meta = Data.bosses.get(boss_id, {})
	stats = Data.boss_stats.get(boss_id, {})
	kind = str(stats.get("kind", "guardian"))
	speed = float(stats.get("speed", 38))
	contact_damage = int(stats.get("damage", 1))
	scale_factor = float(stats.get("scale", 1.5))
	hp_max = int(stats.get("hp", 30))
	hp_total = hp_max
	phase_hp_values = stats.get("phase_hp", [hp_max])
	if phase_hp_values.is_empty():
		phase_hp_values = [hp_max]
	phase_count = phase_hp_values.size()
	phase_hp = int(phase_hp_values[0])
	z_index = 5
	_build_sprite()
	_build_contact()
	_play("idle")


func _build_sprite() -> void:
	if sprite == null:
		sprite = AnimatedSprite2D.new()
		add_child(sprite)
	var path := Data.boss_texture(boss_id, phase_index if boss_id == "kucedra" else -1)
	var frames := SpriteFramesFactory.from_boss_meta(path, meta)
	sprite.sprite_frames = frames
	var fw := int(meta.get("frame_w", 48))
	var fh := int(meta.get("frame_h", 56))
	sprite.scale = Vector2(scale_factor, scale_factor)
	sprite.position = Vector2(0, -fh * scale_factor * 0.5)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if collision_shape:
		collision_shape.queue_free()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(fw * scale_factor * 0.55, fh * scale_factor * 0.62)
	collision_shape = CollisionShape2D.new()
	collision_shape.shape = shape
	collision_shape.position = Vector2(0, -shape.size.y * 0.5)
	add_child(collision_shape)


func _build_contact() -> void:
	contact = Area2D.new()
	contact.collision_layer = 0
	contact.collision_mask = 2
	contact.monitorable = false
	contact.monitoring = false
	var shape := RectangleShape2D.new()
	var fw := int(meta.get("frame_w", 48))
	var fh := int(meta.get("frame_h", 56))
	shape.size = Vector2(fw * scale_factor * 0.6, fh * scale_factor * 0.6)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -shape.size.y * 0.5)
	contact.add_child(col)
	add_child(contact)
	contact.body_entered.connect(_on_contact)


func activate() -> void:
	if active or dead:
		return
	active = true
	contact.monitoring = true
	attack_cd = 1.2
	Game.start_boss(boss_id, hp_max)
	Audio.sfx("boss_roar", 1.0, 0.9)
	_play("rage")
	await get_tree().create_timer(0.8).timeout
	_play("idle")


func _physics_process(delta: float) -> void:
	if dead:
		return
	if not active:
		_play("idle")
		return
	if Game.dialogue_active or Game.hud_locked:
		velocity = Vector2.ZERO
		return
	hurt_flash = maxf(0.0, hurt_flash - delta)
	hit_cd = maxf(0.0, hit_cd - delta)
	anim_timer += delta
	sprite.modulate = Color(2.2, 2.2, 2.2) if hurt_flash > 0 else Color.WHITE
	velocity.y = minf(440.0, velocity.y + 760.0 * delta)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var dist := 9999.0
	if player and is_instance_valid(player):
		dist = global_position.distance_to(player.global_position)

	match state:
		"idle":
			attack_cd -= delta
			if player:
				var d := 1 if player.global_position.x > global_position.x else -1
				state_dir = d
				velocity.x = move_toward(velocity.x, d * speed * 0.55, 220.0 * delta)
			if attack_cd <= 0.0:
				_choose_attack(player, dist)
		"charge":
			state_timer -= delta
			velocity.x = state_dir * speed * 3.6
			if state_timer <= 0.0:
				state = "recover"
				state_timer = 0.5
		"slam":
			state_timer -= delta
			if is_on_floor() and velocity.y >= 0.0 and state_timer < 1.0:
				_radial(10, 95.0, _attack_color(), contact_damage)
				_shake(5.0)
				state = "recover"
				state_timer = 0.7
		"recover":
			state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if state_timer <= 0.0:
				state = "idle"
				attack_cd = _attack_delay()

	move_and_slide()
	if global_position.x < arena_left:
		global_position.x = arena_left
		velocity.x = absf(velocity.x)
	elif global_position.x > arena_right:
		global_position.x = arena_right
		velocity.x = -absf(velocity.x)
	if player:
		sprite.flip_h = player.global_position.x < global_position.x
	_animate()
	if contact:
		contact.position.x = 0


func _attack_delay() -> float:
	var base := 1.55 - 0.12 * phase_index
	return maxf(0.55, base + randf_range(-0.2, 0.2))


func _choose_attack(player: Node2D, dist: float) -> void:
	if player == null:
		return
	state_dir = 1 if player.global_position.x > global_position.x else -1
	_play("attack")
	Audio.sfx("boss_hit", randf_range(0.6, 0.8), 0.55)
	var roll := randf()
	match kind:
		"guardian":
			if roll < 0.45:
				_fan(player, 3, 34.0, 125.0, _attack_color(), contact_damage)
			elif roll < 0.75:
				_charge()
			else:
				_slam()
		"shadow":
			if roll < 0.45:
				_teleport(player)
			elif roll < 0.8:
				_radial(8, 110.0, _attack_color(), contact_damage)
			else:
				_fan(player, 5, 60.0, 115.0, _attack_color(), contact_damage)
		"swamp":
			if roll < 0.4:
				_rain(5, _attack_color())
			elif roll < 0.7:
				_fan(player, 4, 45.0, 110.0, _attack_color(), contact_damage)
			else:
				_summon(2)
		"golem":
			if roll < 0.5:
				_rain(7, _attack_color())
			elif roll < 0.8:
				_charge()
			else:
				_radial(10, 90.0, _attack_color(), contact_damage)
		"dragon":
			if roll < 0.5:
				_fan(player, 5, 50.0, 135.0, _attack_color(), contact_damage)
			elif roll < 0.8:
				_rain(6, _attack_color())
			else:
				_charge()
		"sand":
			if roll < 0.45:
				_radial(10, 95.0, _attack_color(), contact_damage)
			elif roll < 0.75:
				_charge()
			else:
				_rain(8, _attack_color())
		"storm":
			if roll < 0.4:
				_rain(8, _attack_color())
			elif roll < 0.7:
				_fan(player, 7, 70.0, 150.0, _attack_color(), contact_damage)
			else:
				_teleport(player)
		"kucedra":
			_kucedra_attack(player, roll)
		_:
			_fan(player, 3, 30.0, 120.0, _attack_color(), contact_damage)
	state = "recover" if state == "idle" else state
	state_timer = maxf(state_timer, 0.35)
	if state == "recover" and state_timer < 0.3:
		state_timer = 0.45


func _kucedra_attack(player: Node2D, roll: float) -> void:
	match phase_index:
		0:
			if roll < 0.55:
				_fan(player, 5, 55.0, 135.0, _attack_color(), contact_damage)
			else:
				_rain(6, _attack_color())
		1:
			if roll < 0.4:
				_radial(12, 120.0, _attack_color(), contact_damage)
			elif roll < 0.7:
				_summon(2)
			else:
				_fan(player, 7, 80.0, 145.0, _attack_color(), contact_damage)
		2:
			if roll < 0.35:
				_rain(10, _attack_color())
			elif roll < 0.65:
				_charge()
			else:
				_fan(player, 9, 100.0, 155.0, _attack_color(), contact_damage)
		_:
			if roll < 0.3:
				_radial(16, 140.0, _attack_color(), contact_damage)
			elif roll < 0.6:
				_rain(12, _attack_color())
			elif roll < 0.8:
				_summon(3)
			else:
				_fan(player, 11, 120.0, 165.0, _attack_color(), contact_damage)


func _attack_color() -> Color:
	match kind:
		"guardian": return Color("#c9d86a")
		"shadow": return Color("#bfa8ff")
		"swamp": return Color("#9fd86a")
		"golem": return Color("#7ff0ff")
		"dragon": return Color("#bfefff")
		"sand": return Color("#e0b878")
		"storm": return Color("#9fd8ff")
		"kucedra": return [Color("#ff8a4a"), Color("#ff6a8a"), Color("#bf6aff"), Color("#ffd76a")][phase_index]
	return Color("#ff8a6a")


func _fan(player: Node2D, count: int, spread: float, proj_speed: float, color: Color, dmg: int) -> void:
	var muzzle := global_position + Vector2(0, -int(meta.get("frame_h", 56)) * scale_factor * 0.55)
	var base := (player.global_position + Vector2(0, -12) - muzzle).angle()
	for i in range(count):
		var t := 0.5 if count == 1 else float(i) / float(count - 1)
		var ang := base + deg_to_rad(lerp(-spread * 0.5, spread * 0.5, t))
		_spawn_projectile(muzzle, Vector2.from_angle(ang), proj_speed, color, dmg)
	Audio.sfx("magic_bolt", 0.55, 0.5)


func _radial(count: int, proj_speed: float, color: Color, dmg: int) -> void:
	var muzzle := global_position + Vector2(0, -int(meta.get("frame_h", 56)) * scale_factor * 0.5)
	for i in range(count):
		var ang := TAU * float(i) / float(count)
		_spawn_projectile(muzzle, Vector2.from_angle(ang), proj_speed, color, dmg)
	Audio.sfx("boss_roar", 1.2, 0.45)


func _rain(count: int, color: Color) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var base_x := player.global_position.x if player else global_position.x
	for i in range(count):
		var x := base_x + randf_range(-100.0, 100.0)
		var p := EnemyProjectileScene.instantiate()
		p.direction = Vector2.DOWN
		p.speed = 0.0
		p.velocity = Vector2(randf_range(-12.0, 12.0), 70.0)
		p.gravity_force = 160.0
		p.damage = contact_damage
		p.color = color
		p.life = 4.0
		get_parent().add_child(p)
		p.global_position = Vector2(x, global_position.y - 180.0)
	Audio.sfx("magic_star", 0.7, 0.45)


func _spawn_projectile(pos: Vector2, dir: Vector2, proj_speed: float, color: Color, dmg: int) -> void:
	var p := EnemyProjectileScene.instantiate()
	p.direction = dir.normalized()
	p.speed = proj_speed
	p.damage = dmg
	p.color = color
	p.life = 3.0
	get_parent().add_child(p)
	p.global_position = pos


func _charge() -> void:
	state = "charge"
	state_timer = 0.55
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		state_dir = 1 if player.global_position.x > global_position.x else -1
	_play("attack")
	Audio.sfx("boss_roar", 0.9, 0.7)


func _slam() -> void:
	state = "slam"
	state_timer = 1.25
	velocity.y = -280.0
	_play("attack")
	Audio.sfx("boss_roar", 1.1, 0.7)


func _teleport(player: Node2D) -> void:
	_spawn_poof(global_position + Vector2(0, -30))
	var side := -1.0 if player.global_position.x > global_position.x else 1.0
	global_position = Vector2(clampf(player.global_position.x + side * 62.0, arena_left, arena_right), global_position.y)
	_spawn_poof(global_position + Vector2(0, -30))
	Audio.sfx("portal", 0.7, 0.5)
	_radial(6, 105.0, _attack_color(), contact_damage)


func _summon(count: int) -> void:
	if minion_ids.is_empty():
		return
	for i in range(count):
		var id := str(minion_ids[randi() % minion_ids.size()])
		var e := EnemyScene.instantiate()
		e.enemy_id = id
		e.position = Vector2(clampf(global_position.x + randf_range(-90.0, 90.0), arena_left, arena_right), global_position.y)
		get_parent().add_child(e)
		_spawn_poof(e.position + Vector2(0, -14))
	Audio.sfx("boss_roar", 0.8, 0.45)


func _on_contact(body: Node) -> void:
	if not active or dead or not body.is_in_group("player"):
		return
	if body.has_method("hurt"):
		body.hurt(contact_damage, global_position)


func hit(amount: int, hit_kind: String = "melee", from: Vector2 = Vector2.ZERO) -> void:
	if not active or dead or hit_cd > 0:
		return
	hit_cd = 0.1
	hp_total = maxi(0, hp_total - amount)
	phase_hp -= amount
	hurt_flash = 0.1
	Game.update_boss(hp_total)
	Audio.sfx("boss_hit", randf_range(0.95, 1.1), 0.7)
	if from != Vector2.ZERO:
		velocity.x += signf(global_position.x - from.x) * 18.0
	if phase_hp <= 0:
		if phase_index < phase_count - 1:
			_next_phase()
		else:
			_die(hit_kind)


func _next_phase() -> void:
	phase_index += 1
	phase_hp = int(phase_hp_values[phase_index])
	_build_sprite()
	_play("rage")
	state = "recover"
	state_timer = 1.0
	_radial(14, 120.0, _attack_color(), contact_damage)
	_shake(6.0)
	Game.toast.emit("Kuçedra ndryshon formë!", Color("#ff8a6a"))
	Audio.sfx("boss_roar", 0.8, 1.0)
	hp_total = maxi(1, hp_total)
	Game.update_boss(hp_total)


func _die(_hit_kind: String) -> void:
	if dead:
		return
	dead = true
	active = false
	contact.monitoring = false
	Game.finish_boss()
	_radial(20, 140.0, Color("#ffd76a"), 0)
	_shake(9.0)
	Audio.sfx("victory", 0.9, 0.9)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.9)
	tw.tween_property(sprite, "scale", sprite.scale * 1.25, 0.9)
	await tw.finished
	queue_free()


func _play(anim: String) -> void:
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(anim):
		if sprite.animation != anim:
			sprite.play(anim)


func _animate() -> void:
	if state in ["charge", "slam"]:
		_play("attack")
	elif state == "recover":
		_play("hurt" if phase_index > 0 else "idle")
	else:
		_play("idle")


func _spawn_poof(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/effects/p_spark.png")
	p.amount = 10
	p.lifetime = 0.5
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 60.0
	p.gravity = Vector2.ZERO
	p.global_position = pos
	p.z_index = 8
	get_parent().add_child(p)
	p.emitting = true
	get_tree().create_timer(0.8).timeout.connect(p.queue_free)


func _shake(amount: float) -> void:
	var game := get_tree().get_first_node_in_group("game_controller")
	if game and game.has_method("shake"):
		game.shake(amount)
