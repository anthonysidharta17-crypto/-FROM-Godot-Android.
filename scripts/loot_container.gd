extends Node3D
signal opened(container: Node)
signal contents_changed
@export var container_id: String
@export var locked := false
@export var interaction_distance := 2.0
@export var contents: Dictionary = {}
var is_open := false
func interact(actor: Node3D) -> bool:
	if locked or not is_instance_valid(actor) or global_position.distance_to(actor.global_position) > interaction_distance:
		return false
	is_open = true
	opened.emit(self)
	return true
func take(actor: Node3D, item: String, count: int) -> bool:
	if not is_open or locked or count <= 0 or not is_instance_valid(actor) or global_position.distance_to(actor.global_position) > interaction_distance:
		return false
	if int(contents.get(item, 0)) < count or not actor.has_method("add_item"):
		return false
	actor.call("add_item", item, count)
	contents[item] = int(contents[item]) - count
	if contents[item] == 0:
		contents.erase(item)
	contents_changed.emit()
	return true
func close():
	is_open = false
func snapshot() -> Dictionary:
	return {"id":container_id,"locked":locked,"contents":contents.duplicate(true)}
func restore(data: Dictionary):
	locked = bool(data.get("locked", false))
	contents = data.get("contents", {}).duplicate(true)
	is_open = false
