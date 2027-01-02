extends Node2D
## Builds a place from its data file and lets the hero walk through it.

const PLACE := "khair_street"
const FLOOR := 540.0
const HOUSE_FLOOR := 380.0
const HERO_Y := 522.0

var place: Dictionary
var spots: Dictionary[String, Spot] = {}

@onready var hero: Hero = $Hero
@onready var camera: Camera2D = $Camera
@onready var hud: CanvasLayer = $Hud


func _ready() -> void:
	place = Game.load_place(PLACE)
	_build()
	hero.min_x = 50.0
	hero.max_x = place.width - 60.0
	hero.position = Vector2(Game.hero_x if Game.hero_x >= 0.0 else float(place.start_x), HERO_Y)
	hero.moved.connect(_on_hero_moved)
	hud.walk_held.connect(hero.hold)
	hud.home_pressed.connect(Game.go_to.bind("title"))
	get_viewport().size_changed.connect(_aim_camera)
	_aim_camera()
	hud.show_note("NOTE_START")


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


## Taps and clicks that no button used: walk there.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		hero.walk_to(get_global_mouse_position().x)
		hud.hide_note()


func _on_hero_moved() -> void:
	Game.hero_x = hero.position.x
	hud.hide_note()
	_aim_camera()


## Keeps the hero centred, the road on the bottom edge, and never looks past either end.
func _aim_camera() -> void:
	var view := get_viewport_rect().size
	var half := view.x / 2.0
	var x: float = place.width / 2.0
	if view.x < place.width:
		x = clampf(hero.position.x, half, place.width - half)
	camera.position = Vector2(x, FLOOR - view.y / 2.0)
