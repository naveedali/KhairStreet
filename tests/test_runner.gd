extends Node
## Runs every tests/test_*.gd file. Usage:
##   godot --headless res://tests/test_runner.tscn
## A script or engine error fails the test it happens in, even if every check passed.


class ErrorCatcher extends Logger:
	var errors: PackedStringArray = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _traces: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			errors.append("%s (%s:%d)" % [rationale if rationale else code, file, line])


var _catcher := ErrorCatcher.new()


func _ready() -> void:
	OS.add_logger(_catcher)
	Game.save_path = "user://test_progress.json"
	await get_tree().process_frame
	var passed := 0
	var failed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or file.get_extension() != "gd" or file in ["test_case.gd", "test_runner.gd"]:
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			failed += 1
			print("  FAIL  %s does not compile" % file)
			continue
		var suite: TestCase = script.new()
		add_child(suite)
		for method in suite.get_script().get_script_method_list():
			if not method.name.begins_with("test_"):
				continue
			suite.failures.clear()
			_catcher.errors.clear()
			Game.start_over()
			Game.stage = Game.stages.size() - 1  # Tests can go anywhere unless they close stages themselves.
			await suite.call(method.name)
			suite.reset()
			suite.failures.append_array(_catcher.errors)
			if suite.failures.is_empty():
				passed += 1
				print("  ok    %s.%s" % [file.get_basename(), method.name])
			else:
				failed += 1
				print("  FAIL  %s.%s\n        %s" % [file.get_basename(), method.name, "\n        ".join(suite.failures)])
		suite.free()
	DirAccess.remove_absolute(Game.save_path)
	print("\n%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed else 0)
