class_name Place
extends Node2D
## One part of the world, such as Khair Street, built from its file in res://data.

const HOUSE_FLOOR := 380.0
const FAR_FLOOR := 362.0
const STRING_Y := 96.0  ## Height of the lantern string.
const SAG := 20.0
const POLE_INSET := 8.0
const LITTER_REACH := 34.0
const DULL := Color(0.80, 0.77, 0.73)  ## Tint before anyone is helped.

var id := ""
var width := 0.0
## Everything to visit here, by id.
var stops: Dictionary[String, Stop] = {}

var _lanterns: Dictionary[String, Lantern] = {}
var _litter := Node2D.new()


func setup(place_id: String) -> void:
	id = place_id
	name = id.to_pascal_case()
	var data := Game.read_data(id)
	width = data.width
	for hill: Array in data.get("hills", []):
		_raise_hill(Color(hill[0]), hill[1])
	for far: Array in data.get("backdrop", []):
		_stand(far, far[2] if far.size() > 2 else FAR_FLOOR)
	for house: Array in data.get("houses", []):
		_stand(house, HOUSE_FLOOR)
	var string := Line2D.new()
	string.width = 2.5
	string.default_color = Color("#1f4b5f")
	string.antialiased = true
	add_child(string)
	if data.get("river", false):
		_pour_river()
	var ground := preload("res://scripts/ground.gd").new()
	ground.surface = data.get("ground", "pavement")
	ground.width = width
	add_child(ground)
	for thing: Array in data.get("scenery", []):
		var sprite := Game.art(thing[0])
		sprite.position = Vector2(thing[1], float(thing[2]) - sprite.texture.get_height() / 6.0)
		add_child(sprite)
	for sign: Array in data.get("signs", []):
		_put_up_sign(sign[0], sign[1])
	for spot_data: Dictionary in data.get("spots", []):
		var spot := Spot.new()
		_add_stop(spot, spot_data)
		var lantern := Lantern.new()
		lantern.position = Vector2(spot_data.x, STRING_Y)
		add_child(lantern)
		_lanterns[spot.id] = lantern
	for plot_data: Dictionary in data.get("plots", []):
		_add_stop(Plot.new(), plot_data)
	add_child(_litter)
	for piece: Array in data.get("litter", []):
		var litter := Game.art("jobs/%s" % piece[0])
		litter.position = Vector2(piece[1], piece[2])
		litter.scale *= 0.42
		litter.rotation = piece[1]
		_litter.add_child(litter)
	if not _lanterns.is_empty():
		string.points = _string_points()
		for x: float in [-POLE_INSET, width - POLE_INSET]:  # The first stands on the previous place's last.
			_put_up_pole(x)
	refresh()


## Matches the pictures, lanterns, litter and light to what has been done so far.
func refresh(animated := false) -> void:
	for stop_id in _lanterns:
		(stops[stop_id] as Spot).show_helped(Game.has_helped(stop_id))
		_lanterns[stop_id].light(Game.has_helped(stop_id))
	_litter.visible = not Game.street_is_clean
	var tint := DULL.lerp(Color.WHITE, float(done()) / stops.size())
	if animated:
		create_tween().tween_property(self, "modulate", tint, 0.8)
	else:
		modulate = tint


func light(stop_id: String) -> void:
	if _lanterns.has(stop_id):
		_lanterns[stop_id].light(true, true)


func is_finished() -> bool:
	return done() == stops.size()


func done() -> int:
	return stops.values().filter(func(stop: Stop) -> bool: return stop.is_done()).size()


func title() -> String:
	return tr("PLACE_" + id.to_upper())


func has_litter() -> bool:
	return _litter.visible and _litter.get_child_count() > 0


func litter_at(point: Vector2) -> bool:
	return has_litter() and _litter.get_children().any(func(piece: Node2D) -> bool:
		return piece.global_position.distance_to(point) < LITTER_REACH)


func _add_stop(stop: Stop, data: Dictionary) -> void:
	add_child(stop)
	stop.call("setup", data)
	stops[stop.id] = stop


func _stand(building: Array, floor_y: float) -> void:
	var sprite := Game.art("street/%s" % building[0])
	sprite.centered = false
	# Roofs overhang each side of the wall by 6.
	sprite.position = Vector2(float(building[1]) - 6.0, floor_y - sprite.texture.get_height() / 3.0)
	add_child(sprite)


## Holds up one end of the lantern string.
func _put_up_pole(x: float) -> void:
	var pole := Line2D.new()
	pole.points = PackedVector2Array([Vector2(x, STRING_Y - 6.0), Vector2(x, 426.0)])
	pole.width = 7.0
	pole.default_color = Color("#8c5426")
	pole.begin_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(pole)


## Fills the view behind low buildings, up to the distant masjid.
func _raise_hill(colour: Color, top: float) -> void:
	var points := PackedVector2Array([Vector2(0.0, FAR_FLOOR)])
	var steps := ceili(width / 25.0)
	for step in steps + 1:
		var x := width * step / steps
		points.append(Vector2(x, top + sin(x * 0.006 + top) * 12.0))
	points.append(Vector2(width, FAR_FLOOR))
	var hill_shape := Polygon2D.new()
	hill_shape.polygon = points
	hill_shape.color = colour
	add_child(hill_shape)


## Water behind the near bank.
func _pour_river() -> void:
	var water := ColorRect.new()
	water.color = Color("#5bb4cf")
	water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	water.position = Vector2(0.0, 290.0)
	water.size = Vector2(width, 74.0)
	add_child(water)
	for i in int(width / 90.0):
		var glint := Line2D.new()
		var at := Vector2(i * 90.0 + 20.0, 303.0 + (i * 37) % 46)
		glint.points = PackedVector2Array([at, at + Vector2(30.0 + (i * 23) % 34, 0.0)])
		glint.width = 5.0
		glint.default_color = Color("#a9e0ec")
		glint.begin_cap_mode = Line2D.LINE_CAP_ROUND
		glint.end_cap_mode = Line2D.LINE_CAP_ROUND
		add_child(glint)


func _put_up_sign(text: String, x: float) -> void:
	var board := PanelContainer.new()
	board.theme_type_variation = "SignPanel"
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = text
	label.theme_type_variation = "HeadLabel"
	label.add_theme_font_size_override("font_size", 22)
	board.add_child(label)
	for side: float in [-40.0, 40.0]:
		var post := ColorRect.new()
		post.color = Color("#8c5426")
		post.mouse_filter = Control.MOUSE_FILTER_IGNORE
		post.position = Vector2(x + side - 4.0, 320.0)
		post.size = Vector2(8.0, 102.0)
		add_child(post)
	add_child(board)
	board.reset_size()
	board.position = Vector2(x - board.size.x / 2.0, 288.0)


## The string sags between lanterns.
func _string_points() -> PackedVector2Array:
	var hooks: Array[float] = [-POLE_INSET]
	for stop_id in _lanterns:
		hooks.append(_lanterns[stop_id].position.x)
	hooks.append(width)
	var points := PackedVector2Array()
	for i in hooks.size() - 1:
		for step in 16:
			var t := step / 16.0
			points.append(Vector2(lerpf(hooks[i], hooks[i + 1], t), STRING_Y + sin(t * PI) * SAG))
	points.append(Vector2(width, STRING_Y))
	return points
