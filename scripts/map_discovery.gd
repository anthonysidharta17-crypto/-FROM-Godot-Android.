extends Node
signal marker_changed(id: String)
var markers: Dictionary = {}
func discover(id: String, position: Vector3, kind: String):
	if not markers.has(id):
		markers[id] = {"position":[position.x,position.y,position.z],"kind":kind,"talisman":"unknown","vehicle":"unknown"}
		marker_changed.emit(id)
func inspect_talisman(id: String, present: bool):
	if markers.has(id):
		markers[id]["talisman"] = "present" if present else "absent"
		marker_changed.emit(id)
func inspect_vehicle(id: String, working: bool):
	if markers.has(id):
		markers[id]["vehicle"] = "working" if working else "broken"
		marker_changed.emit(id)
func snapshot() -> Dictionary:
	return markers.duplicate(true)
func restore(data: Dictionary):
	markers = data.duplicate(true)
	for id in markers:
		marker_changed.emit(id)
