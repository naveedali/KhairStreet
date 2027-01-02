extends Node
## Everything the game remembers, on screen and between visits. Autoloaded as `Game`.

signal coins_changed(coins: int)
signal helped(id: String)
## Coins ran low, so there is new litter to clear for more.
signal litter_returned
## A piece was placed or swapped on a plot.
signal built(plot: String, spot: int)

const HEROES: Array[String] = ["maryam", "abdullah"]
const ART_SCALE := Vector2.ONE / 3.0  ## SVGs are imported at 3x so they stay sharp.
const SAVE_VERSION := 3

var save_path := "user://progress.json"

var hero := "maryam"
var coins := 0:
	set(value):
		coins = maxi(value, 0)
		coins_changed.emit(coins)
## Ids of everyone and everything helped today, in order.
var helped_ids: Array[String] = []
## Pieces on each plot, by plot id. "" is an empty spot. These stay when a new day starts.
var plots: Dictionary = {}
## The furthest stage that is open, counting from 0. Each place in data/world.json is one stage.
var stage := 0
## Gifts from friends already used for building today.
var gifts_used := 0
## Whether the litter on Khair Street has been picked up today.
var street_is_clean := false
## The real-life kind act chosen in the evening.
var mission := ""
## Where the hero was last standing: a place, and how far into it. Negative means the very start.
var hero_place := "khair_street"
var hero_x := -1.0
## True until the hero first walks after an evening.
var is_new_morning := false

var helps: Dictionary = _read_json("res://data/helps.json")
var building: Dictionary = _read_json("res://data/building.json")
var stages: Array = _read_json("res://data/world.json").places


func _ready() -> void:
	load_progress()


## Phones can close the game at any moment, so save as soon as it leaves the screen.
func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST]:
		save_progress()


func has_helped(id: String) -> bool:
	return id in helped_ids


func cost_of(help: String) -> int:
	return int(helps[help].cost)


## Pays for `help` and marks `id` as helped. Returns false, changing nothing, if coins are short.
func give(id: String, help: String) -> bool:
	if has_helped(id) or coins < cost_of(help):
		return false
	coins -= cost_of(help)
	helped_ids.append(id)
	_open_finished_stages()
	_offer_work_if_needed()
	save_progress()
	helped.emit(id)
	return true


func pieces_in(plot: String) -> Array:
	if not plots.has(plot):
		var empty := []
		empty.resize(int(building.spots))
		empty.fill("")
		plots[plot] = empty
	return plots[plot]


func is_built(plot: String) -> bool:
	return not "" in pieces_in(plot)


## Free pieces waiting to be used: one from each friend helped.
func gifts() -> int:
	return maxi(0, helped_ids.size() - gifts_used)


## Puts a piece on a plot. Swapping is free, then gifts are used, then coins.
## Filling the last spot earns the community bonus. Returns false, changing nothing, if coins are short.
func build(plot: String, spot: int, piece: String) -> bool:
	var pieces := pieces_in(plot)
	if pieces[spot] == "":
		if gifts() > 0:
			gifts_used += 1
		elif coins >= int(building.cost):
			coins -= int(building.cost)
		else:
			return false
		pieces[spot] = piece
		if is_built(plot):
			coins += int(building.bonus)
		_open_finished_stages()
		_offer_work_if_needed()
	else:
		pieces[spot] = piece
	save_progress()
	built.emit(plot, spot)
	return true


## The places the child can walk in: every stage up to the furthest open one.
func open_places() -> Array:
	return stages.slice(0, stage + 1)


func is_stage_finished(number: int) -> bool:
	var place := read_data(stages[number])
	return place.get("spots", []).all(func(spot: Dictionary) -> bool: return has_helped(spot.id)) \
			and place.get("plots", []).all(func(plot: Dictionary) -> bool: return is_built(plot.id))


## Finishing the furthest stage opens the one after it.
func _open_finished_stages() -> void:
	while stage < stages.size() - 1 and is_stage_finished(stage):
		stage += 1


## For saves from before there were stages: everywhere the child has already been stays open.
func _furthest_visited() -> int:
	var furthest := maxi(0, stages.find(hero_place))
	for number in stages.size():
		var place := read_data(stages[number])
		if place.get("spots", []).any(func(spot: Dictionary) -> bool: return has_helped(spot.id)) \
				or place.get("plots", []).any(func(plot: Dictionary) -> bool: return pieces_in(plot.id).any(func(piece: String) -> bool: return piece != "")):
			furthest = maxi(furthest, number)
	return furthest


## The most expensive thing the child could still want to pay for.
func dearest_need() -> int:
	var dearest := 0
	for place: String in open_places():
		var data := read_data(place)
		for spot: Dictionary in data.get("spots", []):
			if not has_helped(spot.id):
				dearest = maxi(dearest, cost_of(spot.answer))
		for plot: Dictionary in data.get("plots", []):
			if not is_built(plot.id) and gifts() == 0:
				dearest = maxi(dearest, int(building.cost))
	return dearest


## A child must never be stuck: once the coins are gone, or too few for something that is left,
## the street needs cleaning again.
func _offer_work_if_needed() -> void:
	if street_is_clean and (coins == 0 or coins < dearest_need()):
		street_is_clean = false
		litter_returned.emit()


## Pays for cleaning the street, once each time it gets dirty. Community work earns a bonus on top.
func finish_street_cleaning() -> void:
	if street_is_clean:
		return
	var job := read_data("street_cleaning")
	street_is_clean = true
	coins += int(job.pay) + int(job.bonus)
	save_progress()


## After an evening, everyone helped stays helped, but there is new litter to clear.
## This also means a child who has spent every coin can always earn more.
func start_next_morning() -> void:
	street_is_clean = false
	mission = ""
	is_new_morning = true
	save_progress()


## Everyone needs help again. What the child has built stays, and so do the open stages.
func start_new_day() -> void:
	coins = 0
	helped_ids.clear()
	gifts_used = 0
	hero_place = "khair_street"
	hero_x = -1.0
	start_next_morning()


## Whether there is anything to lose by starting over.
func has_progress() -> bool:
	return coins > 0 or street_is_clean or not helped_ids.is_empty() \
			or plots.values().any(func(pieces: Array) -> bool: return pieces.any(func(piece: String) -> bool: return piece != ""))


## Forgets everything, as if the game had just been installed.
func start_over() -> void:
	plots.clear()
	stage = 0
	hero = HEROES[0]
	start_new_day()
	is_new_morning = false
	save_progress()


func save_progress() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save progress: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({
		"version": SAVE_VERSION,
		"hero": hero,
		"coins": coins,
		"helped": helped_ids,
		"plots": plots,
		"gifts_used": gifts_used,
		"stage": stage,
		"street_is_clean": street_is_clean,
		"mission": mission,
		"hero_place": hero_place,
		"hero_x": hero_x,
	}, "\t"))


## Missing or damaged saves simply start a new day.
func load_progress() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK or not json.data is Dictionary:
		push_warning("Progress file was unreadable. Starting a new day.")
		return
	var saved: Dictionary = json.data
	var saved_hero := str(saved.get("hero", ""))
	hero = saved_hero if saved_hero in HEROES else HEROES[0]
	coins = int(saved.get("coins", 0))
	helped_ids.assign(saved.get("helped", []))
	plots.clear()
	var saved_plots: Dictionary = saved.get("plots", {})
	for plot: String in saved_plots:
		if saved_plots[plot].size() == int(building.spots):
			plots[plot] = saved_plots[plot]
	gifts_used = int(saved.get("gifts_used", 0))
	street_is_clean = bool(saved.get("street_is_clean", false))
	mission = str(saved.get("mission", ""))
	hero_place = str(saved.get("hero_place", "khair_street"))
	hero_x = float(saved.get("hero_x", -1.0))
	stage = clampi(int(saved.get("stage", _furthest_visited())), 0, stages.size() - 1)
	_open_finished_stages()
	_offer_work_if_needed()


## Reads one of the files in res://data.
func read_data(id: String) -> Dictionary:
	return _read_json("res://data/%s.json" % id)


func go_to(scene: String) -> void:
	save_progress()
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % scene)


## A sprite of design art, drawn at the size it was designed.
static func art(path: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/art/%s.svg" % path)
	sprite.scale = ART_SCALE
	return sprite


static func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(parsed is Dictionary, "Not a JSON object: %s" % path)
	return parsed
