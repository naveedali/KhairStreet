extends Control
## The day ends by choosing one kind thing to do in real life.

const MISSIONS: Array[String] = ["water", "smile", "home"]
const COLOURS: Array[Color] = [Color("#d3ecf3"), Color("#ffe9b0"), Color("#fbd5dd")]


func _ready() -> void:
	for i in MISSIONS.size():
		%Missions.add_child(_card(MISSIONS[i], COLOURS[i]))
	var all_done := _everything_is_done()
	%Next.text = "NEW_DAY" if all_done else "KEEP_EXPLORING"
	%Next.pressed.connect(func() -> void:
		if all_done:
			Game.start_new_day()
		else:
			Game.start_next_morning()
		Game.go_to("world"))
	_show_choice()


func _everything_is_done() -> bool:
	for id: String in Game.read_data("world").places:
		var place := Game.read_data(id)
		if not place.get("spots", []).all(func(spot: Dictionary) -> bool: return Game.has_helped(spot.id)):
			return false
		if not place.get("plots", []).all(func(plot: Dictionary) -> bool: return Game.is_built(plot.id)):
			return false
	return true


func _choose(mission: String) -> void:
	var first_choice := Game.mission == ""
	Game.mission = mission
	Game.save_progress()
	_show_choice()
	if first_choice:
		$Party.celebrate()


func _show_choice() -> void:
	var chosen := Game.mission != ""
	%Heading.text = "EVENING_CHOSEN_TITLE" if chosen else tr("EVENING_TITLE").format({"n": Game.helped_ids.size() + Game.plots.keys().filter(Game.is_built).size()})
	%Message.text = "EVENING_CHOSEN" if chosen else "EVENING_ASK"
	for card: Button in %Missions.get_children():
		card.set_pressed_no_signal(card.name == Game.mission)


func _card(mission: String, colour: Color) -> Button:
	var card := Button.new()
	card.name = mission
	card.toggle_mode = true
	card.theme_type_variation = "HeroButton"
	card.text = "MISSION_" + mission.to_upper()
	card.add_theme_font_size_override("font_size", 22)
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.icon = load("res://assets/art/ui/icon_%s.svg" % mission)
	card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	card.expand_icon = true
	card.add_theme_constant_override("icon_max_width", 64)
	card.custom_minimum_size = Vector2(0, 200)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var box: StyleBoxFlat = card.get_theme_stylebox(state, "HeroButton").duplicate()
		box.bg_color = colour
		box.border_color = Color("#f5821f") if "pressed" in state else colour
		box.set_content_margin_all(16)
		card.add_theme_stylebox_override(state, box)
	card.pressed.connect(_choose.bind(mission))
	return card
