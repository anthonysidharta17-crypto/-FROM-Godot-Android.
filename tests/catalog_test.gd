extends SceneTree
func _initialize():
	var failed := false
	for entry in [["protagonists",4],["npcs",40],["monsters",32]]:
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + entry[0] + ".json"))
		if not data is Array or data.size() != entry[1]:
			failed = true
			continue
		var ids := {}
		for item in data:
			if not item is Dictionary or not item.has("id") or ids.has(item.get("id")):
				failed = true
			else:
				ids[item.id] = true
	quit(1 if failed else 0)
