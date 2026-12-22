extends Area3D
@export var destination: Node3D
var cooldowns: Dictionary = {}
func _ready():
	body_entered.connect(_on_entered)
func _on_entered(body: Node3D):
	if not is_instance_valid(destination) or not body.is_in_group("players"):
		return
	var now = Time.get_ticks_msec()
	var id = body.get_instance_id()
	if now < int(body.get_meta("portal_cooldown", 0)):
		return
	body.set_meta("portal_cooldown", now + 2000)
	body.global_position = destination.global_position
