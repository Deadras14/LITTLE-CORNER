extends SceneTree

func _init() -> void:
	var paths := [
		"res://assets/environment/roads/Models/GLB format/road-straight.glb",
		"res://assets/environment/roads/Models/GLB format/road-crossroad.glb",
		"res://assets/environment/roads/Models/GLB format/light-curved.glb",
		"res://assets/buildings/kenney_suburban/Models/GLB format/building-type-a.glb",
		"res://assets/buildings/kenney_suburban/Models/GLB format/building-type-b.glb",
		"res://assets/buildings/kenney_suburban/Models/GLB format/fence.glb",
		"res://assets/vegetation/stylized_nature/glTF/CommonTree_1.gltf",
		"res://assets/vehicles/kenney_cars/Models/GLB format/taxi.glb",
	]
	for p in paths:
		var s: PackedScene = load(p)
		var inst: Node = s.instantiate()
		var aabb := AABB()
		var first := true
		for m in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			var b := mi.get_aabb()
			if first:
				aabb = b
				first = false
			else:
				aabb = aabb.merge(b)
		print(p.get_file(), " -> size=", aabb.size, " pos=", aabb.position)
		inst.queue_free()
	quit()
