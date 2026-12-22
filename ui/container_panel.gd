extends PanelContainer
var current: Node
var actor: Node3D
var items: VBoxContainer
func _ready():
	var root = VBoxContainer.new()
	add_child(root)
	var heading = Label.new()
	heading.text = "Conteúdo"
	root.add_child(heading)
	items = VBoxContainer.new()
	root.add_child(items)
	var close_button = Button.new()
	close_button.text = "Fechar"
	close_button.pressed.connect(close_panel)
	root.add_child(close_button)
	hide()
func show_container(container: Node, player: Node3D):
	if is_instance_valid(current):
		close_panel()
	current = container
	actor = player
	current.contents_changed.connect(refresh)
	refresh()
	show()
func refresh():
	for child in items.get_children():
		items.remove_child(child)
		child.queue_free()
	if not is_instance_valid(current):
		return
	if current.contents.is_empty():
		var empty = Label.new()
		empty.text = "Vazio"
		items.add_child(empty)
	for item in current.contents:
		var button = Button.new()
		button.text = "%s × %d — Pegar" % [item,current.contents[item]]
		button.pressed.connect(take_one.bind(str(item)))
		items.add_child(button)
func take_one(item: String):
	if is_instance_valid(current):
		current.take(actor,item,1)
func close_panel():
	if is_instance_valid(current):
		if current.contents_changed.is_connected(refresh):
			current.contents_changed.disconnect(refresh)
		current.close()
	current = null
	hide()
