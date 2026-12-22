extends Node
signal weather_changed(raining: bool)
var raining := false
var wetness := 0.0
func set_rain(active: bool):
	raining = active
	weather_changed.emit(active)
func _process(delta):
	wetness = move_toward(wetness, 1.0 if raining else 0.0, delta * 0.02)
