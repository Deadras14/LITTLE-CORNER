class_name SaveManager
extends RefCounted
## Offline-first JSON save/load manager writing safely to user://save_profile.json.

const DEFAULT_SAVE_PATH := "user://save_profile.json"


static func save_profile(profile: PlayerProfileData, path: String = DEFAULT_SAVE_PATH) -> bool:
	if profile == null:
		push_error("SaveManager: Cannot save null PlayerProfileData.")
		return false

	var json_text := JSON.stringify(profile.to_dict(), "\t")
	var temp_path := path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Failed to open %s for writing (err=%d)." % [temp_path, FileAccess.get_open_error()])
		return false

	file.store_string(json_text)
	file.flush()
	file.close()

	# Atomic rename where supported
	var dir := DirAccess.open("user://")
	if dir != null and temp_path.begins_with("user://"):
		var rel_tmp := temp_path.trim_prefix("user://")
		var rel_dst := path.trim_prefix("user://")
		if dir.file_exists(rel_dst):
			dir.remove(rel_dst)
		var err := dir.rename(rel_tmp, rel_dst)
		if err != OK:
			push_warning("SaveManager: Atomic rename failed (err=%d), falling back to direct write." % err)
			var fallback := FileAccess.open(path, FileAccess.WRITE)
			if fallback == null:
				return false
			fallback.store_string(json_text)
			fallback.close()
	return true


static func load_profile(path: String = DEFAULT_SAVE_PATH) -> PlayerProfileData:
	if not FileAccess.file_exists(path):
		return PlayerProfileData.new()

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not read %s; returning defaults." % path)
		return PlayerProfileData.new()

	var raw_text := file.get_as_text()
	file.close()
	if raw_text.strip_edges().is_empty():
		push_warning("SaveManager: Save file %s is empty; returning defaults." % path)
		return PlayerProfileData.new()

	var json := JSON.new()
	var parse_err := json.parse(raw_text)
	if parse_err != OK or not (json.data is Dictionary):
		push_warning("SaveManager: Invalid JSON in %s (line %d); returning defaults." % [path, json.get_error_line()])
		return PlayerProfileData.new()

	return PlayerProfileData.from_dict(json.data as Dictionary)


static func delete_save(path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return true
	var dir := DirAccess.open(path.get_base_dir())
	if dir == null:
		return false
	return dir.remove(path.get_file()) == OK
