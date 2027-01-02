extends Node
## Runs every tests/test_*.gd file. Usage:
##   godot --headless res://tests/test_runner.tscn


func _ready() -> void:
	await get_tree().process_frame
	var passed := 0
	var failed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or file.get_extension() != "gd" or file in ["test_case.gd", "test_runner.gd"]:
			continue
		var suite: TestCase = load("res://tests/" + file).new()
		add_child(suite)
		for method in suite.get_script().get_script_method_list():
			if not method.name.begins_with("test_"):
				continue
			suite.failures.clear()
			await suite.call(method.name)
			suite.reset()
			if suite.failures.is_empty():
				passed += 1
				print("  ok    %s.%s" % [file.get_basename(), method.name])
			else:
				failed += 1
				print("  FAIL  %s.%s\n        %s" % [file.get_basename(), method.name, "\n        ".join(suite.failures)])
		suite.free()
	print("\n%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed else 0)
