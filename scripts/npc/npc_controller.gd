class_name NPCController
extends CharacterBody3D
## Reusable NPC controller with schedule-driven activity state machine,
## NavigationAgent3D pathing, stuck recovery, and distance-based Android throttling.

signal dialogue_requested(npc_name: String, greeting: String)
signal npc_interacted(npc: NPCController)

enum BehaviorMode { PATROL_WAYPOINTS, STATIONED_VENDOR, SCHEDULED_RESIDENT }
enum ActivityState { IDLE, WALKING, TALKING, WORKING, SHOPPING, SITTING, EATING, RELAXING, SLEEPING }

@export var npc_id: String = ""
@export var npc_name: String = "Aling Nena"
@export var npc_role: String = "Shopkeeper"
@export var personality: String = "warm"
@export_multiline var greeting_text: String = "Magandang araw! Welcome to Little Corner."
@export var behavior_mode: BehaviorMode = BehaviorMode.PATROL_WAYPOINTS
@export var walk_speed: float = 1.9
@export var pause_duration: float = 3.0
@export var waypoint_paths: Array[NodePath] = []

@export_group("Appearance")
@export_enum("male", "female") var body_type: String = "female"
@export var hairstyle_id: String = "buns"
@export var hair_color: Color = Color("#241C18")
@export_enum("light", "dark") var skin_tone_id: String = "light"

@onready var visual: CharacterVisual = $CharacterVisual
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var interactable: InteractableComponent = $InteractableComponent
@onready var body_collider: CollisionShape3D = $CollisionShape3D

var current_activity: ActivityState = ActivityState.IDLE
var current_destination_name: String = ""
var _target_activity: ActivityState = ActivityState.IDLE
var _definition: NPCDefinition
var _location_registry: Dictionary = {}
var _waypoints: Array[Marker3D] = []
var _wp_idx: int = 0
var _pause_timer: float = 0.0
var _talking_timer: float = 0.0
var _gravity: float = 9.8

# Stuck recovery & Android distance throttling
var _stuck_timer: float = 0.0
var _last_progress_pos: Vector3 = Vector3.ZERO
var _distant_accum: float = 0.0
var _player_ref: Node3D = null


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 0.25
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	_last_progress_pos = global_position

	_apply_appearance()

	if interactable != null:
		interactable.prompt_text = "%s (%s)" % [npc_name, npc_role]
		interactable.action_verb = "Talk"
		interactable.interacted.connect(_on_interacted)

	for wp_path in waypoint_paths:
		var node := get_node_or_null(wp_path) as Marker3D
		if node != null:
			_waypoints.append(node)

	if behavior_mode == BehaviorMode.PATROL_WAYPOINTS and not _waypoints.is_empty():
		call_deferred("_advance_to_waypoint", 0)


func apply_definition(def: NPCDefinition, location_registry: Dictionary, player_ref: Node3D = null) -> void:
	_definition = def
	_location_registry = location_registry
	_player_ref = player_ref
	behavior_mode = BehaviorMode.SCHEDULED_RESIDENT

	npc_id = def.id
	npc_name = def.display_name
	npc_role = def.occupation
	personality = def.personality

	body_type = str(def.appearance.get("body_type", "female"))
	hairstyle_id = str(def.appearance.get("hairstyle_id", "simple_parted"))
	skin_tone_id = str(def.appearance.get("skin_tone_id", "light"))
	var hc := str(def.appearance.get("hair_color", "#241C18"))
	if Color.html_is_valid(hc):
		hair_color = Color.html(hc)

	_apply_appearance()
	if interactable != null:
		interactable.prompt_text = "%s (%s)" % [npc_name, npc_role]

	var gt := get_node_or_null("/root/GameTime")
	if gt != null:
		if not gt.schedule_tick.is_connected(_on_schedule_tick):
			gt.schedule_tick.connect(_on_schedule_tick)
		_on_schedule_tick(gt.day, gt.minute_of_day)


func set_override_activity(activity_name: String, location_name: String) -> void:
	_apply_schedule_target(activity_name, location_name)


func _apply_appearance() -> void:
	if visual == null:
		return
	var profile := PlayerProfileData.new()
	profile.player_name = npc_name
	profile.body_type = body_type
	profile.hairstyle_id = hairstyle_id
	profile.hair_color = hair_color
	profile.skin_tone_id = skin_tone_id
	visual.apply_profile(profile)


func _on_schedule_tick(_day: int, minute_of_day: int) -> void:
	if _definition == null or behavior_mode != BehaviorMode.SCHEDULED_RESIDENT:
		return
	var entry := _definition.get_scheduled_entry(minute_of_day)
	if entry.is_empty():
		return
	var act_str := str(entry.get("activity", "idle"))
	var loc_name := str(entry.get("location", ""))
	_apply_schedule_target(act_str, loc_name)


func _apply_schedule_target(act_str: String, loc_name: String) -> void:
	var new_target_act := _parse_activity(act_str)
	if loc_name == current_destination_name and new_target_act == _target_activity:
		return

	_target_activity = new_target_act
	current_destination_name = loc_name

	# Wake up if leaving SLEEPING
	if _target_activity != ActivityState.SLEEPING and not visible:
		visible = true
		if body_collider != null:
			body_collider.disabled = false
		if interactable != null:
			interactable.is_enabled = true

	var target_pos := _get_slotted_location_pos(loc_name)
	if target_pos != Vector3.INF and nav_agent != null:
		if global_position.distance_to(target_pos) > 1.0:
			current_activity = ActivityState.WALKING
			nav_agent.target_position = target_pos
			_stuck_timer = 0.0
			_last_progress_pos = global_position
		else:
			_enter_target_activity()
	else:
		_enter_target_activity()


func _physics_process(delta: float) -> void:
	# Android distance-based AI throttling when > 28m from player
	if _player_ref != null and is_instance_valid(_player_ref):
		if global_position.distance_squared_to(_player_ref.global_position) > 784.0:
			_distant_accum += delta
			if _distant_accum < 0.25:
				return
			delta = _distant_accum
			_distant_accum = 0.0

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	if _talking_timer > 0.0:
		_talking_timer -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if visual != null:
			visual.play_animation("Idle_Talking", 0.15)
		if _talking_timer <= 0.0:
			_enter_target_activity()
		return

	if behavior_mode == BehaviorMode.STATIONED_VENDOR:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if visual != null:
			visual.play_animation("Idle", 0.2)
		return

	if behavior_mode == BehaviorMode.PATROL_WAYPOINTS:
		_process_patrol(delta)
		return

	# SCHEDULED_RESIDENT
	if current_activity == ActivityState.SLEEPING:
		return

	if current_activity == ActivityState.WALKING:
		if nav_agent != null and not nav_agent.is_navigation_finished():
			var next_pos := nav_agent.get_next_path_position()
			var dir := next_pos - global_position
			dir.y = 0.0
			if dir.length_squared() > 0.01:
				dir = dir.normalized()
				velocity.x = dir.x * walk_speed
				velocity.z = dir.z * walk_speed
				rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), clampf(8.0 * delta, 0.0, 1.0))
				if visual != null:
					visual.play_animation("Walk", 0.18)
			move_and_slide()
			_check_stuck_recovery(delta)
		else:
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			_enter_target_activity()
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		_play_activity_animation()


func _process_patrol(delta: float) -> void:
	if _waypoints.is_empty():
		move_and_slide()
		return
	if _pause_timer > 0.0:
		_pause_timer -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if visual != null:
			visual.play_animation("Idle", 0.2)
		if _pause_timer <= 0.0:
			_wp_idx = (_wp_idx + 1) % _waypoints.size()
			_advance_to_waypoint(_wp_idx)
		return

	if nav_agent != null and not nav_agent.is_navigation_finished():
		var next_pos := nav_agent.get_next_path_position()
		var dir := next_pos - global_position
		dir.y = 0.0
		if dir.length_squared() > 0.01:
			dir = dir.normalized()
			velocity.x = dir.x * walk_speed
			velocity.z = dir.z * walk_speed
			rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), clampf(8.0 * delta, 0.0, 1.0))
			if visual != null:
				visual.play_animation("Walk", 0.18)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		_pause_timer = pause_duration
		if visual != null:
			visual.play_animation("Idle", 0.2)
	move_and_slide()


func _check_stuck_recovery(delta: float) -> void:
	_stuck_timer += delta
	if _stuck_timer < 3.0:
		return
	_stuck_timer = 0.0
	if global_position.distance_to(_last_progress_pos) < 0.15:
		# Relocate cleanly to destination slot to avoid permanent deadlock
		var dest := _get_slotted_location_pos(current_destination_name)
		if dest != Vector3.INF:
			global_position = dest
		_enter_target_activity()
	else:
		_last_progress_pos = global_position


func _enter_target_activity() -> void:
	current_activity = _target_activity
	if current_activity == ActivityState.SLEEPING:
		# Simulate resting indoors by hiding NPC until morning wake-up
		visible = false
		if body_collider != null:
			body_collider.disabled = true
		if interactable != null:
			interactable.is_enabled = false
		return
	_play_activity_animation()


func _play_activity_animation() -> void:
	if visual == null:
		return
	match current_activity:
		ActivityState.WALKING:
			visual.play_animation("Walk", 0.18)
		ActivityState.TALKING:
			visual.play_animation("Idle_Talking", 0.15)
		ActivityState.WORKING:
			visual.play_animation("Interact", 0.2)
		ActivityState.SHOPPING:
			visual.play_animation("PickUp_Table", 0.2)
		ActivityState.SITTING, ActivityState.EATING:
			visual.play_animation("Sitting_Idle", 0.2)
		_:
			visual.play_animation("Idle", 0.2)


func _get_slotted_location_pos(loc_name: String) -> Vector3:
	if not _location_registry.has(loc_name):
		return Vector3.INF
	var marker := _location_registry[loc_name] as Marker3D
	if marker == null:
		return Vector3.INF
	# Deterministic anti-crowding offset per NPC
	var h := absi(npc_id.hash()) % 6
	var angle := float(h) * (TAU / 6.0)
	var offset := Vector3(cos(angle) * 0.9, 0.0, sin(angle) * 0.9)
	return marker.global_position + offset


func _parse_activity(act_str: String) -> ActivityState:
	match act_str.to_lower():
		"walking": return ActivityState.WALKING
		"working": return ActivityState.WORKING
		"shopping": return ActivityState.SHOPPING
		"sitting": return ActivityState.SITTING
		"eating": return ActivityState.EATING
		"relaxing": return ActivityState.RELAXING
		"sleeping": return ActivityState.SLEEPING
		_: return ActivityState.IDLE


func _advance_to_waypoint(idx: int) -> void:
	if nav_agent == null or idx < 0 or idx >= _waypoints.size():
		return
	nav_agent.target_position = _waypoints[idx].global_position


func _on_interacted(player: Node3D) -> void:
	_talking_timer = 3.0
	current_activity = ActivityState.TALKING
	var to_player := player.global_position - global_position
	to_player.y = 0.0
	if to_player.length_squared() > 0.01:
		rotation.y = atan2(-to_player.x, -to_player.z)
	if not npc_id.is_empty():
		npc_interacted.emit(self)
	else:
		dialogue_requested.emit(npc_name, greeting_text)


func get_activity_label() -> String:
	return ActivityState.keys()[current_activity].capitalize()
