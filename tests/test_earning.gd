extends TestCase
## There is always a way to earn more coins when they run out.


func test_spending_the_last_coin_brings_the_work_back() -> void:
	Game.finish_street_cleaning()
	Game.give("cat", "food")
	Game.give("door", "gift")
	check(Game.street_is_clean, "litter came back while there were still 5 coins")
	Game.give("tree", "tree")
	check_equal(Game.coins, 0, "coins")
	check(not Game.street_is_clean, "no way to earn more")
	Game.finish_street_cleaning()
	check_equal(Game.coins, 13, "coins after cleaning again")


func test_too_few_coins_for_what_is_left_also_brings_it_back() -> void:
	Game.street_is_clean = true
	Game.coins = 6
	Game.give("swing", "rope")
	check_equal(Game.coins, 2, "coins")
	check(not Game.street_is_clean, "2 coins cannot buy the basket or the tree")


func test_free_help_does_not_bring_litter_back_early() -> void:
	Game.finish_street_cleaning()
	Game.give("plant", "water")
	check(Game.street_is_clean, "litter came back with 13 coins in hand")


func test_an_old_save_with_no_coins_is_not_stuck() -> void:
	var file := FileAccess.open(Game.save_path, FileAccess.WRITE)
	file.store_string('{"version": 2, "coins": 0, "helped": ["plant"], "street_is_clean": true}')
	file.close()
	Game.load_progress()
	check(not Game.street_is_clean, "still stuck")


func test_the_street_offers_work_as_soon_as_coins_run_out() -> void:
	Game.street_is_clean = true
	Game.coins = 3
	var world := open("world")
	check(not world.hud.get_node("%Clean").visible, "offered work on a clean street")
	world._start_helping(world.stops.cat)
	world.help_panel.choose("food")
	world.help_panel.close()
	check(world.hud.get_node("%Clean").visible, "no button to earn more")
	check(world.places[0].has_litter(), "no litter on the street")
	check_equal(world.hud.get_node("%NoteLabel").text, "NOTE_EARN_AGAIN", "message")


func test_helping_without_enough_coins_offers_the_job_right_there() -> void:
	var world := open("world")
	world._start_helping(world.stops.swing)
	var earn: Button = world.help_panel.get_node("%Earn")
	check(not earn.visible, "offered before it was needed")
	world.help_panel.choose("rope")
	check(earn.visible, "no way to earn from here")
	world.help_panel.choose("water")
	check(not earn.visible, "still offered after a different choice")


func test_building_without_enough_coins_offers_the_job_right_there() -> void:
	var world := open("world")
	world.build_panel.open(world.stops.garden)
	var earn: Button = world.build_panel.get_node("%Earn")
	check(not earn.visible, "offered before it was needed")
	world.build_panel.place("veg")
	check(earn.visible, "no way to earn from here")
