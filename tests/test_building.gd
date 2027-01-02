extends TestCase
## Building the garden and the play area on Our Ground.


func test_every_piece_has_art_and_a_name() -> void:
	for plot: String in Game.building.pieces:
		for piece: String in Game.building.pieces[plot]:
			check(ResourceLoader.exists("res://assets/art/build/%s.svg" % piece), "no art for " + piece)
			check(tr("PIECE_" + piece.to_upper()) != "PIECE_" + piece.to_upper(), "no name for " + piece)
	for place: String in Game.read_data("world").places:
		check(tr("PLACE_" + place.to_upper()) != "PLACE_" + place.to_upper(), "no name for " + place)


func test_a_gift_is_used_before_coins() -> void:
	Game.coins = 10
	Game.helped_ids.assign(["plant"])
	Game.build("garden", 0, "flowers")
	check_equal([Game.gifts(), Game.coins], [0, 10], "gifts and coins after the first piece")
	Game.build("garden", 1, "bench")
	check_equal([Game.gifts(), Game.coins], [0, 8], "gifts and coins after the second piece")


func test_building_without_coins_or_gifts_changes_nothing() -> void:
	Game.coins = 1
	check(not Game.build("garden", 0, "flowers"), "built without paying")
	check_equal(Game.coins, 1, "coins")
	check_equal(Game.pieces_in("garden")[0], "", "spot")


func test_swapping_is_free_and_never_pays_the_bonus_again() -> void:
	Game.coins = 8
	for spot in 4:
		Game.build("garden", spot, "veg")
	check_equal(Game.coins, 5, "coins once the garden opens")
	Game.build("garden", 2, "fruit")
	check_equal(Game.coins, 5, "coins after a swap")
	check_equal(Game.pieces_in("garden"), ["veg", "veg", "fruit", "veg"], "garden")


func test_what_is_built_is_saved_and_outlives_a_new_day() -> void:
	Game.coins = 8
	for spot in 4:
		Game.build("play", spot, "slide")
	Game.start_new_day()
	Game.plots = {}
	Game.load_progress()
	check(Game.is_built("play"), "the play area was lost")
	check(not Game.is_built("garden"), "the garden built itself")


func test_old_saves_still_open() -> void:
	var file := FileAccess.open(Game.save_path, FileAccess.WRITE)
	file.store_string('{"version": 1, "hero": "abdullah", "coins": 5, "helped": ["plant"], "hero_x": 700, "street_is_clean": true, "mission": ""}')
	file.close()
	Game.load_progress()
	var world := open("world")
	check_equal(world.hero.position.x, 700.0, "hero")
	check_equal(Game.gifts(), 1, "gifts")


func test_walking_to_our_ground_and_building_the_garden() -> void:
	Game.coins = 8
	Game.hero_place = "our_ground"
	Game.hero_x = 100.0
	var world := open("world")
	check_equal(world.place_at(world.hero.position.x).id, "our_ground", "place")
	world.visit(world.stops.garden)
	check(await wait_until(func() -> bool: return world.build_panel.visible), "never reached the garden")
	for piece in ["flowers", "fruit", "bath", "bench"]:
		world.build_panel.place(piece)
	check_equal(Game.pieces_in("garden"), ["flowers", "fruit", "bath", "bench"], "garden")
	check("5" in world.build_panel.get_node("%Message").text, "the bonus was not announced")
	world.build_panel.close()
	check(world.hero.visible and world.hero.can_walk, "the hero should be walking again")


func test_a_child_who_spends_everything_on_building_can_still_help_everyone() -> void:
	Game.finish_street_cleaning()
	for plot: String in ["garden", "play"]:
		for spot in 4:
			if not Game.build(plot, spot, Game.building.pieces[plot][0]):
				Game.finish_street_cleaning()
				check(Game.build(plot, spot, Game.building.pieces[plot][0]), "stuck while building the " + plot)
	for spot in all_spots():
		if not Game.give(spot.id, spot.answer):
			Game.finish_street_cleaning()
			check(Game.give(spot.id, spot.answer), "stuck at " + spot.id)
	check_equal(Game.helped_ids.size(), all_spots().size(), "people helped")
