extends RefCounted


func test_lines_do_not_repeat_back_to_back(t) -> void:
	t.ok(Lecture.LINES.size() >= 8)
	var lecture := Lecture.new()
	var last := ""
	for i in 200:
		var line := lecture.next()
		t.ok(line != last)
		last = line
