extends Node3D
func _ready():
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	add_child(light)
	var floor_body = StaticBody3D.new()
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(100, 1, 100)
	mesh.mesh = box
	floor_body.add_child(mesh)
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = box.size
	collision.shape = shape
	floor_body.add_child(collision)
	add_child(floor_body)
	floor_body.position.y = -0.5
	var camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0, 8, 12)
	camera.look_at(Vector3.ZERO)
	var label = Label.new()
	label.text = "Base técnica — aguardando importação dos gráficos originais"
	label.position = Vector2(20, 20)
	add_child(label)
