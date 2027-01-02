extends CanvasLayer
## Shown when a stage is finished: its lanterns light up one by one, then the way leads on.

signal next_pressed(finished: Place)
signal stay_pressed

const LANTERN_GAP := 0.22

var _place: Place


func _ready() -> void:
	hide()
	%Hero.can_walk = false
	%Next.pressed.connect(func() -> void:
		hide()
		next_pressed.emit(_place))
	%Stay.pressed.connect(func() -> void:
		hide()
		stay_pressed.emit())


func open(number: int, place: Place) -> void:
	_place = place
	var is_last := number == Game.stages.size()
	%Heading.text = tr("STAGE_LAST_COMPLETE" if is_last else "STAGE_COMPLETE").format({"n": number})
	%Message.text = tr("WORLD_FINISHED" if range(Game.stages.size()).all(Game.is_stage_finished) else "PLACE_FINISHED").format({"place": place.title()})
	if is_last:
		%Next.text = "SEE_THE_EVENING"
	else:
		%Next.text = tr("NEXT_STAGE").format({"place": tr("PLACE_" + str(Game.stages[number]).to_upper())})
	show()
	%Hero.wear(Game.hero)
	%Hero.cheer(5)
	%Next.grab_focus()
	_light_lanterns(place.stops.size())


func _light_lanterns(amount: int) -> void:
	for old in %Lanterns.get_children():
		%Lanterns.remove_child(old)
		old.queue_free()
	var glow := create_tween()
	for i in amount:
		var lantern := TextureRect.new()
		lantern.texture = load("res://assets/art/street/lamp_off.svg")
		lantern.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lantern.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lantern.custom_minimum_size = Vector2(60, 72)
		lantern.pivot_offset = Vector2(30, 36)
		%Lanterns.add_child(lantern)
		glow.tween_interval(LANTERN_GAP)
		glow.tween_callback(func() -> void: lantern.texture = load("res://assets/art/street/lamp_on.svg"))
		glow.tween_property(lantern, "scale", Vector2.ONE * 1.25, 0.1)
		glow.tween_property(lantern, "scale", Vector2.ONE, 0.12)
