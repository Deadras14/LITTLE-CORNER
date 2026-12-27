class_name NPCRelationshipManager
extends RefCounted
## Manages persistent NPC relationships, daily talk/gift caps, and tier labels.

const TIER_STRANGER := 0
const TIER_ACQUAINTANCE := 20
const TIER_FRIEND := 50
const TIER_CLOSE_FRIEND := 90


static func get_npc_record(profile: PlayerProfileData, npc_id: String) -> Dictionary:
	if profile == null:
		return {"points": 0, "last_talk_day": 0, "last_gift_day": 0}
	var all_npcs_var: Variant = profile.future_data.get("npc_state", {})
	var all_npcs: Dictionary = all_npcs_var if all_npcs_var is Dictionary else {}
	var rec_var: Variant = all_npcs.get(npc_id, {})
	if rec_var is Dictionary and not (rec_var as Dictionary).is_empty():
		return rec_var as Dictionary
	return {"points": 0, "last_talk_day": 0, "last_gift_day": 0}


static func _save_npc_record(profile: PlayerProfileData, npc_id: String, rec: Dictionary) -> void:
	if profile == null:
		return
	var all_npcs_var: Variant = profile.future_data.get("npc_state", {})
	var all_npcs: Dictionary = all_npcs_var if all_npcs_var is Dictionary else {}
	all_npcs[npc_id] = rec
	profile.future_data["npc_state"] = all_npcs


static func get_points(profile: PlayerProfileData, npc_id: String) -> int:
	return int(get_npc_record(profile, npc_id).get("points", 0))


static func get_tier_label(points: int) -> String:
	if points >= TIER_CLOSE_FRIEND:
		return "Close Friend"
	elif points >= TIER_FRIEND:
		return "Friend"
	elif points >= TIER_ACQUAINTANCE:
		return "Acquaintance"
	return "Stranger"


static func record_talk(profile: PlayerProfileData, npc_id: String, current_day: int) -> int:
	var rec := get_npc_record(profile, npc_id)
	var gained := 0
	if int(rec.get("last_talk_day", 0)) < current_day:
		gained = 5
		rec["points"] = mini(100, int(rec.get("points", 0)) + gained)
		rec["last_talk_day"] = current_day
		_save_npc_record(profile, npc_id, rec)
	return gained


static func can_gift_today(profile: PlayerProfileData, npc_id: String, current_day: int) -> bool:
	var rec := get_npc_record(profile, npc_id)
	return int(rec.get("last_gift_day", 0)) < current_day


static func record_gift(profile: PlayerProfileData, npc_id: String, current_day: int) -> int:
	var rec := get_npc_record(profile, npc_id)
	if int(rec.get("last_gift_day", 0)) >= current_day:
		return 0
	var gained := 15
	rec["points"] = mini(100, int(rec.get("points", 0)) + gained)
	rec["last_gift_day"] = current_day
	_save_npc_record(profile, npc_id, rec)
	return gained
