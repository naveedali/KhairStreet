extends CanvasLayer
## Fills a plot piece by piece. Every friend helped brings one piece for free.

signal closed
## The child is short of coins and wants to go and earn some.
signal earn_pressed

var _plot: Plot


func _ready() -> void:
	hide()
	%Done.pressed.connect(close)
	%Earn.pressed.connect(earn_pressed.emit)


func open(plot: Plot) -> void:
	_plot = plot
	%Name.text = "BUILD_" + plot.id.to_upper()
	_plot.chosen = maxi(0, Game.pieces_in(plot.id).find(""))
	_refresh("")
	show()


func close() -> void:
	hide()
	closed.emit()


func height() -> float:
	return %Panel.size.y


func choose_spot(spot: int) -> void:
	if spot >= 0:
		_plot.chosen = spot
		_refresh("")


func place(piece: String) -> void:
	var spot := _plot.chosen
	var was_built := Game.is_built(_plot.id)
	var had_gifts := Game.gifts()
	if not Game.build(_plot.id, spot, piece):
		_refresh(tr("BUILD_NO_COINS").format({"cost": int(Game.building.cost)}))
		%Earn.show()
		return
	var next := Game.pieces_in(_plot.id).find("")
	if next >= 0:
		_plot.chosen = next
	if Game.is_built(_plot.id) and not was_built:
		_refresh("%s %s" % [tr("BUILD_%s_OPEN" % _plot.id.to_upper()), tr("BUILD_BONUS").format({"n": int(Game.building.bonus)})])
	else:
		_refresh(tr("BUILD_GIFT_USED") if Game.gifts() < had_gifts else "")


func _refresh(message: String) -> void:
	var gifts := Game.gifts()
	if message == "":
		message = tr("BUILD_GIFTS").format({"n": gifts}) if gifts else tr("BUILD_HOW")
	%Message.text = message
	%Earn.hide()
	var swapping: bool = Game.pieces_in(_plot.id)[_plot.chosen] != ""
	var price := tr("COST_COINS").format({"n": int(Game.building.cost)})
	if swapping:
		price = tr("PRICE_SWAP")
	elif gifts:
		price = tr("PRICE_GIFT")
	for old in %Pieces.get_children():
		%Pieces.remove_child(old)
		old.queue_free()
	for piece: String in Game.building.pieces[_plot.id]:
		%Pieces.add_child(_piece_button(piece, price))


func _piece_button(piece: String, price: String) -> Button:
	var button := Button.new()
	button.name = piece.to_pascal_case()
	button.theme_type_variation = "ChoiceButton"
	button.text = "%s\n%s" % [tr("PIECE_" + piece.to_upper()), price]
	button.icon = load("res://assets/art/build/%s.svg" % piece)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.expand_icon = true
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(place.bind(piece))
	return button
