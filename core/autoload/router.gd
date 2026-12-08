extends Node
## Owns scene transitions. Features ask Router for a destination; they never
## call SceneTree.change_scene_to_file directly.

const FADE_SECONDS := 0.25

var current_scene_path := ""

var _fade_rect: ColorRect
var _busy := false


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.02, 0.02, 0.03, 1.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.modulate.a = 0.0
	layer.add_child(_fade_rect)


func goto(scene_path: String) -> bool:
	if _busy:
		return false
	if not ResourceLoader.exists(scene_path):
		push_error("Router: scene not found: %s" % scene_path)
		return false
	_busy = true
	await _fade_to(1.0)
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Router: failed to change scene to %s (error %d)" % [scene_path, error])
		await _fade_to(0.0)
		_busy = false
		return false
	await get_tree().process_frame
	await get_tree().process_frame
	current_scene_path = scene_path
	Events.scene_changed.emit(scene_path)
	await _fade_to(0.0)
	_busy = false
	return true


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade_rect, "modulate:a", alpha, FADE_SECONDS)
	await tween.finished
