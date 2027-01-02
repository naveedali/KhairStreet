extends TestCase
## Cheering and confetti. Finished stages are in test_stages.gd.


func _confetti(node: Node) -> int:
	return node.find_children("*", "CPUParticles2D", true, false).size()


func test_helping_someone_makes_the_hero_cheer() -> void:
	Game.hero_x = 200.0
	var world := open("world")
	world._start_helping(world.stops.plant)
	world.help_panel.choose("food")
	check(not world.hero.is_cheering() and _confetti(world) == 0, "celebrated a wrong choice")
	world.help_panel.choose("water")
	check(world.hero.is_cheering(), "the hero did not cheer")
	check(_confetti(world) > 0, "no confetti")
	check(not world.party.get_node("%Banner").visible, "one kind act should not show the banner")
	check(await wait_until(func() -> bool: return not world.hero.is_cheering() and _confetti(world) == 0), "the celebration never ended")
	check_equal(world.hero.get_node("Figure").position.y, 0.0, "hero's height afterwards")


func test_walking_away_ends_the_cheer() -> void:
	var hero: Hero = open("world").hero
	hero.cheer()
	await get_tree().create_timer(0.1).timeout
	hero.hold(1.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(not hero.is_cheering(), "still cheering while walking")
	check("_body" in hero.get_node("Figure/Body").texture.resource_path, "arms stayed up")


func test_swapping_a_piece_does_not_celebrate_again() -> void:
	Game.coins = 8
	var world := open("world")
	for spot in 4:
		Game.build("garden", spot, "veg")
	check(_confetti(world) > 0, "no confetti for the finished garden")
	await wait_until(func() -> bool: return _confetti(world) == 0)
	Game.build("garden", 1, "bench")
	check_equal(_confetti(world), 0, "confetti after a swap")


func test_both_heroes_can_cheer() -> void:
	for hero in Game.HEROES:
		check(ResourceLoader.exists("res://assets/art/people/%s_cheer.svg" % hero), "no cheering art for " + hero)
