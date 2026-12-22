extends CharacterBody3D
enum State { WANDER, LURE, APPROACH, STUNNED }
var state := State.WANDER
@export var walking_speed: float = 1.5
var target: Node3D
var stun_remaining: float = 0.0
func stun(seconds: float):
	stun_remaining = maxf(stun_remaining, seconds)
	state = State.STUNNED
func _physics_process(delta):
	var direction := Vector3.ZERO
	if stun_remaining > 0:
		stun_remaining -= delta
		if stun_remaining <= 0:
			state = State.WANDER
	elif is_instance_valid(target) and state == State.APPROACH:
		var offset = target.global_position - global_position
		offset.y = 0
		if offset.length() > 1.5:
			direction = offset.normalized()
	velocity.x = direction.x * walking_speed
	velocity.z = direction.z * walking_speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
