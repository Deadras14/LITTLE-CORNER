class_name WalletService
extends RefCounted
## Centralized integer-PHP wallet, banking, and validated transaction ledger.
## Stores state directly in PlayerProfileData.future_data (single source of truth).

const MAX_TRANSACTIONS := 100


static func ensure_initialized(profile: PlayerProfileData) -> void:
	if profile == null:
		return
	if not profile.future_data.has("currency_php"):
		profile.future_data["currency_php"] = EconomyConfig.get_starting_cash()
	if not profile.future_data.has("bank_balance_php"):
		profile.future_data["bank_balance_php"] = EconomyConfig.get_starting_bank()
	if not profile.future_data.has("transactions"):
		profile.future_data["transactions"] = []


static func get_cash(profile: PlayerProfileData) -> int:
	ensure_initialized(profile)
	return int(profile.future_data.get("currency_php", 0))


static func get_bank(profile: PlayerProfileData) -> int:
	ensure_initialized(profile)
	return int(profile.future_data.get("bank_balance_php", 0))


static func get_transactions(profile: PlayerProfileData) -> Array[Dictionary]:
	ensure_initialized(profile)
	var out: Array[Dictionary] = []
	var raw: Variant = profile.future_data.get("transactions", [])
	if raw is Array:
		for entry in raw:
			if entry is Dictionary:
				out.append(entry as Dictionary)
	return out


static func has_transaction_id(profile: PlayerProfileData, tx_id: String) -> bool:
	if tx_id.is_empty():
		return false
	for tx in get_transactions(profile):
		if str(tx.get("id", "")) == tx_id:
			return true
	return false


static func add_income(profile: PlayerProfileData, amount: int, description: String, tx_id: String = "", timestamp: String = "") -> bool:
	if profile == null or amount <= 0:
		return false
	ensure_initialized(profile)
	if not tx_id.is_empty() and has_transaction_id(profile, tx_id):
		return false
	profile.future_data["currency_php"] = get_cash(profile) + amount
	_record_tx(profile, "income", amount, description, tx_id, timestamp)
	return true


static func spend_cash(profile: PlayerProfileData, amount: int, description: String, tx_id: String = "", timestamp: String = "") -> bool:
	if profile == null or amount <= 0:
		return false
	ensure_initialized(profile)
	if not tx_id.is_empty() and has_transaction_id(profile, tx_id):
		return false
	var cur := get_cash(profile)
	if cur < amount:
		return false
	profile.future_data["currency_php"] = cur - amount
	_record_tx(profile, "expense", amount, description, tx_id, timestamp)
	return true


static func deposit_to_bank(profile: PlayerProfileData, amount: int, timestamp: String = "") -> bool:
	if profile == null or amount <= 0:
		return false
	ensure_initialized(profile)
	var cash := get_cash(profile)
	if cash < amount:
		return false
	profile.future_data["currency_php"] = cash - amount
	profile.future_data["bank_balance_php"] = get_bank(profile) + amount
	_record_tx(profile, "deposit", amount, "Bank Deposit", "", timestamp)
	return true


static func withdraw_from_bank(profile: PlayerProfileData, amount: int, timestamp: String = "") -> bool:
	if profile == null or amount <= 0:
		return false
	ensure_initialized(profile)
	var bank := get_bank(profile)
	if bank < amount:
		return false
	profile.future_data["bank_balance_php"] = bank - amount
	profile.future_data["currency_php"] = get_cash(profile) + amount
	_record_tx(profile, "withdraw", amount, "Bank Withdrawal", "", timestamp)
	return true


static func _record_tx(profile: PlayerProfileData, tx_type: String, amount: int, description: String, tx_id: String, timestamp: String) -> void:
	var txs: Variant = profile.future_data.get("transactions", [])
	var arr: Array = txs if txs is Array else []
	var final_id := tx_id if not tx_id.is_empty() else ("tx_%d_%d" % [Time.get_ticks_msec(), arr.size()])
	arr.push_front({
		"id": final_id,
		"type": tx_type,
		"amount": amount,
		"description": description,
		"timestamp": timestamp if not timestamp.is_empty() else "Day 1",
	})
	if arr.size() > MAX_TRANSACTIONS:
		arr.resize(MAX_TRANSACTIONS)
	profile.future_data["transactions"] = arr
