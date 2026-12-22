extends Node3D
signal door_changed(open: bool)
@export var protected_by_talisman := false
var door_open := false
var window_open := false
func set_door(value: bool):
	door_open = value
	door_changed.emit(value)
func is_protected() -> bool:
	return protected_by_talisman and not door_open and not window_open
