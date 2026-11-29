extends Node2D
## Tiny pixel health bar used by enemies and bosses.

var ratio := 1.0
var bar_width := 20.0
var bar_height := 3.0
var fill_color := Color("#ff8a6a")
var back_color := Color("#1a1424")
var border_color := Color("#0b0810")


func setup(width: float, color: Color = Color("#ff8a6a")) -> void:
	bar_width = width
	fill_color = color
	queue_redraw()


func set_ratio(value: float) -> void:
	ratio = clampf(value, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var x := -bar_width * 0.5
	draw_rect(Rect2(x - 1, -1, bar_width + 2, bar_height + 2), border_color, true)
	draw_rect(Rect2(x, 0, bar_width, bar_height), back_color, true)
	draw_rect(Rect2(x, 0, bar_width * ratio, bar_height), fill_color, true)
	draw_rect(Rect2(x, 0, bar_width * ratio, 1), Color(1, 1, 1, 0.35), true)
