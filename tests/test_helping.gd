extends TestCase
## Helping moments, coins and saved progress.


func test_every_spot_has_words_and_a_right_answer() -> void:
	for spot: Dictionary in Game.read_data("khair_street").spots:
		var key := "NEED_%s_" % spot.id.to_upper()
		check(spot.answer in spot.choices, "%s: the answer is not one of the choices" % spot.id)
		for part: String in ["NAME", "SEE", "OK", "LEARN", "SOURCE"]:
			check(tr(key + part) != key + part, "missing text " + key + part)
		for help: String in spot.choices:
			check(Game.helps.has(help), "no cost for " + help)
			check(tr("HELP_" + help.to_upper()) != "HELP_" + help.to_upper(), "missing text for " + help)
			check(ResourceLoader.exists("res://assets/art/ui/icon_%s.svg" % help), "missing icon for " + help)
			if help != spot.answer:
				check(tr(key + "NOT_" + help.to_upper()) != key + "NOT_" + help.to_upper(), "%s has no clue for %s" % [spot.id, help])


func test_half_the_street_can_be_helped_with_no_coins() -> void:
	var free: Array = Game.read_data("khair_street").spots.filter(func(spot: Dictionary) -> bool: return Game.cost_of(spot.answer) == 0)
	check(free.size() >= 3, "a child with no coins should still be able to give")


func test_giving_spends_coins_once() -> void:
	Game.coins = 4
	check(Game.give("cat", "food"), "could not feed the cat")
	check_equal(Game.coins, 1, "coins after feeding the cat")
	check(not Game.give("cat", "food"), "fed the same cat twice")
	check_equal(Game.coins, 1, "coins after trying twice")


func test_giving_without_enough_coins_changes_nothing() -> void:
	Game.coins = 2
	check(not Game.give("cat", "food"), "gave food without paying")
	check_equal(Game.coins, 2, "coins")
	check(not Game.has_helped("cat"), "cat marked as helped")


func test_wrong_choice_gives_a_clue_and_costs_nothing() -> void:
	Game.coins = 13
	var world := open("world")
	world.help_panel.open(world.stops.cat)
	world.help_panel.choose("toy")
	check_equal(Game.coins, 13, "coins")
	check(world.help_panel.get_node("%Choices").visible, "choices should stay open")
	check_equal(world.help_panel.get_node("%Message").text, "NEED_CAT_NOT_TOY", "clue")


func test_visiting_everyone_lights_every_lantern() -> void:
	Game.coins = 13
	var world := open("world")
	for id: String in world.places[0].stops:
		world.visit(world.stops[id])
		check(await wait_until(func() -> bool: return world.help_panel.visible), "never reached " + id)
		world.help_panel.choose(world.stops[id].answer)
		check(Game.has_helped(id), "could not help " + id)
		world.help_panel.close()
	check_equal(Game.coins, 0, "coins left")
	check(world.places[0].done() == 6, "some lanterns are dark")
	check(world.nearby == null or world.nearby is Plot, "still offering to help someone")
	check(world.cat.visible, "the cat should be following")


func test_progress_survives_a_restart() -> void:
	Game.hero = "abdullah"
	Game.coins = 9
	Game.give("plant", "water")
	Game.hero_x = 512.0
	Game.save_progress()
	Game.hero = "maryam"
	Game.coins = 0
	Game.helped_ids.clear()
	Game.hero_x = -1.0
	Game.load_progress()
	check_equal([Game.hero, Game.coins, Game.helped_ids, Game.hero_x], ["abdullah", 9, ["plant"] as Array[String], 512.0], "restored progress")
	Game.hero = "maryam"


func test_damaged_save_starts_fresh_without_crashing() -> void:
	var file := FileAccess.open(Game.save_path, FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	Game.load_progress()
	check_equal(Game.coins, 0, "coins")


func test_evening_offers_a_new_day_only_when_all_is_done() -> void:
	Game.helped_ids.assign(["plant"])
	check_equal(open("evening").get_node("%Next").text, "KEEP_EXPLORING", "button part way")
	Game.helped_ids.assign(["plant", "cat", "boy", "bags", "door", "tree"])
	check_equal(open("evening").get_node("%Next").text, "KEEP_EXPLORING", "button before building")
	Game.plots = {"garden": ["veg", "veg", "veg", "veg"], "play": ["tent", "tent", "tent", "tent"]}
	check_equal(open("evening").get_node("%Next").text, "NEW_DAY", "button at the end")
