extends CanvasLayer
## Buttons and messages on top of the street.

signal walk_held(direction: float)
signal home_pressed

@onready var _note: Control = %Note
@onready var _note_label: Label = %NoteLabel


func _ready() -> void:
	%Left.button_down.connect(walk_held.emit.bind(-1.0))
	%Left.button_up.connect(walk_held.emit.bind(0.0))
	%Right.button_down.connect(walk_held.emit.bind(1.0))
	%Right.button_up.connect(walk_held.emit.bind(0.0))
	%Home.pressed.connect(home_pressed.emit)


func show_note(text: String) -> void:
	_note_label.text = text
	_note.show()


func hide_note() -> void:
	_note.hide()
