extends CharacterBody3D
@export var speed: float = 4.0
@export var stamina: float = 100.0
var health: float = 100.0
var inventory: Dictionary = {}
var move_input := Vector2.ZERO
func set_move_input(value: Vector2):
	move_input = value.limit_length()
func _physics_process(delta):
	var input = move_input
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity.x = input.x * speed
	velocity.z = input.y * speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
func take_damage(amount: float):
	health = clampf(health - maxf(amount, 0), 0, 100)
func add_item(id: String, count: int):
	if count > 0:
		inventory[id] = int(inventory.get(id, 0)) + count
func consume_item(id: String, count: int) -> bool:
	if count <= 0 or int(inventory.get(id, 0)) < count:
		return false
	inventory[id] -= count
	return true
