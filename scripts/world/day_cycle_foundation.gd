class_name DayCycleFoundation
extends Node
## Lightweight day/night atmosphere foundation for Barangay Maligaya.

enum TimePreset { MORNING, AFTERNOON, GOLDEN_HOUR, EVENING }

@export var initial_preset: TimePreset = TimePreset.MORNING
@export var sun_path: NodePath
@export var env_path: NodePath

var current_preset: TimePreset = TimePreset.MORNING


func _ready() -> void:
	apply_preset(initial_preset)


func apply_preset(preset: TimePreset) -> void:
	current_preset = preset
	var sun := get_node_or_null(sun_path) as DirectionalLight3D
	var world_env := get_node_or_null(env_path) as WorldEnvironment

	match preset:
		TimePreset.MORNING:
			if sun != null:
				sun.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
				sun.light_color = Color("#FFF4D6")
				sun.light_energy = 1.2
			_set_sky(world_env, Color("#6BB8F2"), Color("#E6EBD9"))
		TimePreset.AFTERNOON:
			if sun != null:
				sun.rotation_degrees = Vector3(-62.0, -15.0, 0.0)
				sun.light_color = Color("#FFF9EA")
				sun.light_energy = 1.25
			_set_sky(world_env, Color("#5AAEE8"), Color("#EBF0E6"))
		TimePreset.GOLDEN_HOUR:
			if sun != null:
				sun.rotation_degrees = Vector3(-22.0, -55.0, 0.0)
				sun.light_color = Color("#FFBF7A")
				sun.light_energy = 1.05
			_set_sky(world_env, Color("#E38C64"), Color("#F5C38A"))
		TimePreset.EVENING:
			if sun != null:
				sun.rotation_degrees = Vector3(-30.0, -70.0, 0.0)
				sun.light_color = Color("#7A92C8")
				sun.light_energy = 0.45
			_set_sky(world_env, Color("#1D2A4A"), Color("#3B4E73"))


func _set_sky(world_env: WorldEnvironment, top: Color, horizon: Color) -> void:
	if world_env == null or world_env.environment == null:
		return
	var sky := world_env.environment.sky
	if sky != null and sky.sky_material is ProceduralSkyMaterial:
		var mat := sky.sky_material as ProceduralSkyMaterial
		mat.sky_top_color = top
		mat.sky_horizon_color = horizon
