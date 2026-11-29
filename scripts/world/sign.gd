extends Area2D
## Readable sign with a short tutorial or story note.

var text := ""
var title := "Shenjë"
var sprite: Sprite2D
var enabled := true


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/props/common/sign.png")
	sprite.position = Vector2(0, -12)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)


func prompt() -> String:
	return "Lexo shenjën"


func interact(_player: Node) -> void:
	var game := get_tree().get_first_node_in_group("game_controller")
	if game and game.has_method("show_dialogue"):
		game.show_dialogue([{"speaker": title, "portrait": "elara_neutral", "text": text}])
	Audio.sfx("page")
