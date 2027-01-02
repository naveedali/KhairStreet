extends CanvasLayer
## One helping moment: see what is wrong, choose a help, and learn from it.
## A wrong choice costs nothing and gives a clue.

signal closed
## The child is short of coins and wants to go and earn some.
signal earn_pressed

var _spot: Spot


func _ready() -> void:
	hide()
	%Close.pressed.connect(close)
	%KeepGoing.pressed.connect(close)
	%Earn.pressed.connect(earn_pressed.emit)


func open(spot: Spot) -> void:
	_spot = spot
	%Name.text = _key("NAME")
	%Message.text = _key("SEE")
	%Earn.hide()
	for old in %Choices.get_children():
		%Choices.remove_child(old)
		old.queue_free()
	for help in spot.choices:
		%Choices.add_child(_choice_button(help))
	%Choices.show()
	%Close.show()
	%Learned.hide()
	show()


func close() -> void:
	hide()
	closed.emit()


func height() -> float:
	return %Panel.size.y


func choose(help: String) -> void:
	%Earn.hide()
	if help != _spot.answer:
		%Message.text = _key("NOT_" + help.to_upper())
	elif not Game.give(_spot.id, help):
		%Message.text = tr("NOT_ENOUGH_COINS").format({"cost": Game.cost_of(help), "have": Game.coins})
		%Earn.show()
	else:
		%Message.text = _key("OK")
		%Learn.text = _key("LEARN")
		%Source.text = _key("SOURCE")
		%Choices.hide()
		%Close.hide()
		%Learned.show()


func _choice_button(help: String) -> Button:
	var cost := Game.cost_of(help)
	var price := tr("COST_COINS").format({"n": cost}) if cost else tr("COST_FREE")
	var button := Button.new()
	button.name = help.to_pascal_case()
	button.theme_type_variation = "ChoiceButton"
	button.text = "%s\n%s" % [tr("HELP_" + help.to_upper()), price]
	button.icon = load("res://assets/art/ui/icon_%s.svg" % help)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.expand_icon = true
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 142)
	button.pressed.connect(choose.bind(help))
	return button


func _key(part: String) -> String:
	return "NEED_%s_%s" % [_spot.id.to_upper(), part]
