extends Node
## Development tool: renders a scene windowed, saves a PNG and quits.
## Usage: godot --path . res://tools/capture_scene.tscn

@export var scene_path: String = "res://features/sandbox/lighting_sandbox.tscn"
@export var output_path: String = "user://sandbox.png"

var _frames := 0


func _ready() -> void:
	var packed: PackedScene = load(scene_path)
	if packed == null:
		printerr("capture_scene: cannot load %s" % scene_path)
		get_tree().quit(1)
		return
	add_child(packed.instantiate())


func _process(_delta: float) -> void:
	_frames += 1
	if _frames < 12:
		return
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(output_path)
	if error != OK:
		printerr("capture_scene: failed to save %s (%d)" % [output_path, error])
		get_tree().quit(1)
		return
	print("capture_scene: saved %s" % ProjectSettings.globalize_path(output_path))
	get_tree().quit(0)
