extends Node2D
## The road that runs through every place without a break.

const ROAD := Color("#bf966f")
const LINE := Color("#d8b792")

var width := 2560.0:
	set(value):
		width = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 438, width, 102), ROAD)
	for x in range(40, int(width), 210):
		draw_line(Vector2(x, 512), Vector2(x + 90, 512), LINE, 7.0, true)
		draw_circle(Vector2(x, 512), 3.5, LINE, true, -1.0, true)
		draw_circle(Vector2(x + 90, 512), 3.5, LINE, true, -1.0, true)
