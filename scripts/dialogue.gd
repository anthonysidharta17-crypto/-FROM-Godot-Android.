extends Node
signal line_changed(speaker: String, line: String)
signal finished
var lines: Array = []
var index := 0
func start(sequence: Array):
	lines = sequence.duplicate(true)
	index = 0
	advance()
func advance():
	if index >= lines.size():
		finished.emit()
		return
	var line: Dictionary = lines[index]
	index += 1
	line_changed.emit(str(line.get("speaker", "")), str(line.get("text", "")))
