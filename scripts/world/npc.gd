extends Area2D
## Quest giver, merchant, lore keeper or friendly animal.

var npc_name := "Fshatar"
var portrait_name := "villager_a"
var kind := "lore"
var lines: Array = []
var quest: Dictionary = {}
var level_id := 1
var sprite_path := "res://assets/npcs/villager_a.png"
var animal := false
var talked := false
var enabled := true
var sprite: AnimatedSprite2D
var marker: Sprite2D
var t := 0.0


func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	if animal:
		var meta: Dictionary = Data.enemies.get(sprite_path.get_file().get_basename(), {})
		sprite.sprite_frames = SpriteFramesFactory.from_enemy_meta(sprite_path, meta)
		sprite.scale = Vector2(0.75, 0.75)
	else:
		var frames := SpriteFramesFactory.from_meta(sprite_path, 32, 32, {"idle": [0, 2, 5], "move": [2, 2, 8]})
		sprite.sprite_frames = frames
	sprite.position = Vector2(0, -16)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	if sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")
	marker = Sprite2D.new()
	marker.texture = load("res://assets/ui/icon_quest.png" if kind == "quest" else ("res://assets/ui/icon_coin.png" if kind == "shop" else "res://assets/ui/icon_star.png"))
	marker.position = Vector2(0, -40)
	marker.scale = Vector2(0.75, 0.75)
	marker.modulate = Color("#ffd76a") if kind == "quest" else (Color("#c9d86a") if kind == "shop" else Color("#bfe9ff"))
	add_child(marker)


func _process(delta: float) -> void:
	t += delta
	if marker:
		marker.position.y = -40 + sin(t * 3.0) * 2.0


func prompt() -> String:
	if animal:
		return "Përkëdhel " + npc_name
	if kind == "shop":
		return "Shiko mallrat e " + npc_name
	return "Bisedo me " + npc_name


func interact(_player: Node) -> void:
	var game := get_tree().get_first_node_in_group("game_controller")
	match kind:
		"quest":
			if quest.is_empty():
				quest = Data.quest_for_level(level_id)
			var qlines: Array = Game.talk_to_quest(quest)
			if game and game.has_method("show_dialogue"):
				game.show_dialogue(qlines)
		"shop":
			if game and game.has_method("open_shop"):
				game.open_shop(level_id)
		"animal":
			if not talked:
				talked = true
				Game.add_animal()
				var l: Array = [{"speaker": npc_name, "portrait": portrait_name,
					"text": "Kafsha e vogël të shikon me sy të gjerë, pastaj fërkohet pas këmbës tënde."}]
				if game and game.has_method("show_dialogue"):
					game.show_dialogue(l)
				Game.heal(1)
				marker.visible = false
			else:
				Audio.sfx("select", 1.2, 0.4)
		_:
			if game and game.has_method("show_dialogue"):
				game.show_dialogue(lines)
