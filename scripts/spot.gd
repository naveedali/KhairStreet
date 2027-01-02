class_name Spot
extends Stop
## Someone or something on the street. Shows a "before" and an "after" picture.
## A spot that walks away afterwards also has a "gone" picture.

var choices: Array[String] = []
var answer := ""

var _before: Sprite2D
var _after: Sprite2D
var _gone: Sprite2D


func setup(data: Dictionary) -> void:
	id = data.id
	name = id.to_pascal_case()
	stand_off = data.get("stand_off", stand_off)
	drop = data.get("drop", drop)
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


## A happy bounce from whoever was just helped.
func bounce() -> void:
	if _after == null or drop > 0.0:
		return  # Bridges stay where they are.
	var tween := create_tween()
	for i in 2:
		tween.tween_property(self, "scale", Vector2(0.96, 1.07), 0.13).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "scale", Vector2(1.03, 0.96), 0.13).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)


func is_done() -> bool:
	return Game.has_helped(id)


func height() -> float:
	var picture := _after if is_done() or _before == null else _before
	return picture.texture.get_height() * picture.scale.y - drop


func _picture(state: String) -> Sprite2D:
	var path := "people/%s_%s" % [id, state]
	if not ResourceLoader.exists("res://assets/art/%s.svg" % path):
		return null  # The red door has nothing beside it until a gift is left.
	var sprite := Game.art(path)
	sprite.offset.y = drop / sprite.scale.y - sprite.texture.get_height() / 2.0
	add_child(sprite)
	return sprite
