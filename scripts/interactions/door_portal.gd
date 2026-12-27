class_name DoorPortal
extends Node3D
## Reusable door/portal interaction supporting same-scene teleport or scene transition.

signal portal_activated(target_scene: String, spawn_tag: String)

@export var door_label: String = "Enter House"
@export var action_verb: String = "Open"
@export_file("*.tscn") var target_scene_path: String = ""
@export var spawn_tag: String = "DefaultSpawn"
@export var target_marker_path: NodePath

@onready var interactable: InteractableComponent = $InteractableComponent


func _ready() -> void:
	if interactable != null:
		interactable.prompt_text = door_label
		interactable.action_verb = action_verb
		interactable.interacted.connect(_on_interacted)


func _on_interacted(player: Node3D) -> void:
	if not target_marker_path.is_empty():
		var marker := get_node_or_null(target_marker_path) as Node3D
		if marker != null:
			player.global_position = marker.global_position
			player.rotation.y = marker.rotation.y
			return

	if not target_scene_path.is_empty():
		portal_activated.emit(target_scene_path, spawn_tag)
