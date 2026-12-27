class_name DialogueRepository
extends RefCounted
## Loads personality-specific Taglish dialogue profiles from JSON.

static var _cache: Dictionary = {}


static func get_dialogue(npc_id: String, path: String = "res://data/dialogues/barangay_dialogues.json") -> Dictionary:
	if _cache.is_empty() and FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var json := JSON.new()
			if json.parse(f.get_as_text()) == OK and json.data is Dictionary:
				_cache = json.data as Dictionary
			f.close()

	var entry: Variant = _cache.get(npc_id, {})
	if entry is Dictionary and not (entry as Dictionary).is_empty():
		return entry as Dictionary

	return {
		"greeting_stranger": "Magandang araw! Kumusta?",
		"greeting_friend": "Uy, kumusta ka na?",
		"ask_work": "Laging abala pero masaya naman dito sa barangay.",
		"ask_news": "Tahimik at maayos ang paligid ngayon.",
		"gift_thanks": "Salamat nang marami!",
		"farewell": "Ingat ka!"
	}
