extends SceneTree
## One-time project setup: writes the input map into project.godot.
## Run with: godot --headless --path . --script tools/configure_input_map.gd

const ACTIONS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"run": [KEY_SHIFT],
	"jump": [KEY_SPACE],
	"interact": [KEY_E, KEY_W],
	"repair": [KEY_F],
	"ability_cross": [KEY_1],
	"ability_garlic": [KEY_2],
	"ability_vampiris": [KEY_3],
	"inventory": [KEY_I],
	"pause": [KEY_ESCAPE],
}


func _initialize() -> void:
	for action: String in ACTIONS:
		var events: Array[InputEvent] = []
		for key: Key in ACTIONS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			events.append(event)
		ProjectSettings.set_setting("input/%s" % action, {"deadzone": 0.2, "events": events})
	var attack := InputEventMouseButton.new()
	attack.button_index = MOUSE_BUTTON_LEFT
	ProjectSettings.set_setting("input/attack", {"deadzone": 0.2, "events": [attack]})
	var error := ProjectSettings.save()
	if error != OK:
		printerr("Failed to save project settings: %d" % error)
		quit(1)
		return
	print("Input map written to project.godot")
	quit(0)
