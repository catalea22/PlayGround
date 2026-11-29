extends AnimatableBody2D
## Smooth moving platform used in vertical and storm worlds.

var width := 48.0
var axis := Vector2.RIGHT
var distance := 40.0
var speed := 0.8
var phase := 0.0
var theme := "forest"
var origin := Vector2.ZERO
var t := 0.0


func _ready() -> void:
	origin = position
	t = phase
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 7)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, 3.5)
	add_child(col)
	var sprite := Sprite2D.new()
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/tilesets/%s.png" % theme)
	atlas.region = Rect2(6 * 16, 0, 16, 16)
	sprite.texture = atlas
	sprite.scale = Vector2(width / 16.0, 0.5)
	sprite.position = Vector2(0, 3.5)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)


func _physics_process(delta: float) -> void:
	t += delta
	position = origin + axis * sin(t * speed + phase) * distance
