class_name Spot
extends Node2D
## Someone or something on the street. Shows a "before" and an "after" picture.

const BASELINE := 432.0

var id := ""
var stand_off := 114.0

var _before: Sprite2D
var _after: Sprite2D


func setup(data: Dictionary) -> void:
	id = data.id
	name = id.to_pascal_case()
	stand_off = data.get("stand_off", stand_off)
	position = Vector2(data.x, BASELINE)
	_before = _picture("a")
	_after = _picture("b")
	show_helped(false)


func show_helped(helped: bool) -> void:
	if _before:
		_before.visible = not helped
	if _after:
		_after.visible = helped


func _picture(state: String) -> Sprite2D:
	var path := "people/%s_%s" % [id, state]
	if not ResourceLoader.exists("res://assets/art/%s.svg" % path):
		return null  # The red door has nothing beside it until a gift is left.
	var sprite := Game.art(path)
	sprite.offset.y = -sprite.texture.get_height() / 2.0
	add_child(sprite)
	return sprite
