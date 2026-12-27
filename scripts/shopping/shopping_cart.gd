class_name ShoppingCart
extends RefCounted
## Reusable shopping cart supporting quantity selection, checkout validation, and receipts.

var shop_name: String = ""
var _lines: Dictionary = {} # item_id -> {id, name, price, category, qty}


func add_item(item_id: String, item_name: String, price: int, category: String = "misc", qty: int = 1) -> void:
	if item_id.is_empty() or price <= 0 or qty <= 0:
		return
	if _lines.has(item_id):
		(_lines[item_id] as Dictionary)["qty"] = int((_lines[item_id] as Dictionary)["qty"]) + qty
	else:
		_lines[item_id] = {
			"id": item_id,
			"name": item_name,
			"price": price,
			"category": category,
			"qty": qty,
		}


func set_quantity(item_id: String, qty: int) -> void:
	if not _lines.has(item_id):
		return
	if qty <= 0:
		_lines.erase(item_id)
	else:
		(_lines[item_id] as Dictionary)["qty"] = qty


func get_lines() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for v in _lines.values():
		out.append(v as Dictionary)
	return out


func get_total() -> int:
	var total := 0
	for v in _lines.values():
		var d := v as Dictionary
		total += int(d.get("price", 0)) * int(d.get("qty", 0))
	return total


func clear() -> void:
	_lines.clear()


func checkout(profile: PlayerProfileData, timestamp: String = "") -> Dictionary:
	var total := get_total()
	if _lines.is_empty() or total <= 0:
		return {"ok": false, "error": "Cart is empty."}

	var label := "Shopped at %s" % (shop_name if not shop_name.is_empty() else "Store")
	if not WalletService.spend_cash(profile, total, label, "", timestamp):
		return {"ok": false, "error": "Insufficient cash (Need ₱%d)." % total}

	var receipt_lines: Array[Dictionary] = []
	for line in get_lines():
		InventoryService.add_item(
			profile,
			str(line["id"]),
			str(line["name"]),
			int(line["qty"]),
			str(line.get("category", "misc"))
		)
		receipt_lines.append(line.duplicate())

	clear()
	return {
		"ok": true,
		"shop_name": shop_name,
		"total": total,
		"timestamp": timestamp,
		"lines": receipt_lines,
	}
