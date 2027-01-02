class_name Plot
extends Stop
## A piece of ground with spots for the child to fill, such as the garden or the play area.

const SPOT_GAP := 112.0
const BARE := Color("#b98f5c")
const RING := Color(1, 1, 1, 0.9)
const CHOSEN_RING := Color("#f5821f")
const ART_FLOOR := 12.0  ## Pieces stand this far above the baseline.

## Which spot is being filled, or -1 when nobody is building.
var chosen := -1:
	set(value):
		chosen = value
		queue_redraw()

## Whether it was complete when last drawn.
var is_open := false

var _bed: Color
var _pieces: Array[Sprite2D] = []


func setup(data: Dictionary) -> void:
	id = data.id
	name = id.to_pascal_case()
	stand_off = 0.0
	invitation = "BUILD_" + id.to_upper()
	position = Vector2(data.x, BASELINE)
	_bed = Color(data.bed)
	for i in Game.building.spots:
		var sprite := Sprite2D.new()
		sprite.scale = Game.ART_SCALE
		sprite.position.x = spot_x(i)
		add_child(sprite)
		_pieces.append(sprite)
	refresh()


func refresh(grown := -1) -> void:
	var built := Game.pieces_in(id)
	for i in _pieces.size():
		_pieces[i].visible = built[i] != ""
		if built[i] == "":
			continue
		_pieces[i].texture = load("res://assets/art/build/%s.svg" % built[i])
		_pieces[i].offset.y = -_pieces[i].texture.get_height() / 2.0
		_pieces[i].position.y = -ART_FLOOR + 4.0
		if i == grown:
			_pieces[i].scale = Vector2.ZERO
			create_tween().tween_property(_pieces[i], "scale", Game.ART_SCALE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	is_open = is_done()
	queue_redraw()


func is_done() -> bool:
	return Game.is_built(id)


func reach() -> float:
	return 230.0


func holds(point: Vector2) -> bool:
	return spot_at(point) >= 0


func spot_x(i: int) -> float:
	return (i - (_spots() - 1) / 2.0) * SPOT_GAP


## The spot under a point in the world, or -1.
func spot_at(point: Vector2) -> int:
	for i in _spots():
		var x := global_position.x + spot_x(i)
		if Rect2(x - SPOT_GAP / 2.0, BASELINE - 118.0, SPOT_GAP, 118.0).has_point(point):
			return i
	return -1


func _spots() -> int:
	return int(Game.building.spots)


func _draw() -> void:
	var half := _spots() * SPOT_GAP / 2.0
	var ground := StyleBoxFlat.new()
	ground.bg_color = _bed if is_done() else BARE
	ground.set_corner_radius_all(14)
	draw_style_box(ground, Rect2(-half - 8.0, -68.0, half * 2.0 + 16.0, 60.0))
	var built := Game.pieces_in(id)
	for i in _spots():
		if built[i] == "" or i == chosen:
			_draw_ring(Vector2(spot_x(i), -ART_FLOOR - 6.0), CHOSEN_RING if i == chosen else RING)


## A dashed oval lying on the ground.
func _draw_ring(centre: Vector2, colour: Color) -> void:
	const DASHES := 14
	for dash in DASHES:
		var points := PackedVector2Array()
		for step in 5:
			var angle := TAU * (dash + step / 4.0 * 0.6) / DASHES
			points.append(centre + Vector2(cos(angle) * 44.0, sin(angle) * 9.0))
		draw_polyline(points, colour, 4.0, true)
