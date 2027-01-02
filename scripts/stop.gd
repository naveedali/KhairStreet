class_name Stop
extends Node2D
## Anything on the way that the hero can walk up to: someone to help, or something to build.

const BASELINE := 432.0

var id := ""
## How far from it the hero stands.
var stand_off := 114.0
## How far its picture reaches below the baseline, for things that cross the road.
var drop := 0.0
## Text for the button that appears when the hero is near.
var invitation := "WHATS_WRONG"


func is_done() -> bool:
	return false


## How tall it is, for placing things above it.
func height() -> float:
	return 110.0


## How close the hero must be to notice it.
func reach() -> float:
	return 150.0


func holds(point: Vector2) -> bool:
	var tall := maxf(height(), 110.0)
	return Rect2(global_position.x - 62.0, BASELINE - tall, 124.0, tall).has_point(point)
