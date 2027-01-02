extends TestCase
## Clearing all progress from the title screen.


func _play_a_little() -> void:
	Game.hero = "abdullah"
	Game.finish_street_cleaning()
	Game.give("plant", "water")
	Game.build("garden", 0, "flowers")
	Game.hero_place = "park_lane"
	Game.hero_x = 400.0
	Game.save_progress()


func test_button_shows_only_when_there_is_something_to_clear() -> void:
	check(not open("title").get_node("%StartOver").visible, "offered with nothing to clear")
	_play_a_little()
	check(open("title").get_node("%StartOver").visible, "not offered after playing")
	Game.start_over()
	Game.pieces_in("garden")  # Walking past an empty plot is not progress.
	check(not open("title").get_node("%StartOver").visible, "an empty plot counted as progress")


func test_starting_over_asks_first() -> void:
	_play_a_little()
	var title := open("title")
	title.get_node("%StartOver").pressed.emit()
	check(title.get_node("%Confirm").visible, "did not ask")
	check_equal(Game.helped_ids.size(), 1, "friends before answering")
	title.get_node("%Keep").pressed.emit()
	check(not title.get_node("%Confirm").visible, "the question stayed open")
	check_equal([Game.coins, Game.helped_ids.size()], [13, 1], "progress after keeping it")


func test_starting_over_clears_everything_but_the_hero_for_good() -> void:
	_play_a_little()
	var title := open("title")
	title.get_node("%StartOver").pressed.emit()
	title.get_node("%Yes").pressed.emit()
	Game.coins = 99
	Game.load_progress()  # What the next launch would see.
	check_equal(Game.coins, 0, "coins")
	check(Game.helped_ids.is_empty(), "friends were kept")
	check_equal(Game.pieces_in("garden"), ["", "", "", ""], "garden")
	check(not Game.street_is_clean, "the street stayed clean")
	check_equal(Game.hero, "abdullah", "hero")
	var world := open("world")
	check_equal(world.hero.position.x, world.START_X, "where the hero starts")
	check_equal(world.places[0].done(), 0, "lanterns lit")
