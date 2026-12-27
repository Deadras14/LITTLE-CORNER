class_name InteractableComponent
extends Area3D
## Reusable interaction component attachable to doors, furniture, NPCs, or props.

signal focused(player: Node3D)
signal unfocused(player: Node3D)
signal interacted(player: Node3D)

@export var prompt_text: String = "Interact"
@export var action_verb: String = "Use"
@export var interaction_priority: int = 0
@export var is_enabled: bool = true


func _ready() -> void:
	# Layer 4 (bit 8) dedicated to interaction detection
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


func get_display_prompt() -> String:
	return "%s: %s" % [action_verb, prompt_text] if not action_verb.is_empty() else prompt_text


func interact(player: Node3D) -> void:
	if not is_enabled:
		return
	interacted.emit(player)


func set_focused(player: Node3D, state: bool) -> void:
	if state:
		focused.emit(player)
	else:
		unfocused.emit(player)
