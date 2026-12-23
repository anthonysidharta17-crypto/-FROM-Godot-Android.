extends Node3D
var player: CharacterBody3D
var camera: Camera3D
var held := {}
var move_touch := -1
var look_touch := -1
var stick_origin := Vector2.ZERO
var stick_input := Vector2.ZERO
var yaw := 0.0
var pitch := 0.0
var stick_base: Panel
var stick_knob: Panel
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
		hero.hide()
		player.get_node("Placeholder").hide()
	player.get_node("Placeholder").hide()
	camera = Camera3D.new()
	camera.fov = 80.0
	camera.near = 0.05
	add_child(camera)
	camera.current = true
	var layer = CanvasLayer.new()
	add_child(layer)
	var title = Label.new()
	title.text = "Um Lugar"
	title.position = Vector2(16,12)
	layer.add_child(title)
	stick_base = make_stick(layer, 144, Color(0.15,0.15,0.15,0.55))
	stick_knob = make_stick(layer, 56, Color(0.85,0.85,0.85,0.8))
	get_viewport().size_changed.connect(reset_stick)
	reset_stick()
	build_menu(layer)
	build_exploration_hud(layer)
func make_stick(layer: CanvasLayer, diameter: float, color: Color) -> Panel:
	var panel = Panel.new()
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(diameter / 2))
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size = Vector2.ONE * diameter
	layer.add_child(panel)
	return panel
func reset_stick():
	move_touch = -1
	look_touch = -1
	stick_input = Vector2.ZERO
	stick_origin = Vector2(100, get_viewport().get_visible_rect().size.y - 100)
	update_stick()
func update_stick():
	stick_base.position = stick_origin - stick_base.size / 2
	stick_knob.position = stick_origin + stick_input * 54 - stick_knob.size / 2
func _input(event):
	if not is_instance_valid(stick_base) or menu_open:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			var viewport_size = get_viewport().get_visible_rect().size
			if event.position.x < viewport_size.x * 0.5 and event.position.y > viewport_size.y * 0.4 and move_touch == -1:
				move_touch = event.index
				stick_origin = event.position
				update_stick()
			elif event.position.x >= viewport_size.x * 0.5 and look_touch == -1:
				look_touch = event.index
		else:
			if event.index == move_touch:
				move_touch = -1
				stick_input = Vector2.ZERO
				update_stick()
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			stick_input = ((event.position - stick_origin) / 54.0).limit_length()
			update_stick()
		elif event.index == look_touch:
			yaw -= event.relative.x * 0.006
			pitch = clampf(pitch - event.relative.y * 0.004, -1.35, 1.35)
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
	if menu_open:
		player.set_move_input(Vector2.ZERO)
		return
	var direction = stick_input.rotated(-yaw)
	player.set_move_input(direction)
	camera.global_position = player.global_position + Vector3(0,0.65,0)
	camera.rotation = Vector3(pitch,yaw,0)

var menu_open := true
var menu_panel: PanelContainer
var save_status: Label
const SAVE_PATH = "user://um_lugar_save.json"
func build_menu(layer: CanvasLayer):
	var pause_button = Button.new()
	pause_button.text = "Menu"
	pause_button.position = Vector2(16,48)
	layer.add_child(pause_button)
	pause_button.pressed.connect(func(): set_menu(true))
	menu_panel = PanelContainer.new()
	layer.add_child(menu_panel)
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_panel.custom_minimum_size = Vector2(280,260)
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.045,0.045,0.94)
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	menu_panel.add_theme_stylebox_override("panel",style)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	menu_panel.add_child(column)
	var heading = Label.new()
	heading.text = "UM LUGAR"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",32)
	column.add_child(heading)
	var new_button = Button.new()
	new_button.text = "Novo jogo"
	column.add_child(new_button)
	new_button.pressed.connect(func():
		player.position = Vector3(0,1.1,0)
		player.velocity = Vector3.ZERO
		set_menu(false))
	var resume_button = Button.new()
	resume_button.text = "Retomar partida"
	column.add_child(resume_button)
	resume_button.pressed.connect(func(): set_menu(false))
	var load_button = Button.new()
	load_button.text = "Carregar salvamento"
	column.add_child(load_button)
	load_button.pressed.connect(load_game)
	var save_button = Button.new()
	save_button.text = "Salvar partida"
	column.add_child(save_button)
	save_button.pressed.connect(save_game)
	save_status = Label.new()
	column.add_child(save_status)
	camera.global_position = player.global_position + Vector3(8,5,10)
	camera.look_at(player.global_position)
	set_menu(true)
func set_menu(open: bool):
	menu_open = open
	menu_panel.visible = open
	reset_stick()
	stick_base.visible = not open
	stick_knob.visible = not open
	player.set_physics_process(not open)
func save_game():
	var p = player.global_position
	var file = FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file == null:
		save_status.text = "Falha ao salvar"
		return
	file.store_string(JSON.stringify({"position":[p.x,p.y,p.z],"yaw":yaw,"pitch":pitch}))
	file.close()
	save_status.text = "Posição salva"
func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		save_status.text = "Nenhum salvamento"
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary or not data.get("position") is Array or data.position.size() != 3:
		save_status.text = "Salvamento inválido"
		return
	player.global_position = vec(data.position)
	player.velocity = Vector3.ZERO
	yaw = float(data.get("yaw",0))
	pitch = float(data.get("pitch",0.0))
	set_menu(false)

var flashlight: SpotLight3D
var objective_label: Label
func build_exploration_hud(layer: CanvasLayer):
	flashlight = SpotLight3D.new()
	flashlight.light_energy = 3.0
	flashlight.spot_range = 24.0
	flashlight.spot_angle = 32.0
	flashlight.shadow_enabled = true
	camera.add_child(flashlight)
	flashlight.visible = false
	var button = Button.new()
	button.text = "Lanterna"
	layer.add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	button.offset_left = -130
	button.offset_top = -100
	button.offset_right = -20
	button.offset_bottom = -50
	button.pressed.connect(func():
		if not menu_open:
			flashlight.visible = not flashlight.visible)
	objective_label = Label.new()
	objective_label.position = Vector2(16,90)
	layer.add_child(objective_label)
	Campaign.chapter_changed.connect(func(_id): refresh_objective())
	Campaign.objective_completed.connect(func(_objective): refresh_objective())
	refresh_objective()
func refresh_objective():
	var chapter = Campaign.current_chapter()
	var remaining: Array[String] = []
	for objective in chapter.get("objectives",[]):
		if not Campaign.completed.has(str(Campaign.chapter_id)+":"+str(objective)):
			remaining.append(str(objective))
	objective_label.text = "Objetivo: " + (remaining[0] if not remaining.is_empty() else "Capítulo concluído")
