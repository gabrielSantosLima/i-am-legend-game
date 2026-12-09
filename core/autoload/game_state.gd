extends Node
## Persistent state for the current run. Pure data plus serialization; it never
## references scenes and never computes game rules.

const SAVE_VERSION := 1

var day: int = 1
var resources: Dictionary = {}
var inventory: Dictionary = {}
var fortifications: Dictionary = {}
var research: Dictionary = {}
var flags: Dictionary = {}


func _ready() -> void:
	new_game()


func new_game() -> void:
	day = 1
	resources = {
		"wood": 0,
		"stone": 0,
		"iron": 0,
		"fuel": 0,
		"stakes": 0,
	}
	inventory = {}
	fortifications = {}
	research = {}
	flags = {}


func add_resource(resource_id: String, amount: int) -> void:
	if amount == 0:
		return
	resources[resource_id] = maxi(int(resources.get(resource_id, 0)) + amount, 0)
	Events.resource_changed.emit(resource_id, resources[resource_id])


func resource_amount(resource_id: String) -> int:
	return int(resources.get(resource_id, 0))


func has_resources(cost: Dictionary) -> bool:
	for resource_id: String in cost:
		if resource_amount(resource_id) < int(cost[resource_id]):
			return false
	return true


func spend_resources(cost: Dictionary) -> bool:
	if not has_resources(cost):
		return false
	for resource_id: String in cost:
		add_resource(resource_id, -int(cost[resource_id]))
	return true


func set_fortification(opening_id: String, tier: int) -> void:
	fortifications[opening_id] = tier
	Events.fortification_changed.emit(opening_id, tier)


func fortification_tier(opening_id: String) -> int:
	return int(fortifications.get(opening_id, 0))


func complete_research(research_id: String) -> void:
	research[research_id] = true
	Events.research_completed.emit(research_id)


func is_researched(research_id: String) -> bool:
	return bool(research.get(research_id, false))


func set_flag(flag_id: String, value: Variant = true) -> void:
	flags[flag_id] = value


func get_flag(flag_id: String, default_value: Variant = false) -> Variant:
	return flags.get(flag_id, default_value)


func remember_exit_x(scene_path: String, x: float) -> void:
	set_flag("exit_x:" + scene_path, x)


func exit_x(scene_path: String) -> float:
	return float(get_flag("exit_x:" + scene_path, -1.0))


func snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"day": day,
		"resources": resources.duplicate(true),
		"inventory": inventory.duplicate(true),
		"fortifications": fortifications.duplicate(true),
		"research": research.duplicate(true),
		"flags": flags.duplicate(true),
	}


func restore(data: Dictionary) -> bool:
	if data.is_empty():
		return false
	day = int(data.get("day", 1))
	resources = _string_keys(data.get("resources", {}))
	inventory = _string_keys(data.get("inventory", {}))
	fortifications = _string_keys(data.get("fortifications", {}))
	research = _string_keys(data.get("research", {}))
	flags = data.get("flags", {}).duplicate(true)
	return true


func to_json() -> String:
	return JSON.stringify(snapshot())


func from_json(text: String) -> bool:
	var parsed: Variant = JSON.parse_string(text)
	if parsed is not Dictionary:
		return false
	return restore(parsed)


func _string_keys(source: Variant) -> Dictionary:
	var result: Dictionary = {}
	if source is Dictionary:
		for key: Variant in source:
			result[str(key)] = source[key]
	return result
