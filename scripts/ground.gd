extends Node2D
## Pavement, kerb and road, drawn as shapes so they never show seams at any screen width.

const PAVEMENT := Color("#ecd3ac")
const PAVEMENT_EDGE := Color("#f9e8cb")
const EARTH := Color("#cdb27e")
const EARTH_EDGE := Color("#e2cd9f")
const CRACK := Color("#d9b987")
const KERB := Color("#a87d55")
const ROAD := Color("#bf966f")
const ROAD_LINE := Color("#d8b792")

var earth := false  ## Bare ground to build on, instead of pavement.
var width := 2560.0:
	set(value):
		width = value
		queue_redraw()


func _draw() -> void:
	if earth:
		draw_rect(Rect2(0, 356, width, 72), EARTH)
		draw_rect(Rect2(0, 356, width, 7), EARTH_EDGE)
	else:
		draw_rect(Rect2(0, 372, width, 56), PAVEMENT)
		draw_rect(Rect2(0, 372, width, 7), PAVEMENT_EDGE)
		for x in range(90, int(width), 140):
			draw_line(Vector2(x, 380), Vector2(x - 10, 426), CRACK, 2.5, true)
	draw_rect(Rect2(0, 426, width, 12), KERB)
	draw_rect(Rect2(0, 438, width, 102), ROAD)
	for x in range(40, int(width), 210):
		draw_line(Vector2(x, 512), Vector2(x + 90, 512), ROAD_LINE, 7.0, true)
		draw_circle(Vector2(x, 512), 3.5, ROAD_LINE, true, -1.0, true)
		draw_circle(Vector2(x + 90, 512), 3.5, ROAD_LINE, true, -1.0, true)
