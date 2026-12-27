extends Node
## Centralized offline world clock (Autoload: GameTime).
## Single source of truth for game day, time of day, and event-based NPC schedule ticks.

signal minute_changed(day: int, minute_of_day: int)
signal hour_changed(day: int, hour: int)
signal schedule_tick(day: int, minute_of_day: int)

const MINUTES_PER_DAY := 1440

var day: int = 1
var minute_of_day: int = 450 # 07:30 AM default start
var time_scale: float = 1.0 # 1.0 = 1 game minute per real second
var is_paused: bool = false

var _accum: float = 0.0
var _last_hour: int = 7
var _last_schedule_bucket: int = -1


func _process(delta: float) -> void:
	if is_paused or time_scale <= 0.0:
		return
	_accum += delta * time_scale
	if _accum >= 1.0:
		var steps := int(_accum)
		_accum -= float(steps)
		advance_minutes(steps)


func advance_minutes(minutes: int) -> void:
	if minutes <= 0:
		return
	for _i in minutes:
		minute_of_day += 1
		if minute_of_day >= MINUTES_PER_DAY:
			minute_of_day = 0
			day += 1
		minute_changed.emit(day, minute_of_day)
		var h := get_hour()
		if h != _last_hour:
			_last_hour = h
			hour_changed.emit(day, h)
		var bucket := minute_of_day / 10
		if bucket != _last_schedule_bucket:
			_last_schedule_bucket = bucket
			schedule_tick.emit(day, minute_of_day)


func set_time(new_day: int, new_minute: int) -> void:
	day = maxi(1, new_day)
	minute_of_day = clampi(new_minute, 0, MINUTES_PER_DAY - 1)
	_last_hour = get_hour()
	_last_schedule_bucket = minute_of_day / 10
	minute_changed.emit(day, minute_of_day)
	hour_changed.emit(day, _last_hour)
	schedule_tick.emit(day, minute_of_day)


func get_hour() -> int:
	return minute_of_day / 60


func get_minute() -> int:
	return minute_of_day % 60


func get_formatted_time() -> String:
	var h24 := get_hour()
	var m := get_minute()
	var suffix := "AM" if h24 < 12 else "PM"
	var h12 := h24 % 12
	if h12 == 0:
		h12 = 12
	return "Day %d  %02d:%02d %s" % [day, h12, m, suffix]


func to_dict() -> Dictionary:
	return {"day": day, "minute_of_day": minute_of_day}


func from_dict(data: Dictionary) -> void:
	if data.is_empty():
		return
	set_time(int(data.get("day", 1)), int(data.get("minute_of_day", 450)))
