extends Node
## Player preferences, persisted separately from save slots.

const SETTINGS_PATH := "user://settings.json"

const DEFAULTS := {
	"text_scale": 1.0,
	"reduced_flashing": false,
	"screen_shake": true,
	"language": "en",
}

var values: Dictionary = {}


func _ready() -> void:
	values = DEFAULTS.duplicate(true)
	_load()


func get_value(key: String, fallback: Variant = null) -> Variant:
	return values.get(key, fallback)


func set_value(key: String, value: Variant) -> void:
	values[key] = value
	_save()
	Events.settings_changed.emit()


func reset() -> void:
	values = DEFAULTS.duplicate(true)
	_save()
	Events.settings_changed.emit()


func _load() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		for key: Variant in parsed:
			values[str(key)] = parsed[key]


func _save() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Settings: cannot write %s" % SETTINGS_PATH)
		return
	file.store_string(JSON.stringify(values, "\t"))
	file.close()
