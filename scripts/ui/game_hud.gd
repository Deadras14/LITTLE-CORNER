class_name GameHUD
extends CanvasLayer
## Cozy mobile-first gameplay HUD with interaction prompt, virtual controls, and camera touch zone.

signal pause_requested
signal phone_requested
signal purchase_requested(item_id: String, item_name: String, price: int)
signal cart_checked_out(receipt: Dictionary)

var _player: PlayerController
var _profile_ref: PlayerProfileData
var _cart: ShoppingCart = ShoppingCart.new()
var _camera_touch_index: int = -1

@onready var player_name_label: Label = $SafeMargin/TopBar/PlayerBadge/PlayerNameLabel
@onready var time_label: Label = $SafeMargin/TopBar/TimeBadge/TimeLabel
@onready var phone_button: Button = $SafeMargin/TopBar/PhoneButton
@onready var pause_button: Button = $SafeMargin/TopBar/PauseButton
@onready var prompt_panel: PanelContainer = $SafeMargin/PromptPanel
@onready var prompt_label: Label = $SafeMargin/PromptPanel/PromptLabel
@onready var joystick: TouchJoystick = $SafeMargin/BottomBar/VirtualJoystick
@onready var interact_button: Button = $SafeMargin/BottomBar/RightButtons/InteractButton
@onready var jump_button: Button = $SafeMargin/BottomBar/RightButtons/JumpButton
@onready var run_button: Button = $SafeMargin/BottomBar/RightButtons/RunButton
@onready var camera_drag_zone: Control = $CameraDragZone
@onready var notice_panel: PanelContainer = $NoticePanel
@onready var notice_title: Label = $NoticePanel/VBox/NoticeTitle
@onready var notice_body: Label = $NoticePanel/VBox/NoticeBody
@onready var notice_close: Button = $NoticePanel/VBox/CloseNoticeButton
@onready var shop_panel: PanelContainer = $ShopPanel
@onready var shop_title: Label = $ShopPanel/VBox/ShopTitle
@onready var shop_items_box: VBoxContainer = $ShopPanel/VBox/ShopItems
@onready var shop_close: Button = $ShopPanel/VBox/CloseShopButton
@onready var dialogue_panel: DialoguePanel = $DialoguePanel
@onready var finance_hub: FinanceHubPanel = $FinanceHubPanel
@onready var toast_label: Label = $SafeMargin/ToastLabel


func _ready() -> void:
	_apply_styles()
	prompt_panel.visible = false
	interact_button.visible = false
	notice_panel.visible = false
	shop_panel.visible = false
	toast_label.visible = false

	phone_button.pressed.connect(func() -> void: phone_requested.emit())
	pause_button.pressed.connect(func() -> void: pause_requested.emit())
	jump_button.pressed.connect(_on_jump_pressed)
	interact_button.pressed.connect(_on_interact_pressed)
	run_button.toggled.connect(_on_run_toggled)
	notice_close.pressed.connect(func() -> void: notice_panel.visible = false)
	shop_close.pressed.connect(func() -> void: shop_panel.visible = false)
	joystick.direction_changed.connect(_on_joystick_changed)
	camera_drag_zone.gui_input.connect(_on_camera_zone_input)

	var gt := get_node_or_null("/root/GameTime")
	if gt != null:
		gt.minute_changed.connect(func(_d: int, _m: int) -> void: time_label.text = gt.get_formatted_time())
		time_label.text = gt.get_formatted_time()


func bind_player(player: PlayerController, profile: PlayerProfileData) -> void:
	_player = player
	_profile_ref = profile
	if profile != null:
		update_player_status(profile)
	if _player != null and _player.interaction_detector != null:
		if not _player.interaction_detector.active_interactable_changed.is_connected(_on_active_interactable_changed):
			_player.interaction_detector.active_interactable_changed.connect(_on_active_interactable_changed)
		_on_active_interactable_changed(_player.interaction_detector.get_active_interactable())


func update_player_name(new_name: String) -> void:
	player_name_label.text = new_name


func update_player_status(profile: PlayerProfileData) -> void:
	if profile == null:
		return
	player_name_label.text = "%s  |  ₱%d  |  Bag: %d" % [
		profile.player_name,
		profile.get_currency_php(),
		profile.get_inventory_count()
	]


func show_shop(catalog: ShopCatalogData) -> void:
	shop_title.text = catalog.shop_name
	_cart.clear()
	_cart.shop_name = catalog.shop_name
	for child in shop_items_box.get_children():
		child.queue_free()

	var checkout_btn := Button.new()
	checkout_btn.custom_minimum_size = Vector2(0, 46)
	checkout_btn.text = "Checkout (₱0)"

	for entry in catalog.items:
		var item_id := str(entry.get("id", ""))
		var item_name := str(entry.get("name", "Item"))
		var price := int(entry.get("price", 0))
		var cat := str(entry.get("category", "misc"))
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s (₱%d)" % [item_name, price]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
		var add_btn := Button.new()
		add_btn.text = "+ Add"
		add_btn.custom_minimum_size = Vector2(96, 44)
		add_btn.pressed.connect(func() -> void:
			_cart.add_item(item_id, item_name, price, cat, 1)
			checkout_btn.text = "Checkout (₱%d)" % _cart.get_total()
		)
		var quick_btn := Button.new()
		quick_btn.text = "Buy ₱%d" % price
		quick_btn.custom_minimum_size = Vector2(104, 44)
		quick_btn.pressed.connect(func() -> void: purchase_requested.emit(item_id, item_name, price))
		row.add_child(lbl)
		row.add_child(add_btn)
		row.add_child(quick_btn)
		shop_items_box.add_child(row)

	checkout_btn.pressed.connect(func() -> void:
		if _profile_ref == null:
			return
		var gt := get_node_or_null("/root/GameTime")
		var ts := str(gt.get_formatted_time()) if gt != null else "Day 1"
		var receipt := _cart.checkout(_profile_ref, ts)
		if bool(receipt.get("ok", false)):
			shop_panel.visible = false
			update_player_status(_profile_ref)
			cart_checked_out.emit(receipt)
			var lines_txt := ""
			for l in receipt.get("lines", []):
				lines_txt += "%dx %s (₱%d)\n" % [int(l["qty"]), str(l["name"]), int(l["price"]) * int(l["qty"])]
			show_notice("Receipt: " + str(receipt.get("shop_name", "")), "%s\nTotal Paid: ₱%d" % [lines_txt, int(receipt.get("total", 0))])
		else:
			show_toast(str(receipt.get("error", "Checkout failed.")))
	)
	shop_items_box.add_child(checkout_btn)
	shop_panel.visible = true


func show_notice(title: String, body: String) -> void:
	notice_title.text = title
	notice_body.text = body
	notice_panel.visible = true


func show_toast(message: String) -> void:
	toast_label.text = message
	toast_label.visible = true
	var tween := create_tween()
	tween.tween_interval(1.8)
	tween.tween_callback(func() -> void: toast_label.visible = false)


func _on_joystick_changed(dir: Vector2) -> void:
	if _player != null:
		_player.virtual_move_input = dir


func _on_jump_pressed() -> void:
	if _player != null:
		_player.request_jump()


func _on_interact_pressed() -> void:
	if _player != null:
		_player.request_interact()


func _on_run_toggled(pressed: bool) -> void:
	if _player != null:
		_player.virtual_sprint_active = pressed


func _on_active_interactable_changed(interactable: InteractableComponent) -> void:
	if interactable == null:
		prompt_panel.visible = false
		interact_button.visible = false
	else:
		prompt_label.text = "[E] " + interactable.get_display_prompt()
		prompt_panel.visible = true
		interact_button.visible = true


func _on_camera_zone_input(event: InputEvent) -> void:
	if _player == null or _player.camera_rig == null:
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _camera_touch_index == -1:
			_camera_touch_index = st.index
		elif not st.pressed and st.index == _camera_touch_index:
			_camera_touch_index = -1
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _camera_touch_index:
			_player.camera_rig.rotate_by_delta(sd.relative)


func _apply_styles() -> void:
	var badge := $SafeMargin/TopBar/PlayerBadge as PanelContainer
	badge.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_BORDER_WOOD, UITokens.RADIUS_MD))
	var t_badge := $SafeMargin/TopBar/TimeBadge as PanelContainer
	t_badge.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_BORDER_WOOD, UITokens.RADIUS_MD))
	time_label.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	prompt_panel.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_PRIMARY_MANGO, UITokens.COLOR_BG_CREAM, UITokens.RADIUS_LG))
	notice_panel.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_PRIMARY_MANGO, UITokens.RADIUS_LG))
	shop_panel.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_SECONDARY_TEAL, UITokens.RADIUS_LG))
	shop_title.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	player_name_label.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	prompt_label.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	notice_title.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	notice_body.add_theme_color_override("font_color", UITokens.COLOR_TEXT_MUTED)
