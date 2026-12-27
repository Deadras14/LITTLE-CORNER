class_name NPCPopulationManager
extends Node
## Spawns and manages data-driven neighborhood NPCs within Android population limits.

signal npc_spawned(npc: NPCController)

const MAX_OUTDOOR_NPCS := 6

@export var npc_scene: PackedScene = preload("res://scenes/npc/npc_base.tscn")
@export var locations_root_path: NodePath
@export var player_path: NodePath
@export var definitions_path: String = "res://data/npcs/barangay_npcs.json"

var _npcs_by_id: Dictionary = {}
var _location_registry: Dictionary = {}


func _ready() -> void:
	_build_location_registry()
	_spawn_npcs()


func _build_location_registry() -> void:
	_location_registry.clear()
	var loc_root := get_node_or_null(locations_root_path)
	if loc_root == null:
		return
	for child in loc_root.get_children():
		if child is Marker3D:
			_location_registry[child.name] = child


func _spawn_npcs() -> void:
	var defs := NPCDefinition.load_all(definitions_path)
	var player_ref := get_node_or_null(player_path) as Node3D
	var count := 0

	for def in defs:
		if count >= MAX_OUTDOOR_NPCS:
			break
		var npc := npc_scene.instantiate() as NPCController
		npc.name = "NPC_" + def.id
		add_child(npc)

		# Position at current scheduled location before applying definition
		var gt := get_node_or_null("/root/GameTime")
		var cur_min: int = gt.minute_of_day if gt != null else 450
		var sched := def.get_scheduled_entry(cur_min)
		var start_loc := str(sched.get("location", def.home_location))
		if _location_registry.has(start_loc):
			var marker := _location_registry[start_loc] as Marker3D
			var h := absi(def.id.hash()) % 6
			var angle := float(h) * (TAU / 6.0)
			npc.global_position = marker.global_position + Vector3(cos(angle) * 0.9, 0.0, sin(angle) * 0.9)

		npc.apply_definition(def, _location_registry, player_ref)
		_npcs_by_id[def.id] = npc
		npc_spawned.emit(npc)
		count += 1


func get_npc(npc_id: String) -> NPCController:
	return _npcs_by_id.get(npc_id, null) as NPCController


func get_all_npcs() -> Array[NPCController]:
	var arr: Array[NPCController] = []
	for v in _npcs_by_id.values():
		if v is NPCController:
			arr.append(v as NPCController)
	return arr


func override_npc(npc_id: String, activity: String, location_name: String) -> void:
	var npc := get_npc(npc_id)
	if npc != null:
		npc.set_override_activity(activity, location_name)


func refresh_all_schedules() -> void:
	var gt := get_node_or_null("/root/GameTime")
	var cur_day: int = gt.day if gt != null else 1
	var cur_min: int = gt.minute_of_day if gt != null else 450
	for npc in get_all_npcs():
		npc._on_schedule_tick(cur_day, cur_min)
