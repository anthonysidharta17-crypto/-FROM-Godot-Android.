extends Node
signal changed
var quests: Dictionary = {}
func activate(id: String, objectives: Array):
	if not quests.has(id):
		quests[id] = {"objectives": objectives.duplicate(), "completed": [], "state": "active"}
		changed.emit()
func complete_objective(id: String, objective: String):
	if not quests.has(id):
		return
	var quest: Dictionary = quests[id]
	if objective not in quest.objectives or objective in quest.completed:
		return
	quest.completed.append(objective)
	if quest.completed.size() == quest.objectives.size():
		quest.state = "completed"
	changed.emit()
