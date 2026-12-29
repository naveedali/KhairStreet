class_name Lantern
extends Node2D
## Hangs above a spot and lights up once it has been helped.

var _off := Game.art("street/lamp_off")
var _on := Game.art("street/lamp_on")
var _glow := Game.art("street/lamp_glow")


func _ready() -> void:
	_glow.modulate.a = 0.55
	for sprite: Sprite2D in [_glow, _off, _on]:
		sprite.position.y = 20.0
		add_child(sprite)


func light(lit: bool, animated := false) -> void:
	_off.visible = not lit
	_on.visible = lit
	_glow.visible = lit
	if lit and animated:
		_glow.scale = Vector2.ZERO
		create_tween().tween_property(_glow, "scale", Game.ART_SCALE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
