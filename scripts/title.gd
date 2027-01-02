extends Control
## First screen: choose who to be, then play.

@onready var _hero_buttons: Dictionary[String, Button] = {"maryam": %Maryam, "abdullah": %Abdullah}


func _ready() -> void:
	%Hero.can_walk = false
	for hero in _hero_buttons:
		_hero_buttons[hero].pressed.connect(_choose.bind(hero))
	%Play.pressed.connect(Game.go_to.bind("world"))
	%StartOver.visible = Game.has_progress()
	%StartOver.pressed.connect(_ask_to_start_over)
	%Keep.pressed.connect(_close_question)
	%Yes.pressed.connect(_start_over)
	_choose(Game.hero)
	%Play.grab_focus()
	_shape_panel()


func _choose(hero: String) -> void:
	Game.hero = hero
	for other in _hero_buttons:
		_hero_buttons[other].set_pressed_no_signal(other == hero)
	%Hero.wear(hero)


func _ask_to_start_over() -> void:
	%Confirm.show()
	%Keep.grab_focus()


func _close_question() -> void:
	%Confirm.hide()
	%Play.grab_focus()


## Clears everything except who the child chose to be.
func _start_over() -> void:
	var hero := Game.hero
	Game.start_over()
	Game.hero = hero
	Game.save_progress()
	%StartOver.hide()
	_close_question()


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
