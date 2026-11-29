extends Node
## Scene transitions with a soft pixel fade.

var payload: Dictionary = {}
var transitioning := false
var _layer: CanvasLayer
var _fade: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 200
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.035, 0.025, 0.05, 0.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_fade)


func goto(path: String, data: Dictionary = {}) -> void:
	if transitioning:
		return
	transitioning = true
	payload = data
	await _fade_to(1.0, 0.16)
	get_tree().paused = false
	Game.dialogue_active = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, 0.22)
	transitioning = false


func reload() -> void:
	if transitioning:
		return
	transitioning = true
	await _fade_to(1.0, 0.12)
	get_tree().paused = false
	get_tree().reload_current_scene()
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, 0.2)
	transitioning = false


func menu() -> void:
	goto("res://scenes/main/main.tscn")


func world_map() -> void:
	goto("res://scenes/ui/world_map.tscn")


func game(level_id: int) -> void:
	goto("res://scenes/world/game.tscn", {"level_id": level_id})


func _fade_to(alpha: float, duration: float) -> void:
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_fade, "color:a", alpha, duration)
	await tw.finished


func fade_in(duration: float = 0.3) -> void:
	_fade.color.a = 1.0
	await _fade_to(0.0, duration)


func fade_out(duration: float = 0.3) -> void:
	await _fade_to(1.0, duration)
