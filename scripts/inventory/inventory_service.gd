class_name InventoryService
extends RefCounted
## Unified inventory helper operating on PlayerProfileData.future_data["inventory"].


static func get_items(profile: PlayerProfileData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if profile == null:
		return out
	var raw: Variant = profile.future_data.get("inventory", [])
	if raw is Array:
		for entry in raw:
			if entry is Dictionary:
				out.append(entry as Dictionary)
	return out


static func add_item(profile: PlayerProfileData, item_id: String, item_name: String, qty: int = 1, category: String = "misc") -> void:
	if profile == null or item_id.is_empty() or qty <= 0:
		return
	var inv_var: Variant = profile.future_data.get("inventory", [])
	var inv: Array = inv_var if inv_var is Array else []
	for entry in inv:
		if entry is Dictionary and str((entry as Dictionary).get("id", "")) == item_id:
			(entry as Dictionary)["qty"] = int((entry as Dictionary).get("qty", 0)) + qty
			profile.future_data["inventory"] = inv
			return
	inv.append({
		"id": item_id,
		"name": item_name,
		"category": category,
		"qty": qty,
	})
	profile.future_data["inventory"] = inv


static func get_total_count(profile: PlayerProfileData) -> int:
	var total := 0
	for item in get_items(profile):
		total += int(item.get("qty", 0))
	return total
