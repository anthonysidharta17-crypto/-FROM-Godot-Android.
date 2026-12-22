extends Node3D
signal state_changed(open: bool)
@export var hinge: Node3D
@export var locked := false
@export var open_angle := 95.0
@export var interaction_distance := 2.0
var is_open := false
var motion: Tween
func interact(actor: Node3D) -> bool:
	if locked or not is_instance_valid(actor) or global_position.distance_to(actor.global_position) > interaction_distance or not is_instance_valid(hinge):
		return false
	is_open = not is_open
	if motion and motion.is_valid():
		motion.kill()
	motion = create_tween()
	motion.tween_property(hinge,"rotation_degrees:y",open_angle if is_open else 0.0,0.45)
	state_changed.emit(is_open)
	return true
