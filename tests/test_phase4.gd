extends SceneTree
## Automated Phase 4 verification suite for Little Corner (Jobs, Economy, Banking & Shopping).

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred("_run_all_tests")


func _assert(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		printerr("[FAIL] ", label)


func _run_all_tests() -> void:
	SaveManager.delete_save()
	var profile := SaveManager.load_profile()
	WalletService.ensure_initialized(profile)
	BillsService.ensure_bills(profile, 1)

	# 1. Starting balances
	_assert(WalletService.get_cash(profile) == 500, "New player starts with ₱500 cash")
	_assert(WalletService.get_bank(profile) == 1000, "New player starts with ₱1000 bank")

	# 2. Income, Expense & Validation
	_assert(WalletService.add_income(profile, 100, "Bonus", "tx_bonus_1", "Day 1"), "Income transaction succeeds")
	_assert(WalletService.get_cash(profile) == 600, "Cash updated to ₱600")
	_assert(not WalletService.add_income(profile, 100, "Bonus", "tx_bonus_1", "Day 1"), "Duplicate tx_id income blocked")
	_assert(not WalletService.spend_cash(profile, -50, "Invalid"), "Negative spend rejected")
	_assert(not WalletService.spend_cash(profile, 9999, "TooExpensive"), "Insufficient funds spend rejected")

	# 3. Banking
	_assert(WalletService.deposit_to_bank(profile, 200, "Day 1"), "Bank deposit ₱200 succeeds")
	_assert(WalletService.get_cash(profile) == 400 and WalletService.get_bank(profile) == 1200, "Cash/Bank updated after deposit")
	_assert(WalletService.withdraw_from_bank(profile, 100, "Day 1"), "Bank withdraw ₱100 succeeds")
	_assert(not WalletService.withdraw_from_bank(profile, 5000, "Day 1"), "Overdraft bank withdraw rejected")

	# 4. Job Application & Requirement Gate
	var fail_apply := JobService.apply_for_job(profile, "office_assistant")
	_assert(not bool(fail_apply.get("ok", false)), "Office Assistant rejects applicant with 0 shifts")
	var ok_apply := JobService.apply_for_job(profile, "sari_sari_assistant")
	_assert(bool(ok_apply.get("ok", false)), "Sari-Sari Store Assistant hires applicant")

	# 5. Work Schedule & Playable Job Loop #1 (Sari-Sari Store Assistant)
	var early_shift := JobService.start_shift(profile, 1, 180) # 03:00 AM
	_assert(not bool(early_shift.get("ok", false)), "Shift outside work hours rejected")
	var start_res := JobService.start_shift(profile, 1, 540) # 09:00 AM
	_assert(bool(start_res.get("ok", false)), "Sari-Sari shift starts at 09:00 AM")

	var t1 := JobService.complete_current_task(profile, 1, "Day 1")
	var t2 := JobService.complete_current_task(profile, 1, "Day 1")
	var t3 := JobService.complete_current_task(profile, 1, "Day 1")
	_assert(bool(t1.get("ok", false)) and not bool(t1.get("shift_finished", false)), "Task 1/3 completes")
	_assert(bool(t2.get("ok", false)) and not bool(t2.get("shift_finished", false)), "Task 2/3 completes")
	_assert(bool(t3.get("shift_finished", false)) and int(t3.get("salary", 0)) == 180, "Shift 1 awards ₱180 salary")
	_assert(WalletService.get_cash(profile) == 680, "Cash reflects ₱180 salary (₱500 + ₱180)")

	# Duplicate salary check same day
	var dup_shift := JobService.start_shift(profile, 1, 600)
	_assert(not bool(dup_shift.get("ok", false)), "Duplicate same-day shift blocked")

	# 6. Playable Job Loop #2 (Carinderia Server) + Career Promotion (3 shifts -> Experienced 1.25x)
	_assert(bool(JobService.apply_for_job(profile, "carinderia_server").get("ok", false)), "Carinderia Server hires")
	_assert(bool(JobService.start_shift(profile, 2, 600).get("ok", false)), "Carinderia shift starts Day 2")
	JobService.complete_current_task(profile, 2, "Day 2")
	JobService.complete_current_task(profile, 2, "Day 2")
	var c3 := JobService.complete_current_task(profile, 2, "Day 2")
	_assert(int(c3.get("salary", 0)) == 210, "Carinderia shift awards ₱210 salary")

	# Shift 3 on Day 3 promotes to Experienced
	JobService.start_shift(profile, 3, 600)
	JobService.complete_current_task(profile, 3, "Day 3")
	JobService.complete_current_task(profile, 3, "Day 3")
	var c4 := JobService.complete_current_task(profile, 3, "Day 3")
	_assert(str(c4.get("rank", "")) == "Experienced", "3 completed shifts promote to Experienced rank")

	# 7. Shopping Cart & Checkout Receipt
	var cart := ShoppingCart.new()
	cart.shop_name = "Aling Nena's Sari-Sari Store"
	cart.add_item("pandesal_pack", "Pandesal (4 pcs)", 15, "food", 2)
	cart.add_item("bottled_water", "Bottled Water", 20, "drink", 1)
	_assert(cart.get_total() == 50, "ShoppingCart total is ₱50")
	var receipt := cart.checkout(profile, "Day 3")
	_assert(bool(receipt.get("ok", false)) and int(receipt.get("total", 0)) == 50, "ShoppingCart checkout succeeds with receipt")
	_assert(InventoryService.get_total_count(profile) == 3, "Checked-out items delivered to inventory")

	# 8. Bills Payment
	var cash_before_bill := WalletService.get_cash(profile)
	_assert(BillsService.pay_bill(profile, "water", 3, "Day 3"), "Water bill ₱25 paid")
	_assert(WalletService.get_cash(profile) == cash_before_bill - 25, "Water bill deducted ₱25")

	# 9. Save & Reload Persistence (no duplicate transactions)
	var tx_count_before := WalletService.get_transactions(profile).size()
	_assert(SaveManager.save_profile(profile), "SaveManager saves Phase 4 state")
	var reloaded := SaveManager.load_profile()
	_assert(WalletService.get_cash(reloaded) == WalletService.get_cash(profile), "Cash persists across reload")
	_assert(WalletService.get_bank(reloaded) == WalletService.get_bank(profile), "Bank balance persists across reload")
	_assert(WalletService.get_transactions(reloaded).size() == tx_count_before, "Transaction count preserved without duplicates")
	_assert(JobService.is_shift_completed_today(reloaded, "sari_sari_assistant", 1), "Completed shift persists across reload")

	# 10. UI Integration in BarangayMaligaya
	var world_ps := load("res://scenes/world/neighborhood/barangay_maligaya.tscn") as PackedScene
	var world := world_ps.instantiate() as GameWorldController
	root.add_child(world)
	await process_frame
	var hud := world.get_node("GameHUD") as GameHUD
	hud.phone_requested.emit()
	await process_frame
	_assert(hud.finance_hub.visible, "Phone button opens FinanceHubPanel")
	world.queue_free()
	await process_frame

	SaveManager.delete_save()
	print("=== PHASE 4 TEST SUMMARY: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
