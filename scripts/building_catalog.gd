extends Node
func load_building(id: String) -> Dictionary:
	if not id.is_valid_identifier():
		return {}
	var path = "res://world/buildings/" + id + ".json"
	if not FileAccess.file_exists(path):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}
func load_town() -> Dictionary:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://world/town/layout.json"))
	return data if data is Dictionary else {}
