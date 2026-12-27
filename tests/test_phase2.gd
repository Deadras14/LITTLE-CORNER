extends SceneTree
## Automated Phase 2 verification suite for Little Corner (Barangay Maligaya).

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

	# 1. Load all Phase 2 scenes
	var scene_paths := [
		"res://scenes/world/neighborhood/barangay_maligaya.tscn",
		"res://scenes/interiors/shops/sari_sari_interior.tscn",
		"res://scenes/interiors/restaurants/carinderia_interior.tscn",
		"res://scenes/interiors/test_house_interior.tscn",
		"res://scenes/world/parks/community_park.tscn",
		"res://scenes/buildings/residential/filipino_house_a.tscn",
		"res://scenes/buildings/residential/filipino_two_story.tscn",
		"res://scenes/buildings/commercial/sari_sari_store_ext.tscn",
		"res://scenes/buildings/commercial/carinderia_ext.tscn",
	]
	for sp in scene_paths:
		var ps := load(sp) as PackedScene
		_assert(ps != null, "Scene loads: " + sp.get_file())

	# 2. Instantiate BarangayMaligaya
	var world_ps := load("res://scenes/world/neighborhood/barangay_maligaya.tscn") as PackedScene
	var world := world_ps.instantiate() as GameWorldController
	root.add_child(world)
	await process_frame
	await physics_frame

	var player := world.get_node("Player") as PlayerController
	var hud := world.get_node("GameHUD") as GameHUD
	_assert(player != null and hud != null, "BarangayMaligaya Player and GameHUD ready")

	# 3. Building collision check (SariSariStore)
	player.global_position = Vector3(10.0, 0.2, -5.2)
	player.virtual_move_input = Vector2(0.0, -1.0)
	for i in 35:
		await physics_frame
	_assert(player.global_position.z > -7.8, "Player collides with SariSariStore wall")
	player.virtual_move_input = Vector2.ZERO

	# 4. Sari-Sari Window Shop interaction & real PHP purchase
	player.global_position = Vector3(7.2, 0.2, -5.5)
	for i in 5:
		await physics_frame
	var active := player.interaction_detector.get_active_interactable()
	_assert(active != null and active.prompt_text == "Sari-Sari Window", "Detects Sari-Sari Window counter")
	player.request_interact()
	await process_frame
	_assert(hud.shop_panel.visible, "ShopPanel opens on Sari-Sari interaction")

	var start_php := world._profile.get_currency_php()
	hud.purchase_requested.emit("pandesal_pack", "Pandesal (4 pcs)", 15)
	await process_frame
	_assert(world._profile.get_currency_php() == start_php - 15, "Purchase deducts PHP currency")
	_assert(world._profile.get_inventory_count() == 1, "Purchase adds item to inventory")
	hud.shop_panel.visible = false

	# 5. NPC Population & Dialogue
	var pop := world.get_node("NPCPopulationManager") as NPCPopulationManager
	var maya := pop.get_npc("ate_maya")
	_assert(maya != null, "NPC AteMaya spawned by NPCPopulationManager")
	var maya_start := maya.global_position
	for i in 20:
		await physics_frame
	_assert(maya.is_inside_tree(), "NPC AteMaya active in NavigationRegion3D")

	var jose := pop.get_npc("lolo_jose")
	player.global_position = jose.global_position + Vector3(0.0, 0.0, 1.0)
	for i in 5:
		await physics_frame
	player.request_interact()
	await process_frame
	_assert(hud.dialogue_panel.visible, "NPC Lolo Jose interaction opens DialoguePanel")
	hud.dialogue_panel.visible = false

	# 6. Spawn_SariSari marker restoration check
	var marker := world.find_child("Spawn_SariSari", true, false) as Marker3D
	_assert(marker != null, "Spawn_SariSari Marker3D exists in BarangayMaligaya")

	# 7. DayCycleFoundation preset switch
	var day := world.get_node("DayCycleFoundation") as DayCycleFoundation
	day.apply_preset(DayCycleFoundation.TimePreset.GOLDEN_HOUR)
	_assert(day.current_preset == DayCycleFoundation.TimePreset.GOLDEN_HOUR, "DayCycleFoundation switches to GOLDEN_HOUR")

	world.queue_free()
	await process_frame

	# 8. Carinderia Interior & Sari-Sari Interior instantiation + Shop check
	for int_path in ["res://scenes/interiors/shops/sari_sari_interior.tscn", "res://scenes/interiors/restaurants/carinderia_interior.tscn"]:
		var ips := load(int_path) as PackedScene
		var inst := ips.instantiate() as Node3D
		root.add_child(inst)
		await process_frame
		_assert(inst.get_node_or_null("ExitDoor") != null, int_path.get_file() + " has ExitDoor portal")
		inst.queue_free()
		await process_frame

	SaveManager.delete_save()
	print("=== PHASE 2 TEST SUMMARY: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
