extends Node2D
## Builds a place from its data file, lets the hero walk through it, and opens helping moments.

const PLACE := "khair_street"
const FLOOR := 540.0
const HOUSE_FLOOR := 380.0
const HERO_Y := 522.0
const CAT_Y := 512.0
const STRING_Y := 96.0  ## Height of the lantern string.
const SAG := 20.0
const LITTER_REACH := 34.0
const NEAR := 150.0  ## How close the hero must be to notice someone.
const DULL := Color(0.80, 0.77, 0.73)  ## Tint of the street before anyone is helped.
const HELP_ZOOM := 1.5

var place: Dictionary
var spots: Dictionary[String, Spot] = {}
var lanterns: Dictionary[String, Lantern] = {}
var nearby: Spot
var cat := CatFriend.new()

var _camera_tween: Tween

@onready var hero: Hero = $Hero
@onready var camera: Camera2D = $Camera
@onready var hud: CanvasLayer = $Hud
@onready var help_panel: CanvasLayer = $HelpPanel
@onready var mood: CanvasModulate = $Mood


func _ready() -> void:
	place = Game.read_data(PLACE)
	_build()
	hero.min_x = 50.0
	hero.max_x = place.width - 60.0
	hero.position = Vector2(Game.hero_x if Game.hero_x >= 0.0 else float(place.start_x), HERO_Y)
	hero.moved.connect(_on_hero_moved)
	hud.walk_held.connect(hero.hold)
	hud.home_pressed.connect(Game.go_to.bind("title"))
	get_viewport().size_changed.connect(_aim_camera)
	hud.hint_pressed.connect(func() -> void: hud.show_note(_hint()))
	hud.evening_pressed.connect(Game.go_to.bind("evening"))
	hud.clean_pressed.connect(Game.go_to.bind("street_cleaning"))
	hud.look_pressed.connect(func() -> void: visit(nearby))
	help_panel.closed.connect(_leave_help)
	Game.helped.connect(_on_helped)
	cat.leader = hero
	cat.position = Vector2(hero.position.x - CatFriend.GAP, CAT_Y)
	cat.hide()
	$Spots.add_sibling(cat)
	_refresh()
	_aim_camera()
	hud.show_note("NOTE_ALL_HELPED" if _everyone_helped() else "NOTE_START")
	_notice()


func _build() -> void:
	$Ground.width = place.width
	for house: Array in place.houses:
		var sprite := Game.art("street/%s" % house[0])
		sprite.centered = false
		# Roofs overhang each side of the wall by 6.
		sprite.position = Vector2(float(house[1]) - 6.0, HOUSE_FLOOR - sprite.texture.get_height() / 3.0)
		$Houses.add_child(sprite)
	for data: Dictionary in place.spots:
		var spot := Spot.new()
		$Spots.add_child(spot)
		spot.setup(data)
		spots[spot.id] = spot
		var lantern := Lantern.new()
		lantern.position = Vector2(data.x, STRING_Y)
		$Lanterns.add_child(lantern)
		lanterns[spot.id] = lantern
	_hang_string()
	for piece: Array in place.litter:
		var litter := Game.art("jobs/%s" % piece[0])
		litter.position = Vector2(piece[1], piece[2])
		litter.scale *= 0.42
		litter.rotation = piece[1]
		$Litter.add_child(litter)


## The string sags between lanterns.
func _hang_string() -> void:
	var hooks: Array[float] = [0.0]
	for id in lanterns:
		hooks.append(lanterns[id].position.x)
	hooks.append(place.width)
	var points := PackedVector2Array()
	for i in hooks.size() - 1:
		for step in 16:
			var t := step / 16.0
			points.append(Vector2(lerpf(hooks[i], hooks[i + 1], t), STRING_Y + sin(t * PI) * SAG))
	points.append(Vector2(place.width, STRING_Y))
	$Lanterns/String.points = points


## Matches the pictures, lanterns, cat and light to what has been done so far.
func _refresh(animated := false) -> void:
	for id in spots:
		spots[id].show_helped(Game.has_helped(id))
		lanterns[id].light(Game.has_helped(id))
	if Game.has_helped("cat") and not help_panel.visible:
		_let_cat_follow()
	$Litter.visible = not Game.street_is_clean
	hud.offer_cleaning(not Game.street_is_clean)
	var tint := DULL.lerp(Color.WHITE, float(_lit()) / spots.size())
	if animated:
		create_tween().tween_property(mood, "color", tint, 0.8)
	else:
		mood.color = tint
	hud.show_progress(_lit(), spots.size())


func _lit() -> int:
	return spots.keys().filter(Game.has_helped).size()


func _everyone_helped() -> bool:
	return _lit() == spots.size()


## Walks up to someone, then opens their helping moment.
func visit(spot: Spot) -> void:
	if spot == null:
		return
	hud.hide_note()
	var side := 1.0 if hero.position.x > spot.position.x else -1.0
	hero.walk_to(spot.position.x + side * spot.stand_off, func() -> void:
		hero.face(-side)
		if Game.has_helped(spot.id):
			hud.show_note("NEED_%s_OK" % spot.id.to_upper())
		else:
			_enter_help(spot))


func _enter_help(spot: Spot) -> void:
	hero.can_walk = false
	hud.hide()
	help_panel.open(spot)
	await get_tree().process_frame  # Lets the panel settle on its height.
	if not help_panel.visible:
		return
	var half := get_viewport_rect().size / HELP_ZOOM / 2.0
	var x := clampf(spot.position.x, half.x, place.width - half.x)
	# Leaves the person standing just above the panel.
	var y: float = Spot.BASELINE + 14.0 + help_panel.height() / HELP_ZOOM - half.y
	_move_camera(Vector2(x, y), HELP_ZOOM)


func _leave_help() -> void:
	hud.show()
	hero.can_walk = true
	if Game.has_helped("cat"):
		_let_cat_follow()
	_move_camera(_walking_view(), 1.0)
	if _everyone_helped():
		hud.show_note("NOTE_ALL_HELPED")
	_notice()


func _on_helped(id: String) -> void:
	_refresh(true)
	lanterns[id].light(true, true)


func _let_cat_follow() -> void:
	spots.cat.show_gone()
	if not cat.visible:
		cat.position.x = spots.cat.position.x
		cat.show()


func _move_camera(to: Vector2, zoom: float) -> void:
	if _camera_tween:
		_camera_tween.kill()
	_camera_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_camera_tween.tween_property(camera, "position", to, 0.5)
	_camera_tween.tween_property(camera, "zoom", Vector2(zoom, zoom), 0.5)


## Finds the closest person who still needs help and offers to look closer.
func _notice() -> void:
	nearby = null
	var gap := NEAR
	for id in spots:
		var distance := absf(spots[id].position.x - hero.position.x)
		if distance < gap and not Game.has_helped(id):
			gap = distance
			nearby = spots[id]
	hud.offer_look(nearby != null)


func _hint() -> String:
	var gap := INF
	var target: Spot
	for id in spots:
		var distance := absf(spots[id].position.x - hero.position.x)
		if distance < gap and not Game.has_helped(id):
			gap = distance
			target = spots[id]
	if target == null:
		return "NOTE_ALL_HELPED"
	if gap < NEAR:
		return "HINT_CLOSE"
	return "HINT_RIGHT" if target.position.x > hero.position.x else "HINT_LEFT"


## Taps and clicks that no button used: visit whoever was tapped, or walk there.
func _unhandled_input(event: InputEvent) -> void:
	if not hero.can_walk:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var at := get_global_mouse_position()
		if $Litter.visible and $Litter.get_children().any(func(piece: Node2D) -> bool: return piece.position.distance_to(at) < LITTER_REACH):
			Game.go_to("street_cleaning")
			return
		for id in spots:
			if spots[id].holds(at):
				visit(spots[id])
				return
		hud.hide_note()
		hero.walk_to(at.x)


func _on_hero_moved() -> void:
	Game.hero_x = hero.position.x
	hud.hide_note()
	_aim_camera()
	_notice()


func _process(_delta: float) -> void:
	if nearby and hud.visible:
		var above := Vector2(nearby.position.x, Spot.BASELINE - nearby.height() - 12.0)
		hud.place_look(get_canvas_transform() * above)


func _aim_camera() -> void:
	if not hero.can_walk:
		return
	if _camera_tween:
		_camera_tween.kill()
	camera.zoom = Vector2.ONE
	camera.position = _walking_view()


## Keeps the hero centred, the road on the bottom edge, and never looks past either end.
func _walking_view() -> Vector2:
	var view := get_viewport_rect().size
	var half := view.x / 2.0
	var x: float = place.width / 2.0
	if view.x < place.width:
		x = clampf(hero.position.x, half, place.width - half)
	return Vector2(x, FLOOR - view.y / 2.0)
