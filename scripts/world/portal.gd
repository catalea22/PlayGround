extends Area2D
## Level exit. Locked while a boss lives.

var locked := false
var sprite: Sprite2D
var glow: CPUParticles2D
var enabled := true
var t := 0.0


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/props/common/portal.png")
	sprite.position = Vector2(0, -28)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	glow = CPUParticles2D.new()
	glow.texture = load("res://assets/effects/p_star.png")
	glow.amount = 9
	glow.lifetime = 1.1
	glow.direction = Vector2(0, -1)
	glow.spread = 180.0
	glow.initial_velocity_min = 5.0
	glow.initial_velocity_max = 20.0
	glow.gravity = Vector2(0, -6)
	glow.position = Vector2(0, -28)
	glow.emitting = true
	add_child(glow)


func _process(delta: float) -> void:
	t += delta
	if sprite:
		sprite.scale = Vector2(1.0 + sin(t * 2.0) * 0.04, 1.0 + cos(t * 2.4) * 0.04)
		sprite.modulate = Color("#8a7a9a") if locked else Color.WHITE


func prompt() -> String:
	if locked:
		return "Vula e errët të ndalon"
	return "Hyr në portë"


func interact(_player: Node) -> void:
	if locked:
		Game.toast.emit("Mposht rojtarin para se të kalosh!", Color("#ff8a6a"))
		Audio.sfx("select", 0.7)
		return
	Audio.sfx("portal")
	enabled = false
	var game := get_tree().get_first_node_in_group("game_controller")
	if game and game.has_method("complete_level"):
		game.complete_level()
