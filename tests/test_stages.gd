extends TestCase
## Stages open one after another, each with a celebration.


func _finish_helping(world: Node, id: String) -> void:
	world._start_helping(world.stops[id])
	world.help_panel.choose(world.stops[id].answer)
	world.help_panel.close()


func _help_all_but(last: String, place: String) -> void:
	for spot: Dictionary in Game.read_data(place).spots:
		if spot.id != last:
			Game.helped_ids.append(spot.id)


func test_a_new_game_has_only_the_first_stage_and_a_gate() -> void:
	Game.start_over()
	var world := open("world")
	check_equal(world.places.size(), 1, "open places")
	check(world.get_node("Gate").visible, "no gate")
	check("Stage 1" in world.party.get_node("%Words").text, "stage 1 was not announced")
	world.hero.position.x = world.width - 400.0
	world.hero.walk_to(99999.0)
	await wait_until(func() -> bool: return not world.hero.is_walking())
	check(world.hero.position.x < world.get_node("Gate").position.x - 60.0, "walked through the gate")
	check("Khair Street" in world.hud.get_node("%NoteLabel").text, "the gate did not explain itself")


func test_finishing_a_stage_celebrates_and_leads_to_the_next() -> void:
	Game.start_over()
	_help_all_but("tree", "khair_street")
	Game.coins = 5
	Game.hero_x = 2000.0
	var world := open("world")
	_finish_helping(world, "tree")
	check(not world.stage_card.visible, "the card hid the first cheer")
	check(world.hero.is_cheering(), "the hero did not cheer")
	check(not world.hero.can_walk, "could wander off before the card")
	check(await wait_until(func() -> bool: return world.stage_card.visible), "no stage card")
	check_equal(world.stage_card.get_node("%Heading").text, "Stage 1 complete!", "heading")
	check_equal(world.stage_card.get_node("%Lanterns").get_child_count(), 6, "lanterns")
	check_equal(Game.stage, 1, "open stage")
	world.stage_card.get_node("%Next").pressed.emit()
	check(await wait_until(func() -> bool: return Game.hero_place == "park_lane"), "never reached Park Lane")
	check_equal(world.places.size(), 2, "open places")
	check(world.hero.can_walk and world.hud.visible, "cannot play on")
	check(await wait_until(func() -> bool: return "Stage 2" in world.party.get_node("%Words").text), "stage 2 was not announced")
	check(not world.party.get_node("%Cover").visible, "the screen stayed covered")


func test_the_gate_at_our_ground_talks_about_building() -> void:
	Game.stage = 2
	Game.hero_place = "our_ground"
	Game.hero_x = 1200.0
	var world := open("world")
	world.hero.walk_to(99999.0)
	await wait_until(func() -> bool: return not world.hero.is_walking())
	check_equal(world.hud.get_node("%NoteLabel").text, tr("GATE_CLOSED_BUILD"), "what the gate says")


func test_staying_opens_the_gate_too() -> void:
	Game.start_over()
	_help_all_but("plant", "khair_street")
	Game.hero_x = 200.0
	var world := open("world")
	_finish_helping(world, "plant")
	await wait_until(func() -> bool: return world.stage_card.visible)
	world.stage_card.get_node("%Stay").pressed.emit()
	check_equal(world.places.size(), 2, "open places")
	check_equal(world.place_at(world.hero.position.x).id, "khair_street", "where the hero is")
	check(world.hero.can_walk, "cannot walk")
	check(world.hero.max_x > world.places[0].width, "the way is still closed")


func test_building_both_plots_finishes_the_third_stage() -> void:
	Game.start_over()
	for place in ["khair_street", "park_lane"]:
		_help_all_but("", place)
	Game._open_finished_stages()
	check_equal(Game.stage, 2, "open stage before building")
	for spot in 4:
		Game.build("garden", spot, "veg")
	check_equal(Game.stage, 2, "one plot should not be enough")
	for spot in 4:
		Game.build("play", spot, "tent")
	check_equal(Game.stage, 3, "open stage after building")


func test_the_last_stage_leads_to_the_evening() -> void:
	Game.plots = {"garden": ["veg", "veg", "veg", "veg"], "play": ["tent", "tent", "tent", "tent"]}
	for place: String in Game.stages:
		if place != "our_ground":
			_help_all_but("hamza", place)
	var world := open("world")
	check(not world.get_node("Gate").visible, "a gate to nowhere")
	_finish_helping(world, "hamza")
	await wait_until(func() -> bool: return world.stage_card.visible)
	check_equal(world.stage_card.get_node("%Heading").text, tr("STAGE_LAST_COMPLETE"), "heading")
	check_equal(world.stage_card.get_node("%Message").text, tr("WORLD_FINISHED"), "message")
	check_equal(world.stage_card.get_node("%Next").text, "SEE_THE_EVENING", "button")


func test_open_stage_is_saved() -> void:
	Game.start_over()
	_help_all_but("", "khair_street")
	Game._open_finished_stages()
	Game.save_progress()
	Game.stage = 0
	Game.load_progress()
	check_equal(Game.stage, 1, "open stage")


func test_older_saves_keep_everywhere_they_have_been() -> void:
	var file := FileAccess.open(Game.save_path, FileAccess.WRITE)
	file.store_string('{"version": 2, "helped": ["plant", "nani"], "hero_place": "park_lane", "hero_x": 300}')
	file.close()
	Game.load_progress()
	check_equal(Game.stage, 3, "open stage")
	check_equal(open("world").place_at(1e9).id, "nanis_farm", "last open place")


func test_every_stage_can_be_played_in_order_from_nothing() -> void:
	Game.start_over()
	for number in Game.stages.size():
		check_equal(Game.stage, number, "open stage")
		var place := Game.read_data(Game.stages[number])
		for spot: Dictionary in place.get("spots", []):
			if not Game.give(spot.id, spot.answer):
				check(not Game.street_is_clean, "stuck at %s with no work to do" % spot.id)
				Game.finish_street_cleaning()
				check(Game.give(spot.id, spot.answer), "could not help " + spot.id)
		for plot: Dictionary in place.get("plots", []):
			for spot in 4:
				if not Game.build(plot.id, spot, Game.building.pieces[plot.id][0]):
					Game.finish_street_cleaning()
					check(Game.build(plot.id, spot, Game.building.pieces[plot.id][0]), "could not build " + plot.id)
		check(Game.is_stage_finished(number), "stage %d is not finished" % (number + 1))
