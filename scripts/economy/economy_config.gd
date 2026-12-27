class_name EconomyConfig
extends RefCounted
## Centralized economy configuration loaded from res://data/economy/economy_config.json.

static var _cache: Dictionary = {}


static func get_config(path: String = "res://data/economy/economy_config.json") -> Dictionary:
	if _cache.is_empty() and FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var json := JSON.new()
			if json.parse(f.get_as_text()) == OK and json.data is Dictionary:
				_cache = json.data as Dictionary
			f.close()
	return _cache


static func get_starting_cash() -> int:
	return int(get_config().get("starting_cash_php", 500))


static func get_starting_bank() -> int:
	return int(get_config().get("starting_bank_php", 1000))


static func get_rank_for_shifts(shifts_completed: int) -> Dictionary:
	var ranks: Variant = get_config().get("career_ranks", [])
	var chosen := {"name": "Entry-Level", "min_shifts": 0, "salary_multiplier": 1.0}
	if ranks is Array:
		for r in ranks:
			if r is Dictionary and shifts_completed >= int((r as Dictionary).get("min_shifts", 0)):
				chosen = r as Dictionary
	return chosen


static func get_recurring_bills() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var raw: Variant = get_config().get("recurring_bills", [])
	if raw is Array:
		for b in raw:
			if b is Dictionary:
				out.append(b as Dictionary)
	return out
