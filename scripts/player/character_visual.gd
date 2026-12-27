class_name CharacterVisual
extends Node3D
## Manages the player/NPC 3D visual rig, customization options, and animations.
## NOTE: Universal Base Characters[Standard] is a temporary Phase 1 prototype rig;
## civilian clothing meshes will replace the superhero bodysuit in Phase 2.

const MODEL_PATHS := {
	"male": "res://assets/characters/universal_base/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf",
	"female": "res://assets/characters/universal_base/Base Characters/Godot - UE/Superhero_Female_FullBody.gltf",
}

const HAIRSTYLE_PATHS := {
	"none": "",
	"simple_parted": "res://assets/characters/universal_base/Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Hair_SimpleParted.gltf",
	"long": "res://assets/characters/universal_base/Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Hair_Long.gltf",
	"buns": "res://assets/characters/universal_base/Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Hair_Buns.gltf",
	"buzzed": "res://assets/characters/universal_base/Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Hair_Buzzed.gltf",
	"buzzed_female": "res://assets/characters/universal_base/Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Hair_BuzzedFemale.gltf",
	"beard": "res://assets/characters/universal_base/Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)/Hair_Beard.gltf",
}

const SKIN_TEXTURE_PATHS := {
	"male_light": "res://assets/characters/universal_base/Base Characters/Textures/T_Superhero_Male_Ligh.png",
	"male_dark": "res://assets/characters/universal_base/Base Characters/Godot - UE/T_Superhero_Male_Dark.png",
	"female_light": "res://assets/characters/universal_base/Base Characters/Textures/T_Superhero_Female_Light_BaseColor.png",
	"female_dark": "res://assets/characters/universal_base/Base Characters/Godot - UE/T_Superhero_Female_Dark_BaseColor.png",
}

const UAL_SCENE_PATH := "res://assets/animations/universal_library/Unreal-Godot/UAL1_Standard.glb"

var _model_root: Node3D
var _skeleton: Skeleton3D
var _anim_player: AnimationPlayer
var _hair_attachment: BoneAttachment3D
var _current_body_type: String = ""
var _current_anim: String = ""

static var _cached_anim_library: AnimationLibrary = null


func apply_profile(profile: PlayerProfileData) -> void:
	if profile == null:
		return
	var target_body := profile.body_type if MODEL_PATHS.has(profile.body_type) else "male"
	if target_body != _current_body_type or _model_root == null:
		_rebuild_character_mesh(target_body)

	_apply_skin_tone(target_body, profile.skin_tone_id)
	_apply_hairstyle(profile.hairstyle_id, profile.hair_color)


func _rebuild_character_mesh(body_type: String) -> void:
	if _model_root != null:
		_model_root.queue_free()
		_model_root = null
	_skeleton = null
	_hair_attachment = null
	_anim_player = null
	_current_anim = ""

	var scene_res := load(MODEL_PATHS[body_type]) as PackedScene
	if scene_res == null:
		push_error("CharacterVisual: Failed to load body model for %s" % body_type)
		return

	_model_root = scene_res.instantiate() as Node3D
	_model_root.name = "ModelRoot"
	# Rotate 180 deg so character faces -Z (Godot forward)
	_model_root.rotation_degrees.y = 180.0
	add_child(_model_root)
	_current_body_type = body_type

	var skels := _model_root.find_children("*", "Skeleton3D", true, false)
	if not skels.is_empty():
		_skeleton = skels[0] as Skeleton3D
		_hair_attachment = BoneAttachment3D.new()
		_hair_attachment.name = "HairAttachment"
		_hair_attachment.bone_name = "Head"
		_skeleton.add_child(_hair_attachment)

	_setup_animations()


func _setup_animations() -> void:
	if _model_root == null:
		return
	if _cached_anim_library == null:
		var ual_scene := load(UAL_SCENE_PATH) as PackedScene
		if ual_scene != null:
			var ual_inst := ual_scene.instantiate()
			var aps := ual_inst.find_children("*", "AnimationPlayer", true, false)
			if not aps.is_empty():
				var src_ap := aps[0] as AnimationPlayer
				var lib := AnimationLibrary.new()
				for anim_name in src_ap.get_animation_list():
					var anim := src_ap.get_animation(anim_name)
					if anim != null:
						lib.add_animation(anim_name, anim)
				_cached_anim_library = lib
			ual_inst.queue_free()

	if _cached_anim_library == null:
		push_warning("CharacterVisual: UAL1_Standard.glb animations unavailable.")
		return

	_anim_player = AnimationPlayer.new()
	_anim_player.name = "UALAnimationPlayer"
	_model_root.add_child(_anim_player)
	_anim_player.root_node = NodePath("..")
	_anim_player.add_animation_library("", _cached_anim_library)
	play_animation("Idle", 0.0)


func _apply_skin_tone(body_type: String, skin_tone_id: String) -> void:
	if _model_root == null:
		return
	var key := "%s_%s" % [body_type, skin_tone_id]
	var tex_path: String = SKIN_TEXTURE_PATHS.get(key, "")
	if tex_path.is_empty() or not ResourceLoader.exists(tex_path):
		return
	var tex := load(tex_path) as Texture2D
	if tex == null:
		return

	for node in _model_root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.name in ["SuperHero_Male", "Superhero_Female"]:
			var mat := mi.get_active_material(0)
			var std_mat: StandardMaterial3D
			if mat is StandardMaterial3D:
				std_mat = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			else:
				std_mat = StandardMaterial3D.new()
			std_mat.albedo_texture = tex
			std_mat.roughness = 0.78
			mi.set_surface_override_material(0, std_mat)


func _apply_hairstyle(hairstyle_id: String, hair_color: Color) -> void:
	if _hair_attachment == null:
		return
	for child in _hair_attachment.get_children():
		child.queue_free()

	var hair_path: String = HAIRSTYLE_PATHS.get(hairstyle_id, "")
	if hair_path.is_empty() or not ResourceLoader.exists(hair_path):
		return

	var hair_scene := load(hair_path) as PackedScene
	if hair_scene == null:
		return
	var hair_inst := hair_scene.instantiate() as Node3D
	# Hair glTFs are rigged to Head bone; attach cleanly to BoneAttachment3D
	for node in hair_inst.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var mat := mi.get_active_material(0)
		var std_mat := (mat.duplicate() if mat is StandardMaterial3D else StandardMaterial3D.new()) as StandardMaterial3D
		std_mat.albedo_color = hair_color
		std_mat.roughness = 0.72
		mi.set_surface_override_material(0, std_mat)
	_hair_attachment.add_child(hair_inst)


func play_animation(anim_name: String, blend_time: float = 0.16) -> void:
	if _anim_player == null:
		return
	if _current_anim == anim_name and _anim_player.is_playing():
		return
	if not _anim_player.has_animation(anim_name):
		return
	_current_anim = anim_name
	_anim_player.play(anim_name, blend_time)


func update_locomotion(horizontal_speed: float, is_sprinting: bool, is_on_floor: bool, vertical_velocity: float) -> void:
	if not is_on_floor:
		if vertical_velocity > 1.0:
			play_animation("Jump_Start", 0.08)
		else:
			play_animation("Jump", 0.12)
		return

	if horizontal_speed < 0.25:
		play_animation("Idle", 0.18)
	elif is_sprinting or horizontal_speed > 4.2:
		play_animation("Jog_Fwd", 0.15)
	else:
		play_animation("Walk", 0.15)


func play_interact() -> void:
	play_animation("Interact", 0.10)


func get_current_animation() -> String:
	return _current_anim


static func get_available_hairstyles() -> Array[String]:
	var keys: Array[String] = []
	for k in HAIRSTYLE_PATHS.keys():
		keys.append(str(k))
	return keys
