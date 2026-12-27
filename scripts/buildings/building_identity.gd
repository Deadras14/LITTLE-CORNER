class_name BuildingIdentity
extends Node3D
## Metadata component identifying a residential, commercial, or public building.

@export var building_id: String = ""
@export var display_name: String = ""
@export_enum("Residential", "Commercial", "Public") var category: String = "Residential"
@export var has_interior: bool = false
