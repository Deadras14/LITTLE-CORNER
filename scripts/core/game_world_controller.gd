class_name GameWorldController
extends Node3D
## Coordinates Player, SaveManager, HUD, PauseMenu, Graphics Presets, and DoorPortals.

@export var default_spawn_position: Vector3 = Vector3(0.0, 0.0, 5.5)
@export var is_interior: bool = false

var _profile: PlayerProfileData
var _sfx_player: AudioStreamPlayer

@onready var player: PlayerController = $Player
@onready var hud: GameHUD = $GameHUD
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var sun_light: DirectionalLight3D = get_node_or_null("DirectionalLight3D") as DirectionalLight3D


func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "WorldSFXPlayer"
	add_child(_sfx_player)

	_profile = SaveManager.load_profile()
	WalletService.ensure_initialized(_profile)
	var gt := get_node_or_null("/root/GameTime")
	var time_var: Variant = _profile.future_data.get("world_time", {})
	if gt != null and time_var is Dictionary and not (time_var as Dictionary).is_empty():
		gt.from_dict(time_var as Dictionary)
	BillsService.ensure_bills(_profile, int(gt.day) if gt != null else 1)

	var current_scene := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""

	# 1. Check pending_spawn_tag from a DoorPortal transition first
	var spawned_by_tag := false
	if not _profile.pending_spawn_tag.is_empty():
		var marker := _find_spawn_marker(_profile.pending_spawn_tag)
		if marker != null:
			player.global_position = marker.global_position
			player.rotation.y = marker.rotation.y
			spawned_by_tag = true
		_profile.pending_spawn_tag = ""

	# 2. Otherwise restore saved position if returning to the same saved scene
	if not spawned_by_tag:
		if not current_scene.is_empty() and _profile.scene_path == current_scene:
			player.global_position = _profile.player_position
			player.rotation.y = _profile.player_rotation_y
		else:
			player.global_position = default_spawn_position

	player.apply_profile(_profile)
	_apply_graphics_and_audio(_profile)

	if hud != null:
		hud.bind_player(player, _profile)
		hud.pause_requested.connect(_open_pause_menu)
		hud.phone_requested.connect(_on_phone_requested)
		hud.purchase_requested.connect(_on_purchase_requested)
		hud.cart_checked_out.connect(func(_r: Dictionary) -> void: _play_sfx("res://assets/audio/sfx/ui/Audio/click1.ogg"))
		if hud.dialogue_panel != null:
			hud.dialogue_panel.gift_given.connect(_on_gift_given)
		if hud.finance_hub != null:
			hud.finance_hub.state_changed.connect(func() -> void: hud.update_player_status(_profile))

	if pause_menu != null:
		pause_menu.resume_requested.connect(_close_pause_menu)
		pause_menu.save_requested.connect(_on_save_requested)
		pause_menu.load_requested.connect(_on_load_requested)
		pause_menu.settings_changed.connect(_on_settings_changed)

	# Wire DayCycleFoundation to centralized GameTime
	var day_cycle := get_node_or_null("DayCycleFoundation") as DayCycleFoundation
	if day_cycle != null and gt != null:
		gt.hour_changed.connect(func(_d: int, h: int) -> void: _sync_day_lighting(day_cycle, h))
		_sync_day_lighting(day_cycle, gt.get_hour())

	# Wire CommunityEventManager announcements
	var comm_mgr := get_node_or_null("CommunityEventManager") as CommunityEventManager
	if comm_mgr != null and hud != null:
		comm_mgr.event_announced.connect(func(title: String, _desc: String) -> void: hud.show_toast(title))

	# Wire all DoorPortals, NoticeInteractables, ShopCounters, and NPCs
	for portal in find_children("*", "DoorPortal", true, false):
		(portal as DoorPortal).portal_activated.connect(_on_portal_activated)
	for notice in find_children("*", "NoticeInteractable", true, false):
		(notice as NoticeInteractable).message_requested.connect(_on_notice_requested)
	for shop in find_children("*", "ShopCounterInteractable", true, false):
		(shop as ShopCounterInteractable).shop_opened.connect(_on_shop_opened)
	for npc in find_children("*", "NPCController", true, false):
		var n := npc as NPCController
		n.dialogue_requested.connect(_on_notice_requested)
		n.npc_interacted.connect(_on_npc_interacted)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if pause_menu != null and pause_menu.visible:
			_close_pause_menu()
		else:
			_open_pause_menu()


func _open_pause_menu() -> void:
	player.movement_locked = true
	var gt := get_node_or_null("/root/GameTime")
	if gt != null:
		gt.is_paused = true
	if pause_menu != null:
		pause_menu.open_menu(_profile)


func _close_pause_menu() -> void:
	if pause_menu != null:
		pause_menu.close_menu()
	var gt := get_node_or_null("/root/GameTime")
	if gt != null:
		gt.is_paused = false
	player.movement_locked = false


func _on_settings_changed(updated: PlayerProfileData) -> void:
	_profile = updated
	player.apply_profile(_profile)
	_apply_graphics_and_audio(_profile)
	if hud != null:
		hud.update_player_name(_profile.player_name)


func _on_save_requested() -> void:
	_sync_player_transform()
	if SaveManager.save_profile(_profile):
		if hud != null:
			hud.show_toast("Game Saved!")


func _on_load_requested() -> void:
	_profile = SaveManager.load_profile()
	WalletService.ensure_initialized(_profile)
	var gt := get_node_or_null("/root/GameTime")
	var time_var: Variant = _profile.future_data.get("world_time", {})
	if gt != null and time_var is Dictionary and not (time_var as Dictionary).is_empty():
		gt.from_dict(time_var as Dictionary)
	BillsService.ensure_bills(_profile, int(gt.day) if gt != null else 1)

	var current_scene := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	if not _profile.scene_path.is_empty() and _profile.scene_path != current_scene and ResourceLoader.exists(_profile.scene_path):
		_close_pause_menu()
		get_tree().change_scene_to_file(_profile.scene_path)
		return
	player.global_position = _profile.player_position
	player.rotation.y = _profile.player_rotation_y
	player.apply_profile(_profile)
	_apply_graphics_and_audio(_profile)
	if hud != null:
		hud.update_player_name(_profile.player_name)
		hud.show_toast("Save Loaded!")
	_close_pause_menu()


func _on_portal_activated(target_scene: String, spawn_tag: String) -> void:
	if not ResourceLoader.exists(target_scene):
		return
	_play_sfx("res://assets/audio/sfx/rpg/Audio/doorOpen_1.ogg")
	_sync_player_transform()
	_profile.scene_path = target_scene
	_profile.pending_spawn_tag = spawn_tag
	SaveManager.save_profile(_profile)
	get_tree().change_scene_to_file(target_scene)


func _on_shop_opened(_shop_name: String, catalog_path: String) -> void:
	var catalog := ShopCatalogData.load_from_json(catalog_path)
	if hud != null:
		hud.show_shop(catalog)


func _on_purchase_requested(item_id: String, item_name: String, price: int) -> void:
	if _profile.spend_currency_php(price):
		_profile.add_inventory_item(item_id, item_name)
		_play_sfx("res://assets/audio/sfx/ui/Audio/click1.ogg")
		if hud != null:
			hud.update_player_status(_profile)
			hud.show_toast("Bought %s (-₱%d)" % [item_name, price])
	else:
		if hud != null:
			hud.show_toast("Not enough ₱!")


func _find_spawn_marker(tag: String) -> Marker3D:
	for m in find_children(tag, "Marker3D", true, false):
		return m as Marker3D
	return null


func _play_sfx(path: String) -> void:
	if _sfx_player == null or not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream != null:
		_sfx_player.stream = stream
		_sfx_player.play()


func _on_notice_requested(title: String, body: String) -> void:
	if hud != null:
		hud.show_notice(title, body)


func _sync_player_transform() -> void:
	if player != null:
		_profile.player_position = player.global_position
		_profile.player_rotation_y = player.rotation.y
	if get_tree().current_scene != null and not get_tree().current_scene.scene_file_path.is_empty():
		_profile.scene_path = get_tree().current_scene.scene_file_path
	var gt := get_node_or_null("/root/GameTime")
	if gt != null:
		_profile.future_data["world_time"] = gt.to_dict()


func _on_phone_requested() -> void:
	if hud != null and hud.finance_hub != null:
		hud.finance_hub.open_hub(_profile, "wallet")


func _on_npc_interacted(npc: NPCController) -> void:
	if hud != null and hud.dialogue_panel != null:
		hud.dialogue_panel.open_for_npc(npc, _profile)


func _on_gift_given(_npc_id: String, item_name: String, _new_points: int) -> void:
	_play_sfx("res://assets/audio/sfx/ui/Audio/click1.ogg")
	if hud != null:
		hud.update_player_status(_profile)
		hud.show_toast("Gave %s!" % item_name)


func _sync_day_lighting(day_cycle: DayCycleFoundation, hour: int) -> void:
	if hour >= 6 and hour < 12:
		day_cycle.apply_preset(DayCycleFoundation.TimePreset.MORNING)
	elif hour >= 12 and hour < 17:
		day_cycle.apply_preset(DayCycleFoundation.TimePreset.AFTERNOON)
	elif hour >= 17 and hour < 19:
		day_cycle.apply_preset(DayCycleFoundation.TimePreset.GOLDEN_HOUR)
	else:
		day_cycle.apply_preset(DayCycleFoundation.TimePreset.EVENING)


func _apply_graphics_and_audio(profile: PlayerProfileData) -> void:
	var vp := get_viewport()
	if vp != null:
		match profile.graphics_quality:
			0: # Low (Budget Android)
				vp.scaling_3d_scale = 0.75
				vp.msaa_3d = Viewport.MSAA_DISABLED
			1: # Medium (Default Android)
				vp.scaling_3d_scale = 0.90
				vp.msaa_3d = Viewport.MSAA_2X
			2: # High
				vp.scaling_3d_scale = 1.0
				vp.msaa_3d = Viewport.MSAA_4X

	if sun_light != null:
		sun_light.shadow_enabled = profile.graphics_quality > 0

	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(0.001, profile.master_volume)))
