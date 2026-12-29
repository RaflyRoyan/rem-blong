extends SceneTree
## Runs every test_* method in tests/test_*.gd.
## Usage: godot --headless --path . -s tests/run_tests.gd [-- part parts]


class ErrorCatcher extends Logger:
	## GDScript aborts a method on a runtime error without telling the caller,
	## so errors are collected here and counted as test failures.
	var messages: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			messages.append("%s:%d %s" % [file, line, rationale if rationale else code])


class Checker extends RefCounted:
	var failures: Array[String] = []
	var checks := 0

	func ok(condition: bool, message := "") -> void:
		checks += 1
		if not condition:
			failures.append(message if message else "expected true")

	func eq(actual: Variant, expected: Variant) -> void:
		ok(typeof(actual) == typeof(expected) and actual == expected,
				"expected %s, got %s" % [var_to_str(expected), var_to_str(actual)])

	func near(actual: float, expected: float, tolerance := 0.01) -> void:
		ok(absf(actual - expected) <= tolerance,
				"expected %f (+/- %f), got %f" % [expected, tolerance, actual])


func _initialize() -> void:
	# Wait until the root window is in the tree, so tests can add scenes.
	_run.call_deferred()


func _run() -> void:
	var catcher := ErrorCatcher.new()
	OS.add_logger(catcher)
	var passed := 0
	var failed := 0
	var files := Array(DirAccess.get_files_at("res://tests")).filter(func(file: String) -> bool:
		return file.begins_with("test_") and file.ends_with(".gd"))
	# "-- 1 3" runs every third test, starting with the second.
	var part := OS.get_cmdline_user_args()
	var number := -1
	for file: String in files:
		var script := load("res://tests/" + file) as GDScript
		if script == null or not script.can_instantiate():
			print("FAIL %s: script did not load" % file)
			failed += 1
			continue
		for method in script.get_script_method_list():
			var test_name: String = method.name
			if not test_name.begins_with("test_"):
				continue
			number += 1
			if part.size() == 2 and number % int(part[1]) != int(part[0]):
				continue
			var checker := Checker.new()
			catcher.messages.clear()
			script.new().call(test_name, checker)
			var problems := checker.failures + catcher.messages
			if checker.checks == 0:
				problems.append("no checks ran")
			if problems.is_empty():
				passed += 1
			else:
				failed += 1
				for problem in problems:
					print("FAIL %s %s: %s" % [file, test_name, problem])
	if passed + failed == 0:
		print("FAIL no tests found")
		failed = 1
	OS.remove_logger(catcher)
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
