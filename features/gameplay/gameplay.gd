extends Node2D
## M0 placeholder gameplay scene: proves the cycle, HUD wiring and pause flow
## without implementing any game rule.

@onready var _clock_label: Label = $HUD/ClockLabel
@onready var _phase_label: Label = $HUD/PhaseLabel
@onready var _pause_menu: CanvasLayer = $PauseMenu


func _ready() -> void:
	if not GameClock.running:
		GameClock.start(GameState.day)
	Events.clock_ticked.connect(_on_clock_ticked)
	Events.phase_changed.connect(_on_phase_changed)
	_on_clock_ticked(GameClock.minute_of_day())
	_on_phase_changed(int(GameClock.cycle.phase()))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	if paused:
		_pause_menu.open()
	else:
		_pause_menu.close()
	Events.game_paused.emit(paused)


func _on_clock_ticked(_minute_of_day: int) -> void:
	_clock_label.text = GameClock.time_string()


func _on_phase_changed(phase: int) -> void:
	_phase_label.text = "Night" if phase == DayCycle.Phase.NIGHT else "Day"
	_phase_label.modulate = (
		Color(0.55, 0.65, 1.0) if phase == DayCycle.Phase.NIGHT else Color(1, 0.9, 0.7)
	)
