extends Node
## Everything the game remembers while it runs. Autoloaded as `Game`.

const HEROES: Array[String] = ["maryam", "abdullah"]
const ART_SCALE := Vector2.ONE / 3.0  ## SVGs are imported at 3x so they stay sharp.

var hero := "maryam"
## Where the hero was last standing. Negative means "at the start of the street".
var hero_x := -1.0


## Reads one of the JSON files in res://data.
func load_place(id: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % id))
	assert(parsed is Dictionary, "Bad place file: %s" % id)
	return parsed


func go_to(scene: String) -> void:
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % scene)


## A sprite of design art, drawn at the size it was designed.
static func art(path: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/art/%s.svg" % path)
	sprite.scale = ART_SCALE
	return sprite
