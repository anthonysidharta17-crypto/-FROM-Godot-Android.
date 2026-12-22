extends Node
var protagonists: Array = []
var npcs: Array = []
var monsters: Array = []
func _ready():
	protagonists = read_catalog("res://data/protagonists.json")
	npcs = read_catalog("res://data/npcs.json")
	monsters = read_catalog("res://data/monsters.json")
func read_catalog(path: String) -> Array:
	if not FileAccess.file_exists(path):
		push_error("Missing catalog: " + path)
		return []
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Array:
		push_error("Invalid catalog: " + path)
		return []
	return data
