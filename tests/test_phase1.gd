extends SceneTree
## Automated Phase 1 verification suite for Little Corner.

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
	# 1. SaveManager tests (save, load, position persistence, invalid JSON fallback)
	var test_save_path := "user://test_phase1_save.json"
	SaveManager.delete_save(test_save_path)
	var def_profile := SaveManager.load_profile(test_save_path)
	_assert(def_profile.player_name == "Juan", "Missing save returns default player_name")

	var custom := PlayerProfileData.new()
	custom.player_name = "Maria"
	custom.body_type = "female"
	custom.hairstyle_id = "long"
	custom.skin_tone_id = "dark"
	custom.player_position = Vector3(4.5, 0.2, -3.2)
	custom.player_rotation_y = 1.25
	_assert(SaveManager.save_profile(custom, test_save_path), "SaveManager.save_profile succeeds")

	var loaded := SaveManager.load_profile(test_save_path)
	_assert(loaded.player_name == "Maria" and loaded.body_type == "female", "Loaded customization matches saved")
	_assert(loaded.player_position.is_equal_approx(Vector3(4.5, 0.2, -3.2)), "Loaded player_position persists")

	var bad_f := FileAccess.open(test_save_path, FileAccess.WRITE)
	bad_f.store_string("{corrupted_json")
	bad_f.close()
	var fallback := SaveManager.load_profile(test_save_path)
	_assert(fallback.player_name == "Juan", "Corrupted JSON gracefully falls back to defaults")
	SaveManager.delete_save(test_save_path)

	# 2. Load NeighborhoodCorner scene & interior scene
	var world_scene := load("res://scenes/world/neighborhood_corner.tscn") as PackedScene
	_assert(world_scene != null, "neighborhood_corner.tscn loads")
	var interior_scene := load("res://scenes/interiors/test_house_interior.tscn") as PackedScene
	_assert(interior_scene != null, "test_house_interior.tscn loads")

	var world := world_scene.instantiate() as Node3D
	root.add_child(world)
	await process_frame
	await physics_frame

	var player := world.get_node_or_null("Player") as PlayerController
	_assert(player != null, "Player node instantiated in neighborhood")
	_assert(player.visual != null and player.camera_rig != null and player.interaction_detector != null, "Player subsystems present")

	# 3. Idle animation check
	_assert(player.visual.get_current_animation() == "Idle", "Initial animation is Idle")

	# 4. Customization switch (female + long hair + dark skin)
	player.apply_profile(custom)
	await process_frame
	_assert(player.visual.get_current_animation() == "Idle", "Customization rebuild preserves Idle animation")

	# 5. Movement & Walk animation via virtual joystick
	var start_pos := player.global_position
	player.virtual_move_input = Vector2(0.0, -1.0)
	for i in 15:
		await physics_frame
	_assert(player.global_position.distance_to(start_pos) > 0.2, "Virtual joystick moves player")
	_assert(player.visual.get_current_animation() == "Walk", "Walking plays Walk animation")

	# 6. Sprint / Run animation
	player.virtual_sprint_active = true
	for i in 15:
		await physics_frame
	_assert(player.visual.get_current_animation() == "Jog_Fwd", "Sprinting plays Jog_Fwd animation")
	player.virtual_sprint_active = false
	player.virtual_move_input = Vector2.ZERO

	# 7. Jump & Gravity
	player.request_jump()
	await physics_frame
	await physics_frame
	_assert(player.velocity.y > 0.5, "Jump applies positive vertical velocity")
	_assert(player.visual.get_current_animation() in ["Jump_Start", "Jump"], "Jumping plays Jump_Start/Jump")
	for i in 85:
		await physics_frame
	_assert(player.is_on_floor(), "Gravity returns player to floor")

	# 8. Camera follow & orbit
	var cam_before := player.camera_rig.get_yaw_radians()
	player.camera_rig.rotate_by_delta(Vector2(40.0, 0.0))
	_assert(not is_equal_approx(cam_before, player.camera_rig.get_yaw_radians()), "Camera orbit rotates yaw")

	# 9. Interaction detection & trigger near BarangayNoticeboard
	var board := world.get_node("BarangayNoticeboard") as NoticeInteractable
	player.global_position = board.global_position + Vector3(0.0, 0.1, 1.0)
	for i in 5:
		await physics_frame
	var active := player.interaction_detector.get_active_interactable()
	_assert(active != null and active.prompt_text == "Barangay Noticeboard", "InteractionDetector detects BarangayNoticeboard")
	player.request_interact()
	await process_frame
	var hud := world.get_node("GameHUD") as GameHUD
	_assert(hud.notice_panel.visible, "Test interaction opens NoticePanel on HUD")

	# 10. Wall collision test (push toward KuyasHouse center)
	player.global_position = Vector3(-9.0, 0.2, -4.5)
	player.virtual_move_input = Vector2(0.0, -1.0)
	for i in 40:
		await physics_frame
	_assert(player.global_position.z > -7.0, "Player collides with KuyasHouse and does not pass through wall")

	world.queue_free()
	await process_frame
	print("=== PHASE 1 TEST SUMMARY: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
