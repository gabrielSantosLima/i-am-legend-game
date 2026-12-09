extends Node
## Drives one day/night cycle. Time rules live in DayCycle; this node owns the
## real-time tick, pause behavior and the signals other systems listen to.

const DEFAULT_DAY_SECONDS := 300.0
const DEFAULT_NIGHT_SECONDS := 360.0

var cycle: DayCycle
var running := false

var _last_minute := -1
var _last_phase := -1


func _ready() -> void:
	cycle = DayCycle.new(DEFAULT_DAY_SECONDS, DEFAULT_NIGHT_SECONDS)


func _process(delta: float) -> void:
	if not running:
		return
	var previous_phase := cycle.phase()
	var reached_dawn := cycle.advance(delta)
	_after_advance(previous_phase, reached_dawn)


func start(day: int = 1) -> void:
	cycle.day_index = day
	cycle.reset()
	running = true
	_last_minute = -1
	_last_phase = -1
	_after_advance(int(cycle.phase()), false)
	Events.day_started.emit(cycle.day_index)


func stop() -> void:
	running = false


func set_speed(day_seconds: float, night_seconds: float) -> void:
	cycle.day_seconds = maxf(day_seconds, 1.0)
	cycle.night_seconds = maxf(night_seconds, 1.0)


func time_string() -> String:
	return cycle.time_string()


func minute_of_day() -> int:
	return int(cycle.minutes)


func is_night() -> bool:
	return cycle.is_night()


func snapshot() -> Dictionary:
	return {"day": cycle.day_index, "minutes": cycle.minutes}


func restore(data: Dictionary) -> void:
	cycle.day_index = int(data.get("day", 1))
	cycle.minutes = float(data.get("minutes", DayCycle.DAY_START_MINUTES))
	running = false
	_after_advance(int(cycle.phase()), false)


func _after_advance(previous_phase: int, reached_dawn: bool) -> void:
	var current_phase := int(cycle.phase())
	if _last_phase == -1:
		_last_phase = current_phase
	if current_phase != _last_phase:
		_last_phase = current_phase
		Events.phase_changed.emit(current_phase)
		if current_phase == DayCycle.Phase.NIGHT:
			Events.night_started.emit(cycle.day_index)
	var minute := minute_of_day()
	if minute != _last_minute:
		_last_minute = minute
		Events.clock_ticked.emit(minute)
	if reached_dawn:
		Events.night_survived.emit(cycle.day_index - 1)
		Events.day_started.emit(cycle.day_index)
	elif previous_phase == DayCycle.Phase.DAY and current_phase == DayCycle.Phase.DAY:
		pass
