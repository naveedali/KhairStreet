extends CanvasLayer
## Confetti over the whole screen, with an optional banner. Never blocks a tap.

const BANNER_Y := 150.0
const BANNER_TIME := 2.6

var _show: Tween


func celebrate(words := "") -> void:
	var view := get_viewport().get_visible_rect().size
	Confetti.shower(self, view)
	if words != "":
		_show_banner(words, view)


func _show_banner(words: String, view: Vector2) -> void:
	if _show:
		_show.kill()
	%Words.text = words
	%Banner.show()
	%Banner.reset_size()
	%Banner.position = Vector2((view.x - %Banner.size.x) / 2.0, BANNER_Y)
	%Banner.pivot_offset = %Banner.size / 2.0
	%Banner.scale = Vector2.ZERO
	_show = create_tween()
	_show.tween_property(%Banner, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_show.tween_interval(BANNER_TIME)
	_show.tween_property(%Banner, "scale", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_show.tween_callback(%Banner.hide)
