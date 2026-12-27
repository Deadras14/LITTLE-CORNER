class_name NoticeInteractable
extends Node3D
## Interactive neighborhood noticeboard / tambayan prop demonstrating reusable signals.

signal message_requested(title: String, body: String)

@export var board_title: String = "Barangay Noticeboard"
@export_multiline var board_message: String = "Welcome to Little Corner! Walk around, test the camera, or enter Kuya's House across the street."

@onready var interactable: InteractableComponent = $InteractableComponent


func _ready() -> void:
	if interactable != null:
		interactable.prompt_text = board_title
		interactable.action_verb = "Read"
		interactable.interacted.connect(_on_interacted)


func _on_interacted(_player: Node3D) -> void:
	message_requested.emit(board_title, board_message)
