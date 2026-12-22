extends Node3D
var player: CharacterBody3D
var camera: Camera3D
var held := {}
func _ready():
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50,-30,0)
	light.shadow_enabled = true
	add_child(light)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.35,0.42,0.48)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.65,0.68,0.72)
	env.environment.ambient_light_energy = 0.65
	add_child(env)
	box(Vector3(75,-0.5,15),Vector3(300,1,200),Color(0.19,0.27,0.15),true)
	var layout = JSON.parse_string(FileAccess.get_file_as_string("res://world/town/master_layout.json"))
	for road in layout.roads:
		for i in range(road.points.size()-1):
			var a = vec(road.points[i])
			var b = vec(road.points[i+1])
			var surface = box((a+b)/2+Vector3(0,0.015,0),Vector3(a.distance_to(b),0.03,road.width),Color(0.15,0.15,0.15),false)
			surface.rotation.y = -atan2(b.z-a.z,b.x-a.x)
	for entry in layout.buildings:
		var pos = vec(entry.position)
		var w = 8.0
		var l = 10.0
		if entry.id == "colonia":
			w = 24.0
			l = 18.0
		var asset = "res://assets/generated/buildings/%s.glb" % entry.id
		if ResourceLoader.exists(asset):
			var building = load(asset).instantiate()
			add_child(building)
			building.position = pos
			building.rotation.y = PI if pos.z < 0 else 0.0
			add_model_collisions(building)
			continue
		var wall = Color(0.44,0.36,0.26)
		for sign_value in [-1,1]:
			box(pos+Vector3(sign_value*w/2,1.5,0),Vector3(0.2,3,l),wall,true)
		box(pos+Vector3(0,1.5,l/2),Vector3(w,3,0.2),wall,true)
		for sign_value in [-1,1]:
			box(pos+Vector3(sign_value*(w+1.2)/4,1.5,-l/2),Vector3((w-1.2)/2,3,0.2),wall,true)
		box(pos+Vector3(0,3.15,0),Vector3(w+0.5,0.3,l+0.5),Color(0.17,0.15,0.13),true)
	player = preload("res://scenes/player.tscn").instantiate()
	add_child(player)
	player.position = Vector3(0,1.1,0)
	var hero_path = "res://assets/generated/protagonists/lucas.glb"
	if ResourceLoader.exists(hero_path):
		var hero = load(hero_path).instantiate()
		player.add_child(hero)
		hero.position.y = -1.0
		player.get_node("Placeholder").hide()
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	var layer = CanvasLayer.new()
	add_child(layer)
	var title = Label.new()
	title.text = "Um Lugar Para Nunca Mais Esquecer — Protótipo"
	title.position = Vector2(16,12)
	layer.add_child(title)
	var controls = GridContainer.new()
	controls.columns = 3
	layer.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	controls.position = Vector2(20,get_viewport().get_visible_rect().size.y-150)
	for key in ["","↑","","←","↓","→"]:
		var button = Button.new()
		button.text = key
		button.custom_minimum_size = Vector2(64,64)
		controls.add_child(button)
		if key == "":
			button.modulate.a = 0
			button.disabled = true
		else:
			button.button_down.connect(func(): held[key] = true)
			button.button_up.connect(func(): held.erase(key))
func add_model_collisions(node: Node):
	if node is MeshInstance3D:
		node.create_trimesh_collision()
	for child in node.get_children():
		if child is Node3D and not child is StaticBody3D:
			add_model_collisions(child)
func vec(a: Array) -> Vector3:
	return Vector3(a[0],a[1],a[2])
func box(pos: Vector3,size: Vector3,color: Color,solid: bool) -> Node3D:
	var root: Node3D = StaticBody3D.new() if solid else Node3D.new()
	add_child(root)
	root.position = pos
	var m = MeshInstance3D.new()
	var geometry = BoxMesh.new()
	geometry.size = size
	m.mesh = geometry
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	root.add_child(m)
	if solid:
		var c = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = size
		c.shape = shape
		root.add_child(c)
	return root
func _physics_process(delta):
	if not is_instance_valid(player):
		return
	var direction = Vector2(int(held.has("→"))-int(held.has("←")),int(held.has("↓"))-int(held.has("↑")))
	player.set_move_input(direction)
	var target = player.global_position + Vector3(0,2.7,4.5)
	camera.global_position = camera.global_position.lerp(target,1.0-exp(-8.0*delta))
	camera.look_at(player.global_position+Vector3(0,0.5,0))
