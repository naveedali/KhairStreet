extends TestCase
## The street-cleaning job and its community bonus.


func _clean_up() -> Node:
	var job := open("street_cleaning")
	for piece in job.get_node("%Litter").get_children():
		job.pick_up(piece)
	return job


func test_cleaning_pays_the_job_and_the_community_bonus() -> void:
	var job := _clean_up()
	check_equal(Game.coins, 13, "coins")
	check(Game.street_is_clean, "street should be clean")
	check(await wait_until(func() -> bool: return job.get_node("%Result").visible), "no result shown")


func test_leaving_early_pays_nothing() -> void:
	var job := open("street_cleaning")
	job.pick_up(job.get_node("%Litter").get_child(0))
	check_equal(Game.coins, 0, "coins")
	check(not Game.street_is_clean, "street marked as clean")


func test_tapping_the_same_litter_twice_counts_once() -> void:
	var job := open("street_cleaning")
	var piece: BaseButton = job.get_node("%Litter").get_child(0)
	job.pick_up(piece)
	job.pick_up(piece)
	check_equal(job.get_node("%Count").text, "1/8", "count")


func test_cleaning_pays_once_a_day() -> void:
	_clean_up()
	Game.finish_street_cleaning()
	check_equal(Game.coins, 13, "coins after a second time")
	Game.start_new_day()
	_clean_up()
	check_equal(Game.coins, 13, "coins on a new day")


func test_one_clean_up_pays_for_all_the_help_on_the_street() -> void:
	var job := Game.read_data("street_cleaning")
	var needed := 0
	for spot: Dictionary in Game.read_data("khair_street").spots:
		needed += Game.cost_of(spot.answer)
	check(int(job.pay) + int(job.bonus) >= needed, "a child could get stuck: needs %d coins" % needed)


func test_litter_and_button_go_once_the_street_is_clean() -> void:
	var before := open("street")
	check(before.get_node("Litter").visible, "litter should be on the street")
	check(before.hud.get_node("%Clean").visible, "cleaning should be offered")
	Game.finish_street_cleaning()
	var after := open("street")
	check(not after.get_node("Litter").visible, "litter is still there")
	check(not after.hud.get_node("%Clean").visible, "cleaning is still offered")


func test_litter_fits_every_screen_shape() -> void:
	var job: Control = open("street_cleaning")
	for shape: Vector2 in [Vector2(960, 540), Vector2(1200, 540), Vector2(960, 720)]:
		job.set_anchors_preset(Control.PRESET_TOP_LEFT)
		job.size = shape
		await get_tree().process_frame
		var bin: Rect2 = job.get_node("%Bin").get_rect()
		for piece: Control in job.get_node("%Litter").get_children():
			check(Rect2(Vector2.ZERO, shape).encloses(piece.get_rect().grow(-10.0)), "litter off screen at %s" % shape)
			check(not bin.intersects(Rect2(piece.position, piece.size).grow(-14.0)), "litter behind the bin at %s" % shape)
