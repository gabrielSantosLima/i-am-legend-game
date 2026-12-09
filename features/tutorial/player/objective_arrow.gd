extends Node2D
## Points toward the current objective while it is out of reach.

const COLOR := Color(1.0, 0.84, 0.2)
const REACH := 48.0

var _target := NAN


func _ready() -> void:
	position = Vector2(0, -78)
	z_index = 5
	Events.objective_target_changed.connect(_on_target_changed)


func _process(_delta: float) -> void:
	queue_redraw()


func _on_target_changed(x: float) -> void:
	_target = x


func _draw() -> void:
	if is_nan(_target):
		return
	var offset := _target - global_position.x
	if absf(offset) < REACH:
		return
	var direction := signf(offset)
	var tip := Vector2(direction * 10.0, 0.0)
	var base_top := Vector2(-direction * 6.0, -7.0)
	var base_bottom := Vector2(-direction * 6.0, 7.0)
	draw_colored_polygon(PackedVector2Array([tip, base_top, base_bottom]), COLOR)
