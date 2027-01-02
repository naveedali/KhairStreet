extends Node2D
## Lays the open stages side by side as one long walk, moves the hero and camera,
## and opens helping and building moments. A gate closes the way to the next stage.

const FLOOR := 540.0
const HERO_Y := 522.0
const CAT_Y := 512.0
const START_X := 150.0
const CLOSE_UP := 1.5
const CHEER_TIME := 1.5  ## Jumping and confetti before the stage card appears.
const GATE_ROOM := 170.0  ## How far from the end a closed gate stops the hero.

var places: Array[Place] = []
## Every stop in every place, by id.
var stops: Dictionary[String, Stop] = {}
var width := 0.0
var nearby: Stop
var cat := CatFriend.new()

var _building: Plot
## A place finished during a close-up, to celebrate once the hero is back on the road.
var _just_finished: Place
var _tell_about_litter := false
var _camera_tween: Tween

@onready var hero: Hero = $Hero
@onready var camera: Camera2D = $Camera
@onready var hud: CanvasLayer = $Hud
@onready var help_panel: CanvasLayer = $HelpPanel
@onready var build_panel: CanvasLayer = $BuildPanel
@onready var party: CanvasLayer = $Party
@onready var stage_card: CanvasLayer = $StageCard


func _ready() -> void:
	_open_stages()
	hero.min_x = 50.0
	hero.position = Vector2(_remembered_x(), HERO_Y)
	hero.moved.connect(_on_hero_moved)
	hud.walk_held.connect(hero.hold)
	hud.home_pressed.connect(Game.go_to.bind("title"))
	hud.hint_pressed.connect(func() -> void: hud.show_note(_hint()))
	hud.evening_pressed.connect(Game.go_to.bind("evening"))
	hud.clean_pressed.connect(Game.go_to.bind("street_cleaning"))
	hud.look_pressed.connect(func() -> void: visit(nearby))
	help_panel.closed.connect(_leave_close_up)
	build_panel.closed.connect(_leave_close_up)
	Game.helped.connect(_on_helped)
	Game.built.connect(_on_built)
	Game.litter_returned.connect(_on_litter_returned)
	help_panel.earn_pressed.connect(Game.go_to.bind("street_cleaning"))
	build_panel.earn_pressed.connect(Game.go_to.bind("street_cleaning"))
	stage_card.next_pressed.connect(_go_to_next_stage)
	stage_card.stay_pressed.connect(_stay)
	get_viewport().size_changed.connect(_aim_camera)
	cat.leader = hero
	cat.position = Vector2(hero.position.x - CatFriend.GAP, CAT_Y)
	cat.hide()
	$Places.add_sibling(cat)
	if Game.has_helped("cat"):
		_let_cat_follow()
	_aim_camera()
	hud.show_note(_greeting())
	_notice()
	if Game.hero_x < 0.0:
		_announce_stage(places[0])


## Builds any stage that is open but not there yet, and moves the gate to the new end.
func _open_stages() -> void:
	for id: String in Game.open_places().slice(places.size()):
		var place := Place.new()
		place.position.x = width
		$Places.add_child(place)
		place.setup(id)
		places.append(place)
		stops.merge(place.stops)
		width += place.width
	$Road.width = width
	$Gate.visible = is_gated()
	$Gate.position.x = width - 85.0
	$Gate/Name.text = tr("STAGE_NUMBER").format({"n": places.size() + 1})
	hero.max_x = width - (GATE_ROOM if is_gated() else 60.0)


## Whether there is a stage that is still closed.
func is_gated() -> bool:
	return places.size() < Game.stages.size()


func _announce_stage(place: Place) -> void:
	party.announce(tr("STAGE_START").format({"n": places.find(place) + 1, "place": place.title()}))


## Walks up to someone or something, then opens its moment.
func visit(stop: Stop) -> void:
	if stop == null:
		return
	hud.hide_note()
	var x := stop.global_position.x
	var side := 1.0 if hero.position.x > x else -1.0
	hero.walk_to(x + side * stop.stand_off, func() -> void:
		hero.face(-side)
		if stop is Plot:
			_start_building(stop)
		elif stop.is_done():
			hud.show_note("NEED_%s_OK" % stop.id.to_upper())
		else:
			_start_helping(stop))


func _start_helping(spot: Spot) -> void:
	help_panel.open(spot)
	_enter_close_up(spot, help_panel)


func _start_building(plot: Plot) -> void:
	_building = plot
	hero.hide()
	cat.hide()
	build_panel.open(plot)
	_enter_close_up(plot, build_panel)


## Moves in so that `stop` stands just above the panel.
func _enter_close_up(stop: Stop, panel: CanvasLayer) -> void:
	hero.can_walk = false
	hud.hide()
	await get_tree().process_frame  # Lets the panel settle on its height.
	if not panel.visible:
		return
	var half := get_viewport_rect().size / CLOSE_UP / 2.0
	var x := clampf(stop.global_position.x, half.x, width - half.x)
	var lowest := minf(Stop.BASELINE + stop.drop + 14.0, FLOOR)  # Never shows what is under the road.
	var y: float = lowest + panel.height() / CLOSE_UP - half.y
	_move_camera(Vector2(x, y), CLOSE_UP)


func _leave_close_up() -> void:
	if _building:
		_building.chosen = -1
		_building = null
	hud.show()
	hero.show()
	hero.can_walk = true
	if Game.has_helped("cat"):
		_let_cat_follow()
	_move_camera(_walking_view(), 1.0)
	if _just_finished:
		_finish_stage(_just_finished)
		_just_finished = null
	elif _all_done():
		hud.show_note("NOTE_ALL_HELPED")
	elif _tell_about_litter:
		hud.show_note("NOTE_EARN_AGAIN")
	_tell_about_litter = false
	_notice()


func _on_helped(id: String) -> void:
	for place in places:
		if place.stops.has(id):
			place.refresh(true)
			place.light(id)
			_remember_if_finished(place)
	var spot: Spot = stops[id]
	spot.bounce()
	Confetti.burst(self, spot.global_position - Vector2(0.0, spot.height() * 0.6))
	hero.cheer()
	if cat.visible:
		cat.cheer()


func _on_built(plot_id: String, spot: int) -> void:
	var plot: Plot = stops[plot_id]
	var was_open := plot.is_open
	plot.refresh(spot)
	for place in places:
		if place.stops.has(plot_id):
			place.refresh(true)
			if plot.is_done() and not was_open:
				_remember_if_finished(place)
	if plot.is_done() and not was_open:
		for i in int(Game.building.spots):
			Confetti.burst(self, plot.global_position + Vector2(plot.spot_x(i), -70.0))


func _on_litter_returned() -> void:
	_tell_about_litter = true
	for place in places:
		place.refresh()


func _remember_if_finished(place: Place) -> void:
	if place.is_finished():
		_just_finished = place


## The whole stage is bright: confetti and jumping first, then the card that leads to the next stage.
func _finish_stage(place: Place) -> void:
	hud.hide()
	hero.can_walk = false
	_celebrate(place)
	await get_tree().create_timer(CHEER_TIME).timeout
	stage_card.open(places.find(place) + 1, place)


func _stay() -> void:
	_open_stages()
	hud.show()
	hero.can_walk = true
	_notice()


func _go_to_next_stage(finished: Place) -> void:
	_open_stages()
	var number := places.find(finished) + 1
	if number >= places.size():
		Game.go_to("evening")
		return
	await party.cover()
	var place := places[number]
	hero.position.x = place.position.x + START_X
	hero.face(1.0)
	cat.position.x = hero.position.x - CatFriend.GAP
	_stay()
	_on_hero_moved()
	Game.save_progress()
	await party.uncover()
	_announce_stage(place)


func _celebrate(place: Place) -> void:
	party.celebrate()
	hero.cheer(4)
	if cat.visible:
		cat.cheer()
	for stop: Stop in place.stops.values():
		if stop is Spot:
			(stop as Spot).bounce()


func _let_cat_follow() -> void:
	(stops.cat as Spot).show_gone()
	if not cat.visible:
		if absf(cat.position.x - hero.position.x) > 400.0:
			cat.position.x = hero.position.x - CatFriend.GAP
		cat.show()


func _move_camera(to: Vector2, zoom: float) -> void:
	if _camera_tween:
		_camera_tween.kill()
	_camera_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_camera_tween.tween_property(camera, "position", to, 0.5)
	_camera_tween.tween_property(camera, "zoom", Vector2(zoom, zoom), 0.5)


func _all_done() -> bool:
	return stops.values().all(func(stop: Stop) -> bool: return stop.is_done())


func _greeting() -> String:
	if _all_done():
		return "NOTE_ALL_HELPED"
	return "NOTE_NEW_MORNING" if Game.is_new_morning else "NOTE_START"


func _distance(stop: Stop) -> float:
	return absf(stop.global_position.x - hero.position.x)


## The closest stop that still needs the hero, or null.
func _closest() -> Stop:
	var closest: Stop
	for stop: Stop in stops.values():
		if not stop.is_done() and (closest == null or _distance(stop) < _distance(closest)):
			closest = stop
	return closest


## Offers to look closer at whoever is within reach, and names the place on the HUD.
func _notice() -> void:
	var closest := _closest()
	nearby = closest if closest and _distance(closest) < closest.reach() else null
	hud.offer_look(nearby.invitation if nearby else "")
	var here := place_at(hero.position.x)
	hud.show_progress(places.find(here) + 1, here)
	hud.offer_evening(not Game.helped_ids.is_empty())
	hud.offer_cleaning(not Game.street_is_clean)


func _hint() -> String:
	var closest := _closest()
	if closest == null:
		return "NOTE_ALL_HELPED"
	var x := closest.global_position.x
	if _distance(closest) < closest.reach():
		return "HINT_CLOSE"
	var key := "HINT_%s%s" % ["BUILD_" if closest is Plot else "", "RIGHT" if x > hero.position.x else "LEFT"]
	return tr(key).format({"place": place_at(x).title()})


func place_at(x: float) -> Place:
	for place in places:
		if x < place.position.x + place.width:
			return place
	return places.back()


## Taps and clicks that no button used.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var at := get_global_mouse_position()
	if _building:
		build_panel.choose_spot(_building.spot_at(at))
		return
	if not hero.can_walk:
		return
	if places.any(func(place: Place) -> bool: return place.litter_at(at)):
		Game.go_to("street_cleaning")
		return
	for stop: Stop in stops.values():
		if stop.holds(at):
			visit(stop)
			return
	hud.hide_note()
	hero.walk_to(at.x)


func _on_hero_moved() -> void:
	var here := place_at(hero.position.x)
	Game.is_new_morning = false
	Game.hero_place = here.id
	Game.hero_x = hero.position.x - here.position.x
	hud.hide_note()
	_aim_camera()
	_notice()
	if is_gated() and hero.position.x >= hero.max_x - 1.0:
		var last: Place = places.back()
		var to_build := last.stops.values().any(func(stop: Stop) -> bool: return stop is Plot)
		hud.show_note(tr("GATE_CLOSED_BUILD" if to_build else "GATE_CLOSED").format({"place": last.title()}))


## Places can be added or moved between versions, so the hero's spot is remembered within a place.
func _remembered_x() -> float:
	if Game.hero_x >= 0.0:
		for place in places:
			if place.id == Game.hero_place:
				return clampf(place.position.x + Game.hero_x, hero.min_x, hero.max_x)
	return START_X


func _process(_delta: float) -> void:
	if nearby and hud.visible:
		var above := Vector2(nearby.global_position.x, Stop.BASELINE - nearby.height() - 12.0)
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
	var x := width / 2.0
	if view.x < width:
		x = clampf(hero.position.x, half, width - half)
	return Vector2(x, FLOOR - view.y / 2.0)
