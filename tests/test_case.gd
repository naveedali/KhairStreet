class_name TestCase
extends Node
## Base for test files. Every method starting with `test_` is run by test_runner.gd.

var failures: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_equal(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s: expected %s, got %s" % [message, expected, actual])


func wait_until(condition: Callable, seconds := 12.0) -> bool:
	var frames := int(seconds * Engine.physics_ticks_per_second)
	for i in frames:
		if condition.call():
			return true
		await get_tree().physics_frame
	return condition.call()


## Everyone and everything that can be helped, in every place.
func all_spots() -> Array[Dictionary]:
	var spots: Array[Dictionary] = []
	for id: String in Game.read_data("world").places:
		spots.append_array(Game.read_data(id).get("spots", []))
	return spots


## Adds a scene to the tree and removes it after the test.
func open(scene: String) -> Node:
	var node: Node = load("res://scenes/%s.tscn" % scene).instantiate()
	add_child(node)
	return node


func reset() -> void:
	for child in get_children():
		child.free()
