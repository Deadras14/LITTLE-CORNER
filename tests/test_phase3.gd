extends SceneTree
## Automated Phase 3 verification suite for Little Corner (Living NPCs & Daily Life).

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
	var game_time := root.get_node_or_null("GameTime")
	_assert(game_time != null, "GameTime autoload is active")
	game_time.set_time(1, 480) # 08:00 AM
	_assert(game_time.get_formatted_time() == "Day 1  08:00 AM", "GameTime formats 08:00 AM")

	var world_ps := load("res://scenes/world/neighborhood/barangay_maligaya.tscn") as PackedScene
	var world := world_ps.instantiate() as GameWorldController
	root.add_child(world)
	await process_frame
	await physics_frame

	var pop := world.get_node("NPCPopulationManager") as NPCPopulationManager
	var all_npcs := pop.get_all_npcs()
	_assert(all_npcs.size() == 6, "NPCPopulationManager spawns 6 unique NPCs")

	var nena := pop.get_npc("aling_nena")
	var maya := pop.get_npc("ate_maya")
	var tomas := pop.get_npc("kuya_tomas")
	var miguel := pop.get_npc("miguel")
	_assert(nena != null and maya != null and tomas != null and miguel != null, "All key NPCs present")

	# 1. Morning work schedule check (08:00 -> Aling Nena at SariSariExt)
	_assert(nena.current_destination_name == "Loc_SariSariExt", "Aling Nena scheduled at Sari-Sari Store at 08:00")

	# 2. Lunchtime schedule transition (12:00 -> Carinderia)
	game_time.set_time(1, 720)
	await process_frame
	_assert(nena.current_destination_name == "Loc_CarinderiaExt", "Aling Nena transitions to Carinderia at 12:00")
	_assert(maya.current_destination_name == "Loc_CarinderiaExt", "Ate Maya transitions to Carinderia at 12:00")

	# 3. Community Event at 17:00 (Barangay Tambayan & Basketball Hour)
	var comm := world.get_node("CommunityEventManager") as CommunityEventManager
	game_time.set_time(1, 1020) # 17:00
	await process_frame
	_assert(comm.is_event_active, "CommunityEventManager activates at 17:00")
	_assert(tomas.current_destination_name == "Loc_BasketballCourt", "Kuya Tomas gathers at Basketball Court")
	_assert(miguel.current_destination_name == "Loc_BasketballCourt", "Miguel gathers at Basketball Court")

	# 4. Nighttime go-home -> SLEEPING state (22:00) & Morning wake-up (08:00 Day 2)
	game_time.set_time(1, 1320)
	await process_frame
	_assert(maya.current_destination_name == "Loc_NeighborTwoStory", "Ate Maya heads home at 22:00")
	maya.global_position = maya._get_slotted_location_pos("Loc_NeighborTwoStory")
	for i in 5:
		await physics_frame
	_assert(not maya.visible and maya.current_activity == NPCController.ActivityState.SLEEPING, "Ate Maya sleeps indoors upon arriving home")
	game_time.set_time(2, 480)
	await process_frame
	_assert(maya.visible, "Ate Maya wakes up on Day 2 08:00")

	# 5. Dialogue, relationship progression, daily cap, and gift giving
	var player := world.get_node("Player") as PlayerController
	var hud := world.get_node("GameHUD") as GameHUD
	world._profile.add_inventory_item("pandesal_pack", "Pandesal (4 pcs)")

	player.global_position = nena.global_position + Vector3(0.0, 0.0, 1.0)
	for i in 5:
		await physics_frame
	player.request_interact()
	await process_frame
	_assert(hud.dialogue_panel.visible, "Interacting with Aling Nena opens DialoguePanel")
	_assert(NPCRelationshipManager.get_points(world._profile, "aling_nena") == 5, "First talk awards +5 relationship points")

	# Talk again same day -> should not farm points
	hud.dialogue_panel.open_for_npc(nena, world._profile)
	_assert(NPCRelationshipManager.get_points(world._profile, "aling_nena") == 5, "Same-day repeat talk does not exploit points")

	# Give gift -> +15 points -> 20 points (Acquaintance)
	hud.dialogue_panel.gift_btn.pressed.emit()
	await process_frame
	var pts := NPCRelationshipManager.get_points(world._profile, "aling_nena")
	_assert(pts == 20 and NPCRelationshipManager.get_tier_label(pts) == "Acquaintance", "Gift advances relationship to Acquaintance (20/100)")

	# 6. Persistence of NPC relationship & GameTime
	world._sync_player_transform()
	_assert(SaveManager.save_profile(world._profile), "Profile with NPC relationships & GameTime saves")
	var reloaded := SaveManager.load_profile()
	_assert(NPCRelationshipManager.get_points(reloaded, "aling_nena") == 20, "NPC relationship persists after reload")
	_assert(int(reloaded.future_data.get("world_time", {}).get("day", 1)) == 2, "GameTime day persists after reload")

	world.queue_free()
	await process_frame
	SaveManager.delete_save()
	print("=== PHASE 3 TEST SUMMARY: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
