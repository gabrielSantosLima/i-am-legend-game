class_name DayCycle
extends RefCounted
## Pure time-of-day rules. No nodes, no signals, no engine state.

enum Phase { DAY, NIGHT }

const DAY_START_MINUTES := 6 * 60
const DUSK_MINUTES := 18 * 60
const DAWN_MINUTES := 4 * 60
const CYCLE_END_MINUTES := 24 * 60 + DAWN_MINUTES

var day_seconds: float
var night_seconds: float
var minutes: float = DAY_START_MINUTES
var day_index: int = 1


func _init(p_day_seconds: float = 600.0, p_night_seconds: float = 360.0) -> void:
	day_seconds = maxf(p_day_seconds, 1.0)
	night_seconds = maxf(p_night_seconds, 1.0)


func reset() -> void:
	minutes = DAY_START_MINUTES


func phase() -> Phase:
	return Phase.NIGHT if is_night() else Phase.DAY


func is_night() -> bool:
	return minutes >= DUSK_MINUTES


func advance(delta_seconds: float) -> bool:
	if delta_seconds <= 0.0:
		return false
	minutes += delta_seconds * _minutes_per_second()
	if minutes < CYCLE_END_MINUTES:
		return false
	minutes = DAY_START_MINUTES
	day_index += 1
	return true


func phase_progress() -> float:
	if is_night():
		return clampf((minutes - DUSK_MINUTES) / float(CYCLE_END_MINUTES - DUSK_MINUTES), 0.0, 1.0)
	return clampf((minutes - DAY_START_MINUTES) / float(DUSK_MINUTES - DAY_START_MINUTES), 0.0, 1.0)


func time_string() -> String:
	var total := int(minutes)
	var hour := (total / 60) % 24
	var minute := total % 60
	return "%02d:%02d" % [hour, minute]


func _minutes_per_second() -> float:
	if is_night():
		return float(CYCLE_END_MINUTES - DUSK_MINUTES) / night_seconds
	return float(DUSK_MINUTES - DAY_START_MINUTES) / day_seconds
