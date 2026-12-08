extends Node
## Versioned save slots in user://. Writes are staged to a temporary file and
## renamed, so an interrupted save never corrupts an existing slot.

const SAVE_DIR := "user://saves"
const SLOT_COUNT := 3
const FORMAT_VERSION := 1


func save_game(slot: int) -> bool:
	if slot < 1 or slot > SLOT_COUNT:
		push_error("SaveService: invalid slot %d" % slot)
		return false
	_ensure_dir()
	var payload := {
		"format": FORMAT_VERSION,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"state": GameState.snapshot(),
		"clock": GameClock.snapshot(),
	}
	var path := _slot_path(slot)
	var temp_path := path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveService: cannot write %s" % temp_path)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	var absolute_temp := ProjectSettings.globalize_path(temp_path)
	var absolute_path := ProjectSettings.globalize_path(path)
	DirAccess.remove_absolute(absolute_path)
	if DirAccess.rename_absolute(absolute_temp, absolute_path) != OK:
		push_error("SaveService: cannot commit %s" % path)
		return false
	Events.game_saved.emit(slot)
	return true


func load_game(slot: int) -> bool:
	var data := _read_slot(slot)
	if data.is_empty():
		return false
	if not data.has("state") or not data.has("clock"):
		push_error("SaveService: slot %d is incomplete" % slot)
		return false
	GameState.restore(data["state"])
	GameClock.restore(data["clock"])
	Events.game_loaded.emit(slot)
	return true


func delete_slot(slot: int) -> bool:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return true


func has_slot(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


func list_slots() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for slot in range(1, SLOT_COUNT + 1):
		var entry := {"slot": slot, "exists": has_slot(slot)}
		if entry["exists"]:
			var data := _read_slot(slot)
			entry["saved_at"] = data.get("saved_at", "")
			entry["day"] = int(data.get("state", {}).get("day", 1))
		result.append(entry)
	return result


func _read_slot(slot: int) -> Dictionary:
	if slot < 1 or slot > SLOT_COUNT:
		return {}
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed
	return {}


func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func _ensure_dir() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
