class_name BillsService
extends RefCounted
## Transparent recurring household bills & utilities service.


static func ensure_bills(profile: PlayerProfileData, current_day: int) -> void:
	if profile == null:
		return
	var bills_var: Variant = profile.future_data.get("bills", [])
	var bills: Array = bills_var if bills_var is Array else []
	if not bills.is_empty():
		return
	for b in EconomyConfig.get_recurring_bills():
		var interval := int(b.get("interval_days", 3))
		bills.append({
			"id": str(b.get("id", "")),
			"name": str(b.get("name", "Utility")),
			"amount": int(b.get("amount", 0)),
			"interval_days": interval,
			"due_day": current_day + interval,
			"paid": false,
		})
	profile.future_data["bills"] = bills


static func get_bills(profile: PlayerProfileData, current_day: int) -> Array[Dictionary]:
	ensure_bills(profile, current_day)
	var out: Array[Dictionary] = []
	var raw: Variant = profile.future_data.get("bills", [])
	if raw is Array:
		for b in raw:
			if b is Dictionary:
				out.append(b as Dictionary)
	return out


static func pay_bill(profile: PlayerProfileData, bill_id: String, current_day: int, timestamp: String = "") -> bool:
	ensure_bills(profile, current_day)
	var bills: Array = profile.future_data.get("bills", [])
	for b in bills:
		if b is Dictionary and str((b as Dictionary).get("id", "")) == bill_id:
			var bd := b as Dictionary
			var amount := int(bd.get("amount", 0))
			var tx_id := "bill_%s_d%d" % [bill_id, int(bd.get("due_day", current_day))]
			if not WalletService.spend_cash(profile, amount, "Paid " + str(bd.get("name", "Bill")), tx_id, timestamp):
				return false
			bd["due_day"] = maxi(current_day, int(bd.get("due_day", current_day))) + int(bd.get("interval_days", 3))
			bd["paid"] = true
			profile.future_data["bills"] = bills
			return true
	return false
