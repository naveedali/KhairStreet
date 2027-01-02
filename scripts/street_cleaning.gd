extends Control
## The community job: tap every piece of litter to put it in the bin.

const LITTER_SIZE := Vector2(96, 96)
const FLIGHT := 0.35

var _job := Game.read_data("street_cleaning")
var _in_bin := 0


func _ready() -> void:
	for piece: Dictionary in _job.litter:
		%Litter.add_child(_litter(piece))
	%Litter.resized.connect(_spread)
	%Leave.pressed.connect(Game.go_to.bind("world"))
	%Collect.pressed.connect(Game.go_to.bind("world"))
	%Pay.text = "+%d" % _job.pay
	%Bonus.text = "+%d" % _job.bonus
	%Hero.can_walk = false
	%Hero.hide()
	_spread()
	_count()


func pick_up(piece: BaseButton) -> void:
	if piece.disabled:
		return
	piece.disabled = true
	_in_bin += 1
	_count()
	var mouth: Vector2 = %Bin.global_position + Vector2(%Bin.size.x / 2.0, 20.0) - LITTER_SIZE / 2.0
	var flight := create_tween().set_parallel()
	flight.tween_property(piece, "global_position:x", mouth.x, FLIGHT)
	flight.tween_property(piece, "global_position:y", mouth.y, FLIGHT).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	flight.tween_property(piece, "scale", Vector2.ONE * 0.4, FLIGHT)
	flight.chain().tween_callback(piece.hide)
	flight.chain().tween_property(%Bin, "scale", Vector2(1.08, 0.92), 0.08)
	flight.chain().tween_property(%Bin, "scale", Vector2.ONE, 0.12)
	if _in_bin == _job.litter.size():
		Game.finish_street_cleaning()  # Paid straight away, in case the game is closed here.
		%Leave.hide()
		flight.chain().tween_callback(_finish)


func _finish() -> void:
	%Result.show()
	$Party.celebrate()
	%Hero.show()
	%Hero.cheer(4)


## Spreads the litter over the road for any screen shape, clear of the bin.
func _spread() -> void:
	var road := Rect2(24.0, size.y * 0.4, size.x - 260.0, size.y * 0.6 - 110.0)
	for i in %Litter.get_child_count():
		var piece: BaseButton = %Litter.get_child(i)
		if not piece.disabled:
			piece.position = road.position + road.size * Vector2(_job.litter[i].x, _job.litter[i].y)


func _litter(data: Dictionary) -> TextureButton:
	var piece := TextureButton.new()
	piece.texture_normal = load("res://assets/art/jobs/%s.svg" % data.art)
	piece.ignore_texture_size = true
	piece.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	piece.size = LITTER_SIZE
	piece.pivot_offset = LITTER_SIZE / 2.0
	piece.rotation_degrees = data.turn
	piece.pressed.connect(pick_up.bind(piece))
	return piece


func _count() -> void:
	%Count.text = "%d/%d" % [_in_bin, _job.litter.size()]
