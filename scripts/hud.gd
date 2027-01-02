extends CanvasLayer
## Buttons and messages on top of the street.

signal walk_held(direction: float)
signal home_pressed
signal hint_pressed
signal evening_pressed
signal look_pressed
signal clean_pressed

@onready var _note: Control = %Note
@onready var _note_label: Label = %NoteLabel
@onready var _look: Button = %Look


func _ready() -> void:
	%Left.button_down.connect(walk_held.emit.bind(-1.0))
	%Left.button_up.connect(walk_held.emit.bind(0.0))
	%Right.button_down.connect(walk_held.emit.bind(1.0))
	%Right.button_up.connect(walk_held.emit.bind(0.0))
	%Home.pressed.connect(home_pressed.emit)
	%Hint.pressed.connect(hint_pressed.emit)
	%Evening.pressed.connect(evening_pressed.emit)
	%Clean.pressed.connect(clean_pressed.emit)
	_look.pressed.connect(look_pressed.emit)


func show_note(text: String) -> void:
	_note_label.text = text
	_note.show()


func hide_note() -> void:
	_note.hide()


func show_progress(stage: int, place: Place) -> void:
	%Progress.text = tr("STAGE_PROGRESS").format({"n": stage, "place": place.title(), "done": place.done(), "all": place.stops.size()})


func offer_evening(offered: bool) -> void:
	%Evening.visible = offered


func offer_cleaning(offered: bool) -> void:
	%Clean.visible = offered


## Shows a button inviting the child to look closer. An empty text hides it.
func offer_look(invitation: String) -> void:
	_look.visible = invitation != ""
	if _look.text != invitation and invitation != "":
		_look.text = invitation
		_look.reset_size()


## Puts that button just above a point on screen.
func place_look(point: Vector2) -> void:
	var view := get_viewport().get_visible_rect().size
	_look.position = Vector2(clampf(point.x - _look.size.x / 2.0, 8.0, view.x - _look.size.x - 8.0), maxf(point.y - _look.size.y, 76.0))
