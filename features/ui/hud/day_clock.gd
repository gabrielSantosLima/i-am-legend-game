extends Control
## Don't Starve-style segmented day clock with a Deliverance-like metal frame.

const SEGMENTS := 16
const DAY_SEGMENTS := 10
const DUSK_SEGMENTS := 1

const COL_DAY := Color("ffc46b")
const COL_DUSK := Color("c0433f")
const COL_NIGHT := Color("2b3a52")
const COL_FRAME := Color("4a4f5c")


func _ready() -> void:
	custom_minimum_size = Vector2(96, 96)
	size = Vector2(96, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.clock_ticked.connect(_on_tick)
	queue_redraw()


func _on_tick(_minute: int) -> void:
	queue_redraw()


func _draw() -> void:
	var center := Vector2(48, 48)
	draw_circle(center, 47, Color("0e1118"))
	draw_circle(center, 45, Color("151a24"))
	draw_arc(center, 46, 0.0, TAU, 64, COL_FRAME, 2)

	for index in range(SEGMENTS):
		var start := -PI / 2.0 + TAU * float(index) / SEGMENTS
		var end := -PI / 2.0 + TAU * float(index + 1) / SEGMENTS
		var color := _segment_color(index)
		draw_arc(center, 38, start + 0.035, end - 0.035, 6, color, 9)

	for index in range(SEGMENTS):
		var angle := -PI / 2.0 + TAU * float(index) / SEGMENTS
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * 43.0, center + direction * 47.0, COL_FRAME, 1)

	var progress := clampf((GameClock.minute_of_day() - 360.0) / 1320.0, 0.0, 1.0)
	var hand_angle := -PI / 2.0 + TAU * progress
	var hand_direction := Vector2(cos(hand_angle), sin(hand_angle))
	draw_line(center, center + hand_direction * 31.0, Color("efc9a3"), 2)
	draw_circle(center + hand_direction * 31.0, 2, Color("efc9a3"))

	draw_circle(center, 10, Color("0e1118"))
	draw_arc(center, 10, 0.0, TAU, 24, COL_FRAME, 1)
	if GameClock.is_night():
		draw_circle(center, 7, Color("c6dbe3"))
		draw_circle(center + Vector2(3, -2), 6, Color("0e1118"))
	else:
		draw_circle(center, 5, Color("f09a3e"))
		for index in range(4):
			var angle := TAU * float(index) / 4.0
			var direction := Vector2(cos(angle), sin(angle))
			draw_line(center + direction * 7.0, center + direction * 9.0, Color("ffc46b"), 1)


func _segment_color(index: int) -> Color:
	if index < DAY_SEGMENTS:
		return COL_DAY
	if index < DAY_SEGMENTS + DUSK_SEGMENTS:
		return COL_DUSK
	return COL_NIGHT
