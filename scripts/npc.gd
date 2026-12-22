extends CharacterBody3D
@export var npc_id: String
@export var speed: float = 2.0
var trust: float = 0.0
var memories: Array[Dictionary] = []
var destination: Vector3
var has_destination := false
func remember(event: String, impact: float):
	memories.append({"event": event, "day": World.day})
	trust = clampf(trust + impact, -100, 100)
func set_destination(point: Vector3):
	destination = point
	has_destination = true
func _physics_process(delta):
	var offset = destination - global_position
	offset.y = 0
	var direction = offset.normalized() if has_destination and offset.length() > 0.5 else Vector3.ZERO
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
