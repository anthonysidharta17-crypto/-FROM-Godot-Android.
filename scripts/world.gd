extends Node
signal day_changed(day: int)
var day: int = 1
var elapsed: float = 0.0
var flags: Dictionary = {}
var inventories: Dictionary = {}
func _process(delta: float):
	elapsed += delta
	if elapsed >= 1200.0:
		elapsed -= 1200.0
		day += 1
		day_changed.emit(day)
func snapshot() -> Dictionary:
	return {"version": 1, "day": day, "elapsed": elapsed, "flags": flags, "inventories": inventories}
func save_local() -> Error:
	var file = FileAccess.open("user://world.json", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(snapshot()))
	return OK
func load_local() -> Error:
	var file = FileAccess.open("user://world.json", FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary or data.get("version") != 1:
		return ERR_INVALID_DATA
	day = int(data.get("day", 1))
	elapsed = float(data.get("elapsed", 0))
	flags = data.get("flags", {})
	inventories = data.get("inventories", {})
	return OK
