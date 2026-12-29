extends Node2D
## The ground of one place and its kerb, drawn as shapes so they never show seams.
## The road in front is drawn once for the whole world by road.gd.

const PAVEMENT := Color("#ecd3ac")
const PAVEMENT_EDGE := Color("#f9e8cb")
const EARTH := Color("#cdb27e")
const EARTH_EDGE := Color("#e2cd9f")
const GRASS := Color("#83bf64")
const GRASS_EDGE := Color("#a7d987")
const CRACK := Color("#d9b987")
const KERB := Color("#a87d55")

## "pavement", "earth" (bare ground to build on) or "grass".
var surface := "pavement"
var width := 2560.0:
	set(value):
		width = value
		queue_redraw()


func _draw() -> void:
	if surface != "pavement":
		draw_rect(Rect2(0, 356, width, 72), GRASS if surface == "grass" else EARTH)
		draw_rect(Rect2(0, 356, width, 7), GRASS_EDGE if surface == "grass" else EARTH_EDGE)
	else:
		draw_rect(Rect2(0, 372, width, 56), PAVEMENT)
		draw_rect(Rect2(0, 372, width, 7), PAVEMENT_EDGE)
		for x in range(90, int(width), 140):
			draw_line(Vector2(x, 380), Vector2(x - 10, 426), CRACK, 2.5, true)
	draw_rect(Rect2(0, 426, width, 12), KERB)
