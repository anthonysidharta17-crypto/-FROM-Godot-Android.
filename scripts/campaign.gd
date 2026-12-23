extends Node
signal chapter_changed(id: int)
signal objective_completed(objective: String)
var chapters: Array = []
var chapter_id: int = 1
var flags: Dictionary = {}
var completed: Dictionary = {}
var ending: String = ""
func _ready():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://story/chapters.json"))
	if data is Dictionary and data.get("chapters") is Array:
		chapters = data.chapters
func current_chapter() -> Dictionary:
	for chapter in chapters:
		if int(chapter.id) == chapter_id:
			return chapter
	return {}
func record_event(event: String):
	flags[event] = true
func prerequisites_met(chapter: Dictionary) -> bool:
	for requirement in chapter.get("requires", []):
		if not flags.get(requirement, false):
			return false
	return true
func complete_objective(objective: String) -> bool:
	var chapter = current_chapter()
	if chapter.is_empty() or not prerequisites_met(chapter) or not objective in chapter.get("objectives", []):
		return false
	var key = str(chapter_id) + ":" + objective
	if completed.has(key):
		return false
	completed[key] = true
	objective_completed.emit(objective)
	return true
func chapter_complete() -> bool:
	var chapter = current_chapter()
	if chapter.is_empty() or not prerequisites_met(chapter):
		return false
	for objective in chapter.get("objectives", []):
		if not completed.has(str(chapter_id) + ":" + str(objective)):
			return false
	return true
func advance() -> bool:
	var chapter = current_chapter()
	if not chapter_complete() or not chapter.has("unlock"):
		return false
	var next_id = int(chapter.unlock)
	for next in chapters:
		if int(next.id) == next_id and prerequisites_met(next):
			chapter_id = next_id
			chapter_changed.emit(chapter_id)
			return true
	return false
func choose_ending(value: String) -> bool:
	if not ending.is_empty() or not chapter_complete() or not value in current_chapter().get("endings", []):
		return false
	ending = value
	return true
func snapshot() -> Dictionary:
	return {"chapter_id":chapter_id,"flags":flags.duplicate(true),"completed":completed.duplicate(true),"ending":ending}
