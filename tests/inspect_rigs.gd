extends SceneTree

func _init() -> void:
	for path in [
		"res://assets/characters/universal_base/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf",
		"res://assets/characters/universal_base/Base Characters/Godot - UE/Superhero_Female_FullBody.gltf",
	]:
		var inst: Node = load(path).instantiate()
		print("=== ", path.get_file(), " ===")
		for c in inst.find_children("*", "Skeleton3D", true, false):
			var skel := c as Skeleton3D
			print("  Skeleton3D: ", inst.get_path_to(skel), " bones=", skel.get_bone_count(), " Head=", skel.find_bone("Head"))
		for m in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			print("  MeshInstance3D: ", mi.name, " surfaces=", mi.mesh.get_surface_count() if mi.mesh else 0)
		inst.queue_free()

	var ual: Node = load("res://assets/animations/universal_library/Unreal-Godot/UAL1_Standard.glb").instantiate()
	print("=== UAL1_Standard.glb ===")
	for ap in ual.find_children("*", "AnimationPlayer", true, false):
		var anim_player := ap as AnimationPlayer
		var list: PackedStringArray = anim_player.get_animation_list()
		print("  AnimationPlayer: ", ual.get_path_to(anim_player), " count=", list.size())
		print("  Anims: ", list)
		if list.has("Idle"):
			var anim: Animation = anim_player.get_animation("Idle")
			if anim and anim.get_track_count() > 0:
				print("  Sample track 0 path: ", anim.track_get_path(0))
	ual.queue_free()
	quit()
