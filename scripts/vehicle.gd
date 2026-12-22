extends VehicleBody3D
@export var max_force := 180.0
@export var max_steer := 0.4
var fuel := 100.0
var driver_present := false
func drive(throttle: float, turn: float, braking: bool):
	engine_force = clampf(throttle, -1, 1) * max_force if driver_present and fuel > 0 else 0.0
	steering = clampf(turn, -1, 1) * max_steer
	brake = 30.0 if braking or not driver_present else 0.0
func _physics_process(delta):
	fuel = maxf(0, fuel - absf(engine_force) * delta * 0.0001)
