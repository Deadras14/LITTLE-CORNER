class_name NPCDefinition
extends RefCounted
## Data-driven NPC definition loaded from res://data/npcs/barangay_npcs.json.

var id: String = ""
var display_name: String = ""
var occupation: String = ""
var personality: String = "warm"
var home_location: String = ""
var work_location: String = ""
var appearance: Dictionary = {}
var schedule: Array[Dictionary] = []


static func load_all(path: String = "res://data/npcs/barangay_npcs.json") -> Array[NPCDefinition]:
	var result: Array[NPCDefinition] = []
	if not FileAccess.file_exists(path):
		return result
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return result
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK or not (json.data is Dictionary):
		f.close()
		return result
	f.close()

	var arr: Variant = (json.data as Dictionary).get("npcs", [])
	if arr is Array:
		for raw in arr:
			if raw is Dictionary:
				var d := raw as Dictionary
				var def := NPCDefinition.new()
				def.id = str(d.get("id", ""))
				def.display_name = str(d.get("display_name", "Resident"))
				def.occupation = str(d.get("occupation", "Neighbor"))
				def.personality = str(d.get("personality", "warm"))
				def.home_location = str(d.get("home_location", ""))
				def.work_location = str(d.get("work_location", ""))
				var app: Variant = d.get("appearance", {})
				if app is Dictionary:
					def.appearance = app as Dictionary
				var sched: Variant = d.get("schedule", [])
				if sched is Array:
					for entry in sched:
						if entry is Dictionary:
							def.schedule.append(entry as Dictionary)
				def.schedule.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
					return int(a.get("minute", 0)) < int(b.get("minute", 0))
				)
				result.append(def)
	return result


func get_scheduled_entry(minute_of_day: int) -> Dictionary:
	if schedule.is_empty():
		return {}
	var chosen: Dictionary = schedule[schedule.size() - 1]
	for entry in schedule:
		if int(entry.get("minute", 0)) <= minute_of_day:
			chosen = entry
	return chosen
