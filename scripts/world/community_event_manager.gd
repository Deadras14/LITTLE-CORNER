class_name CommunityEventManager
extends Node
## Manages reusable neighborhood community events (e.g., Barangay Tambayan & Basketball Hour).

signal event_announced(title: String, description: String)

@export var population_manager_path: NodePath
@export var event_start_hour: int = 17
@export var event_end_hour: int = 19

var is_event_active: bool = false


func _ready() -> void:
	var gt := get_node_or_null("/root/GameTime")
	if gt != null:
		gt.hour_changed.connect(_on_hour_changed)
		_on_hour_changed(gt.day, gt.get_hour())


func _on_hour_changed(_day: int, hour: int) -> void:
	var should_run := hour >= event_start_hour and hour < event_end_hour
	if should_run and not is_event_active:
		is_event_active = true
		_apply_event_overrides(true)
		event_announced.emit("Barangay Tambayan Hour", "Neighbors are gathering at the Community Park & Basketball Court!")
	elif not should_run and is_event_active:
		is_event_active = false
		_apply_event_overrides(false)


func _apply_event_overrides(active: bool) -> void:
	var pop := get_node_or_null(population_manager_path) as NPCPopulationManager
	if pop == null:
		return
	if active:
		pop.override_npc("kuya_tomas", "relaxing", "Loc_BasketballCourt")
		pop.override_npc("miguel", "relaxing", "Loc_BasketballCourt")
		pop.override_npc("ate_maya", "relaxing", "Loc_ParkBench")
	else:
		pop.refresh_all_schedules()
