class_name Spot
extends Node2D
## Someone or something on the street. Shows a "before" and an "after" picture.
## A spot that walks away afterwards also has a "gone" picture.

const BASELINE := 432.0

var id := ""
var stand_off := 114.0
var choices: Array[String] = []
var answer := ""

var _before: Sprite2D
var _after: Sprite2D
var _gone: Sprite2D


func setup(data: Dictionary) -> void:
	id = data.id
	name = id.to_pascal_case()
	stand_off = data.get("stand_off", stand_off)
	choices.assign(data.choices)
	answer = data.answer
	position = Vector2(data.x, BASELINE)
	_before = _picture("a")
	_after = _picture("b")
	_gone = _picture("c")
	show_helped(false)


func show_helped(helped: bool) -> void:
	if _before:
		_before.visible = not helped
	if _after:
		_after.visible = helped
	if _gone:
		_gone.hide()


func show_gone() -> void:
	show_helped(true)
	if _gone:
		_after.hide()
		_gone.show()


## How tall the picture is, for placing things above it.
func height() -> float:
	var picture := _after if Game.has_helped(id) or _before == null else _before
	return picture.texture.get_height() * picture.scale.y


func holds(point: Vector2) -> bool:
	return Rect2(position.x - 62.0, BASELINE - maxf(height(), 110.0), 124.0, maxf(height(), 110.0)).has_point(point)


func _picture(state: String) -> Sprite2D:
	var path := "people/%s_%s" % [id, state]
	if not ResourceLoader.exists("res://assets/art/%s.svg" % path):
		return null  # The red door has nothing beside it until a gift is left.
	var sprite := Game.art(path)
	sprite.offset.y = -sprite.texture.get_height() / 2.0
	add_child(sprite)
	return sprite
