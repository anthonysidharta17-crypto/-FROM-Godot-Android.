extends Node
@export var face: MeshInstance3D
var targets: Dictionary = {}
@export var response_speed := 8.0
func set_expression(weights: Dictionary):
	for key in weights:
		targets[str(key)] = clampf(float(weights[key]), 0.0, 1.0)
func _process(delta):
	if not is_instance_valid(face) or not face.mesh is ArrayMesh:
		return
	for i in range(face.mesh.get_blend_shape_count()):
		var key = str(face.mesh.get_blend_shape_name(i))
		if targets.has(key):
			face.set_blend_shape_value(i, move_toward(face.get_blend_shape_value(i), targets[key], delta * response_speed))
