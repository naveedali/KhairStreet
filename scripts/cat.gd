class_name CatFriend
extends Node2D
## Once fed, the street cat follows the hero.

const GAP := 78.0
const CATCH_UP := 6.0

var leader: Hero

var _stride := 0.0
var _body := Game.art("people/cat_walk_body")
var _legs: Array[Sprite2D] = [Game.art("people/cat_walk_leg_l"), Game.art("people/cat_walk_leg_r")]


func _ready() -> void:
	for sprite: Sprite2D in _legs + [_body]:
		sprite.position.y = -33.0
		add_child(sprite)


## A little hop of joy.
func cheer() -> void:
	var hop := create_tween()
	for i in 2:
		hop.tween_property(self, "position:y", position.y - 16.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop.tween_property(self, "position:y", position.y, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _physics_process(delta: float) -> void:
	if leader == null or not visible:
		return
	var step := (leader.position.x - leader.facing * GAP - position.x) * minf(1.0, CATCH_UP * delta)
	if absf(step) < 0.05:
		step = 0.0
	position.x += step
	scale.x = signf(step) if absf(step) > 0.5 else signf(leader.position.x - position.x)
	_stride += absf(step) * 0.11
	var swing := sin(_stride) * clampf(absf(step), 0.0, 1.0) * 0.3
	_legs[0].rotation = swing
	_legs[1].rotation = -swing
