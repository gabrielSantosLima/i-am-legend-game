extends Node
## Logic-free signal hub. Systems emit and subscribe; nothing is computed here.

signal game_started
signal game_paused(paused: bool)
signal game_saved(slot: int)
signal game_loaded(slot: int)
signal scene_changed(scene_path: String)

signal day_started(day: int)
signal night_started(day: int)
signal night_survived(day: int)
signal clock_ticked(minute_of_day: int)
signal phase_changed(phase: int)

signal resource_changed(resource_id: String, amount: int)
signal inventory_changed(item_id: String, amount: int)
signal fortification_changed(opening_id: String, tier: int)
signal power_changed(has_power: bool)
signal research_completed(research_id: String)
signal ability_unlocked(ability_id: String)
signal player_health_changed(current: int, maximum: int)

signal objective_changed(text: String)
signal objective_target_changed(x: float)
signal interaction_prompt_changed(text: String)
signal repair_progress_changed(progress: float)
signal research_progress_changed(progress: float)

signal settings_changed
