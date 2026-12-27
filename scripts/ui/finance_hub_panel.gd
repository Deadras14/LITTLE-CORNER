class_name FinanceHubPanel
extends PanelContainer
## Mobile-friendly 5-tab Finance, Bank, Jobs, Bills, and Bag hub.

signal state_changed
signal closed

var _profile: PlayerProfileData
var _current_tab: String = "wallet"

@onready var summary_label: Label = $VBox/SummaryLabel
@onready var content_box: VBoxContainer = $VBox/Scroll/ContentBox
@onready var wallet_tab_btn: Button = $VBox/Tabs/WalletTab
@onready var bank_tab_btn: Button = $VBox/Tabs/BankTab
@onready var jobs_tab_btn: Button = $VBox/Tabs/JobsTab
@onready var bills_tab_btn: Button = $VBox/Tabs/BillsTab
@onready var bag_tab_btn: Button = $VBox/Tabs/BagTab
@onready var close_btn: Button = $VBox/CloseButton


func _ready() -> void:
	visible = false
	add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_SECONDARY_TEAL, UITokens.RADIUS_LG))
	summary_label.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)

	wallet_tab_btn.pressed.connect(func() -> void: _switch_tab("wallet"))
	bank_tab_btn.pressed.connect(func() -> void: _switch_tab("bank"))
	jobs_tab_btn.pressed.connect(func() -> void: _switch_tab("jobs"))
	bills_tab_btn.pressed.connect(func() -> void: _switch_tab("bills"))
	bag_tab_btn.pressed.connect(func() -> void: _switch_tab("bag"))
	close_btn.pressed.connect(func() -> void:
		visible = false
		closed.emit()
	)


func open_hub(profile: PlayerProfileData, tab: String = "wallet") -> void:
	_profile = profile
	_current_tab = tab
	_refresh()
	visible = true


func _switch_tab(tab: String) -> void:
	_current_tab = tab
	_refresh()


func _refresh() -> void:
	if _profile == null:
		return
	var cash := WalletService.get_cash(_profile)
	var bank := WalletService.get_bank(_profile)
	var rank := JobService.get_career_rank(_profile)
	summary_label.text = "Cash: ₱%d   |   Bank: ₱%d   |   Rank: %s" % [cash, bank, str(rank.get("name", "Entry-Level"))]

	for child in content_box.get_children():
		child.queue_free()

	match _current_tab:
		"wallet": _build_wallet_tab()
		"bank": _build_bank_tab()
		"jobs": _build_jobs_tab()
		"bills": _build_bills_tab()
		"bag": _build_bag_tab()


func _build_wallet_tab() -> void:
	_add_header("Recent Transactions")
	var txs := WalletService.get_transactions(_profile)
	if txs.is_empty():
		_add_label("No transactions yet.")
		return
	for i in mini(12, txs.size()):
		var tx := txs[i]
		var sign_str := "+" if str(tx.get("type", "")) in ["income", "withdraw"] else "-"
		_add_label("%s₱%d  •  %s (%s)" % [sign_str, int(tx.get("amount", 0)), str(tx.get("description", "")), str(tx.get("timestamp", ""))])


func _build_bank_tab() -> void:
	_add_header("Barangay Community Bank (Offline)")
	_add_label("Deposit cash for safekeeping or withdraw anytime.")
	_add_action_row("Deposit Cash:", [
		{"label": "Deposit ₱100", "cb": func() -> void: _deposit(100)},
		{"label": "Deposit ₱250", "cb": func() -> void: _deposit(250)},
	])
	_add_action_row("Withdraw Cash:", [
		{"label": "Withdraw ₱100", "cb": func() -> void: _withdraw(100)},
		{"label": "Withdraw ₱250", "cb": func() -> void: _withdraw(250)},
	])


func _deposit(amt: int) -> void:
	if WalletService.deposit_to_bank(_profile, amt, _now_str()):
		_on_mutated()


func _withdraw(amt: int) -> void:
	if WalletService.withdraw_from_bank(_profile, amt, _now_str()):
		_on_mutated()


func _build_jobs_tab() -> void:
	var emp := JobService.get_employment(_profile)
	var active_id := str(emp.get("active_job_id", ""))
	var shift := JobService.get_active_shift(_profile)

	if not active_id.is_empty():
		var job := JobService.get_job_by_id(active_id)
		_add_header("Current Job: %s (Shifts: %d)" % [str(job.get("title", "")), int(emp.get("shifts_completed", 0))])
		if shift.is_empty():
			var start_btn := Button.new()
			start_btn.text = "Start Shift Today (₱%d base)" % int(job.get("base_salary", 0))
			start_btn.custom_minimum_size = Vector2(0, 48)
			start_btn.pressed.connect(func() -> void:
				var res := JobService.start_shift(_profile, _cur_day(), _cur_min())
				if not bool(res.get("ok", false)):
					summary_label.text = str(res.get("message", "Cannot start shift."))
				else:
					_on_mutated()
			)
			content_box.add_child(start_btn)
		else:
			var tasks: Array = shift.get("tasks", [])
			var idx := int(shift.get("current_task_idx", 0))
			if idx < tasks.size():
				var t := tasks[idx] as Dictionary
				_add_label("Task %d/%d: %s" % [idx + 1, tasks.size(), str(t.get("label", ""))])
				var do_btn := Button.new()
				do_btn.text = "Complete Task"
				do_btn.custom_minimum_size = Vector2(0, 48)
				do_btn.pressed.connect(func() -> void:
					var res := JobService.complete_current_task(_profile, _cur_day(), _now_str())
					_on_mutated()
					if bool(res.get("shift_finished", false)):
						summary_label.text = "Shift Complete! +₱%d (%s)" % [int(res.get("salary", 0)), str(res.get("rank", ""))]
				)
				content_box.add_child(do_btn)

	_add_header("Neighborhood Job Board")
	for j in JobService.get_all_jobs():
		var jid := str(j.get("id", ""))
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s (%s) • ₱%d" % [str(j.get("title", "")), str(j.get("employer", "")), int(j.get("base_salary", 0))]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(110, 44)
		btn.text = "Hired" if jid == active_id else "Apply"
		btn.disabled = (jid == active_id)
		btn.pressed.connect(func() -> void:
			var res := JobService.apply_for_job(_profile, jid)
			_on_mutated()
			summary_label.text = str(res.get("message", ""))
		)
		row.add_child(lbl)
		row.add_child(btn)
		content_box.add_child(row)


func _build_bills_tab() -> void:
	_add_header("Household Bills & Utilities")
	for b in BillsService.get_bills(_profile, _cur_day()):
		var bid := str(b.get("id", ""))
		var amt := int(b.get("amount", 0))
		var due := int(b.get("due_day", 1))
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s • ₱%d (Due Day %d)" % [str(b.get("name", "")), amt, due]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(110, 44)
		btn.text = "Pay ₱%d" % amt
		btn.pressed.connect(func() -> void:
			if BillsService.pay_bill(_profile, bid, _cur_day(), _now_str()):
				_on_mutated()
			else:
				summary_label.text = "Insufficient cash to pay ₱%d!" % amt
		)
		row.add_child(lbl)
		row.add_child(btn)
		content_box.add_child(row)


func _build_bag_tab() -> void:
	_add_header("Inventory Bag")
	var items := InventoryService.get_items(_profile)
	if items.is_empty():
		_add_label("Your bag is empty. Visit Aling Nena's Sari-Sari Store or Kuya Ben's Carinderia!")
		return
	for item in items:
		_add_label("%dx  %s  [%s]" % [int(item.get("qty", 0)), str(item.get("name", "")), str(item.get("category", "misc")).capitalize()])


func _add_header(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", UITokens.COLOR_SECONDARY_TEAL)
	content_box.add_child(lbl)


func _add_label(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	content_box.add_child(lbl)


func _add_action_row(title: String, buttons: Array) -> void:
	var row := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = title
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	row.add_child(lbl)
	for b in buttons:
		var btn := Button.new()
		btn.text = str(b["label"])
		btn.custom_minimum_size = Vector2(130, 44)
		btn.pressed.connect(b["cb"] as Callable)
		row.add_child(btn)
	content_box.add_child(row)


func _on_mutated() -> void:
	_refresh()
	state_changed.emit()


func _cur_day() -> int:
	var gt := get_node_or_null("/root/GameTime")
	return int(gt.day) if gt != null else 1


func _cur_min() -> int:
	var gt := get_node_or_null("/root/GameTime")
	return int(gt.minute_of_day) if gt != null else 480


func _now_str() -> String:
	var gt := get_node_or_null("/root/GameTime")
	return str(gt.get_formatted_time()) if gt != null else "Day 1"
