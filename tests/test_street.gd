extends TestCase
## Walking, the camera and the place file.


func test_place_file_matches_art() -> void:
	var place := Game.load_place("khair_street")
	check_equal(place.spots.size(), 6, "spots on Khair Street")
	for house: Array in place.houses:
		check(ResourceLoader.exists("res://assets/art/street/%s.svg" % house[0]), "missing art for %s" % house[0])
	for spot: Dictionary in place.spots:
		check(ResourceLoader.exists("res://assets/art/people/%s_b.svg" % spot.id), "missing art for %s" % spot.id)
		check(spot.x > 0 and spot.x < place.width, "%s is outside the street" % spot.id)


func test_holding_an_arrow_walks_and_releasing_stops() -> void:
	Game.hero_x = -1.0
	var street := open("street")
	var hero: Hero = street.hero
	var start := hero.position.x
	hero.hold(1.0)
	await wait_until(func() -> bool: return hero.position.x > start + 100.0)
	check(hero.position.x > start + 100.0, "hero did not walk right")
	hero.hold(0.0)
	await get_tree().physics_frame
	var resting := hero.position.x
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_equal(hero.position.x, resting, "hero after letting go")


func test_walk_to_arrives_exactly_once() -> void:
	var hero: Hero = open("street").hero
	var arrivals := []
	hero.walk_to(700.0, func() -> void: arrivals.append(hero.position.x))
	await wait_until(func() -> bool: return not arrivals.is_empty())
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_equal(arrivals, [700.0], "arrivals")


func test_changing_direction_cancels_the_errand() -> void:
	var hero: Hero = open("street").hero
	var arrivals := []
	hero.walk_to(900.0, func() -> void: arrivals.append(1))
	await get_tree().physics_frame
	hero.hold(-1.0)
	await get_tree().physics_frame
	hero.hold(0.0)
	for i in 10:
		await get_tree().physics_frame
	check(arrivals.is_empty(), "the old errand still ran")
	check(not hero.is_walking(), "hero kept walking")


func test_hero_and_camera_stay_inside_the_street() -> void:
	var street := open("street")
	var hero: Hero = street.hero
	hero.walk_to(99999.0)
	await wait_until(func() -> bool: return not hero.is_walking(), 20.0)
	check(is_equal_approx(hero.position.x, street.place.width - 60.0), "hero should stop at the end, got %s" % hero.position.x)
	var half: float = get_viewport().get_visible_rect().size.x / 2.0
	check(street.camera.position.x + half <= street.place.width + 0.01, "camera looks past the end")
