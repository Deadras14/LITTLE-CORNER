class_name PlayerProfileData
extends Resource
## Serializable offline player profile, customization, transform, and settings.
## Designed to expand in Phase 2+ with inventory, currency (PHP), properties, and quests.

const SAVE_VERSION := 1

@export var player_name: String = "Juan"
@export var body_type: String = "male" # "male" or "female"
@export var hairstyle_id: String = "simple_parted"
@export var hair_color: Color = Color("#241C18")
@export var skin_tone_id: String = "light" # "light" or "dark" (supported by Phase 0 assets)

# Placeholder outfit slots for Phase 2+ civilian wardrobe expansion
@export var top_id: String = "default_prototype"
@export var bottom_id: String = "default_prototype"
@export var footwear_id: String = "default_prototype"

@export var scene_path: String = "res://scenes/world/neighborhood/barangay_maligaya.tscn"
@export var pending_spawn_tag: String = ""
@export var player_position: Vector3 = Vector3(0.0, 0.0, 5.5)
@export var player_rotation_y: float = 0.0

@export var camera_sensitivity: float = 0.28
@export var camera_distance: float = 4.5
@export var camera_height: float = 1.6
@export var graphics_quality: int = 1 # 0 = Low, 1 = Medium (Android default), 2 = High
@export var master_volume: float = 0.85

# Extensible container for Phase 2+ systems (inventory, PHP balance, properties, quests)
@export var future_data: Dictionary = {
	"currency_php": 500,
	"inventory": [],
	"owned_properties": [],
	"quests": {}
}


func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"player_name": player_name,
		"customization": {
			"body_type": body_type,
			"hairstyle_id": hairstyle_id,
			"hair_color": hair_color.to_html(false),
			"skin_tone_id": skin_tone_id,
			"top_id": top_id,
			"bottom_id": bottom_id,
			"footwear_id": footwear_id,
		},
		"world": {
			"scene_path": scene_path,
			"pending_spawn_tag": pending_spawn_tag,
			"position": [player_position.x, player_position.y, player_position.z],
			"rotation_y": player_rotation_y,
		},
		"settings": {
			"camera_sensitivity": camera_sensitivity,
			"camera_distance": camera_distance,
			"camera_height": camera_height,
			"graphics_quality": graphics_quality,
			"master_volume": master_volume,
		},
		"future_data": future_data.duplicate(true),
	}


static func from_dict(data: Dictionary) -> PlayerProfileData:
	var profile := PlayerProfileData.new()
	if data.is_empty():
		return profile

	profile.player_name = str(data.get("player_name", profile.player_name))

	var cust_var: Variant = data.get("customization", {})
	if cust_var is Dictionary:
		var cust: Dictionary = cust_var
		var bt := str(cust.get("body_type", "male"))
		profile.body_type = bt if bt in ["male", "female"] else "male"
		profile.hairstyle_id = str(cust.get("hairstyle_id", "simple_parted"))
		var hc := str(cust.get("hair_color", "241C18"))
		if Color.html_is_valid(hc):
			profile.hair_color = Color.html(hc)
		var st := str(cust.get("skin_tone_id", "light"))
		profile.skin_tone_id = st if st in ["light", "dark"] else "light"
		profile.top_id = str(cust.get("top_id", "default_prototype"))
		profile.bottom_id = str(cust.get("bottom_id", "default_prototype"))
		profile.footwear_id = str(cust.get("footwear_id", "default_prototype"))

	var world_var: Variant = data.get("world", {})
	if world_var is Dictionary:
		var world: Dictionary = world_var
		profile.scene_path = str(world.get("scene_path", profile.scene_path))
		profile.pending_spawn_tag = str(world.get("pending_spawn_tag", ""))
		var pos_var: Variant = world.get("position", [])
		if pos_var is Array and pos_var.size() == 3:
			profile.player_position = Vector3(float(pos_var[0]), float(pos_var[1]), float(pos_var[2]))
		profile.player_rotation_y = float(world.get("rotation_y", 0.0))

	var settings_var: Variant = data.get("settings", {})
	if settings_var is Dictionary:
		var settings: Dictionary = settings_var
		profile.camera_sensitivity = clampf(float(settings.get("camera_sensitivity", 0.28)), 0.05, 1.0)
		profile.camera_distance = clampf(float(settings.get("camera_distance", 4.5)), 2.5, 8.0)
		profile.camera_height = clampf(float(settings.get("camera_height", 1.6)), 1.0, 2.5)
		profile.graphics_quality = clampi(int(settings.get("graphics_quality", 1)), 0, 2)
		profile.master_volume = clampf(float(settings.get("master_volume", 0.85)), 0.0, 1.0)

	var future_var: Variant = data.get("future_data", {})
	if future_var is Dictionary:
		profile.future_data = future_var.duplicate(true)

	return profile


func get_currency_php() -> int:
	return WalletService.get_cash(self)


func spend_currency_php(amount: int) -> bool:
	return WalletService.spend_cash(self, amount, "Purchase")


func add_inventory_item(item_id: String, item_name: String) -> void:
	InventoryService.add_item(self, item_id, item_name, 1, "misc")


func get_inventory_count() -> int:
	return InventoryService.get_total_count(self)


func consume_first_inventory_item() -> Dictionary:
	var inv_var: Variant = future_data.get("inventory", [])
	if not (inv_var is Array):
		return {}
	var inv := inv_var as Array
	for i in inv.size():
		if inv[i] is Dictionary and int((inv[i] as Dictionary).get("qty", 0)) > 0:
			var item := (inv[i] as Dictionary).duplicate()
			(inv[i] as Dictionary)["qty"] = int((inv[i] as Dictionary)["qty"]) - 1
			if int((inv[i] as Dictionary)["qty"]) <= 0:
				inv.remove_at(i)
			future_data["inventory"] = inv
			return item
	return {}
