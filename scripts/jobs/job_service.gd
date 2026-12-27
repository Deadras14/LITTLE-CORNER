class_name JobService
extends RefCounted
## Employment, work schedule, playable shift tasks, and career progression service.

static var _jobs_cache: Array[Dictionary] = []


static func get_all_jobs(path: String = "res://data/jobs/barangay_jobs.json") -> Array[Dictionary]:
	if _jobs_cache.is_empty() and FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var json := JSON.new()
			if json.parse(f.get_as_text()) == OK and json.data is Dictionary:
				var raw: Variant = (json.data as Dictionary).get("jobs", [])
				if raw is Array:
					for j in raw:
						if j is Dictionary:
							_jobs_cache.append(j as Dictionary)
			f.close()
	return _jobs_cache


static func get_job_by_id(job_id: String) -> Dictionary:
	for j in get_all_jobs():
		if str(j.get("id", "")) == job_id:
			return j
	return {}


static func get_employment(profile: PlayerProfileData) -> Dictionary:
	if profile == null:
		return {}
	if not profile.future_data.has("employment") or not (profile.future_data["employment"] is Dictionary):
		profile.future_data["employment"] = {
			"active_job_id": "",
			"shifts_completed": 0,
			"completed_shift_keys": [],
			"active_shift": {},
		}
	return profile.future_data["employment"] as Dictionary


static func get_career_rank(profile: PlayerProfileData) -> Dictionary:
	var emp := get_employment(profile)
	return EconomyConfig.get_rank_for_shifts(int(emp.get("shifts_completed", 0)))


static func apply_for_job(profile: PlayerProfileData, job_id: String) -> Dictionary:
	var job := get_job_by_id(job_id)
	if job.is_empty():
		return {"ok": false, "message": "Job not found."}
	var emp := get_employment(profile)
	var done := int(emp.get("shifts_completed", 0))
	var req := int(job.get("min_shifts_required", 0))
	if done < req:
		return {
			"ok": false,
			"message": "Requires %d completed shifts (you have %d)." % [req, done]
		}
	emp["active_job_id"] = job_id
	emp["active_shift"] = {}
	return {"ok": true, "message": "Hired as %s!" % str(job.get("title", ""))}


static func is_shift_completed_today(profile: PlayerProfileData, job_id: String, current_day: int) -> bool:
	var emp := get_employment(profile)
	var key := "%s_d%d" % [job_id, current_day]
	var keys: Variant = emp.get("completed_shift_keys", [])
	return (keys is Array) and (keys as Array).has(key)


static func start_shift(profile: PlayerProfileData, current_day: int, current_minute: int) -> Dictionary:
	var emp := get_employment(profile)
	var job_id := str(emp.get("active_job_id", ""))
	if job_id.is_empty():
		return {"ok": false, "message": "Apply for a job first."}
	var job := get_job_by_id(job_id)
	if job.is_empty():
		return {"ok": false, "message": "Active job definition missing."}

	if is_shift_completed_today(profile, job_id, current_day):
		return {"ok": false, "message": "Today's shift is already completed."}

	var start_m := int(job.get("start_minute", 0))
	var end_m := int(job.get("end_minute", 1440))
	if current_minute < start_m or current_minute > end_m:
		return {"ok": false, "message": "Shift hours are %s – %s." % [_fmt_min(start_m), _fmt_min(end_m)]}

	var tasks_raw: Variant = job.get("tasks", [])
	var tasks: Array = (tasks_raw as Array).duplicate(true) if tasks_raw is Array else []
	emp["active_shift"] = {
		"job_id": job_id,
		"day": current_day,
		"tasks": tasks,
		"current_task_idx": 0,
		"completed": false,
	}
	return {"ok": true, "message": "Shift started: %s" % str(job.get("title", ""))}


static func get_active_shift(profile: PlayerProfileData) -> Dictionary:
	var emp := get_employment(profile)
	var s: Variant = emp.get("active_shift", {})
	return s as Dictionary if s is Dictionary else {}


static func complete_current_task(profile: PlayerProfileData, current_day: int, timestamp: String = "") -> Dictionary:
	var emp := get_employment(profile)
	var shift := get_active_shift(profile)
	if shift.is_empty() or bool(shift.get("completed", false)):
		return {"ok": false, "message": "No active shift."}

	var tasks: Array = shift.get("tasks", [])
	var idx := int(shift.get("current_task_idx", 0))
	if idx < tasks.size():
		idx += 1
		shift["current_task_idx"] = idx

	if idx < tasks.size():
		return {"ok": true, "shift_finished": false, "next_task": tasks[idx]}

	# Shift finished -> award salary once!
	shift["completed"] = true
	var job_id := str(shift.get("job_id", ""))
	var shift_day := int(shift.get("day", current_day))
	var shift_key := "%s_d%d" % [job_id, shift_day]
	var keys: Array = emp.get("completed_shift_keys", [])
	if keys.has(shift_key):
		return {"ok": false, "message": "Salary already awarded for this shift."}

	var job := get_job_by_id(job_id)
	var rank := get_career_rank(profile)
	var mult := float(rank.get("salary_multiplier", 1.0))
	var salary := int(round(float(job.get("base_salary", 180)) * mult))
	var tx_id := "salary_" + shift_key

	if not WalletService.add_income(profile, salary, "Salary: " + str(job.get("title", "Work")), tx_id, timestamp):
		return {"ok": false, "message": "Duplicate salary blocked."}

	keys.append(shift_key)
	emp["completed_shift_keys"] = keys
	emp["shifts_completed"] = int(emp.get("shifts_completed", 0)) + 1
	emp["active_shift"] = {}

	var new_rank := get_career_rank(profile)
	return {
		"ok": true,
		"shift_finished": true,
		"salary": salary,
		"rank": str(new_rank.get("name", "Entry-Level")),
	}


static func _fmt_min(m: int) -> String:
	var h24 := m / 60
	var mm := m % 60
	var suf := "AM" if h24 < 12 else "PM"
	var h12 := h24 % 12
	if h12 == 0:
		h12 = 12
	return "%02d:%02d %s" % [h12, mm, suf]
