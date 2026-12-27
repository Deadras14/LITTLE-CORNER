class_name ShopCounterInteractable
extends Node3D
## Reusable shop/carinderia counter interaction triggering the Shop/Order UI.

signal shop_opened(shop_name: String, catalog_path: String)

@export var shop_name: String = "Sari-Sari Store"
@export var action_verb: String = "Shop"
@export_file("*.json") var catalog_path: String = "res://data/buildings/sari_sari_catalog.json"

@onready var interactable: InteractableComponent = $InteractableComponent


func _ready() -> void:
	if interactable != null:
		interactable.prompt_text = shop_name
		interactable.action_verb = action_verb
		interactable.interacted.connect(_on_interacted)


func _on_interacted(_player: Node3D) -> void:
	shop_opened.emit(shop_name, catalog_path)
