extends Control
## First screen: choose who to be, then play.

@onready var _hero_buttons: Dictionary[String, Button] = {"maryam": %Maryam, "abdullah": %Abdullah}


func _ready() -> void:
	%Hero.can_walk = false
	for hero in _hero_buttons:
		_hero_buttons[hero].pressed.connect(_choose.bind(hero))
	%Play.pressed.connect(Game.go_to.bind("street"))
	_choose(Game.hero)
	%Play.grab_focus()
	_shape_panel()


func _choose(hero: String) -> void:
	Game.hero = hero
	for other in _hero_buttons:
		_hero_buttons[other].set_pressed_no_signal(other == hero)
	%Hero.wear(hero)


## Shapes the wavy edge of the side panel to the height of the screen.
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_shape_panel()


func _shape_panel() -> void:
	for edge: Array in [[$Wave, 20.0], [$Side, 0.0]]:
		var points := PackedVector2Array([Vector2.ZERO])
		for i in 41:
			var t := i / 40.0
			points.append(Vector2(446.0 + 24.0 * sin(t * TAU + 2.2) + edge[1], t * size.y))
		points.append(Vector2(0.0, size.y))
		(edge[0] as Polygon2D).polygon = points
