extends Node2D
## Sandbox: verifies the master palette and the pixel font in one screen.

const COLORS: Array[String] = [
	"07080C",
	"0E1118",
	"151A24",
	"242C3A",
	"2B3A52",
	"3A506B",
	"4C6A86",
	"93B4C4",
	"C6DBE3",
	"2A1C14",
	"3D2A1C",
	"5A3D26",
	"7A5533",
	"8A5A4A",
	"9C7145",
	"C49A63",
	"D96B2B",
	"F09A3E",
	"FFC46B",
	"5A1F24",
	"8A2B2F",
	"C0433F",
	"E06A5A",
	"55613A",
	"3C5B3A",
	"6F8A55",
	"4A4F5C",
	"6D7480",
	"9AA1AD",
	"C9CED6",
	"B07A5C",
	"EFC9A3"
]
const CELL := 76
const SWATCH := 64


func _ready() -> void:
	var title := Label.new()
	title.text = "Master palette - 32 colors"
	title.position = Vector2(16, 10)
	add_child(title)
	for index in range(COLORS.size()):
		var color_rect := ColorRect.new()
		color_rect.color = Color(COLORS[index])
		color_rect.position = Vector2(16 + (index % 8) * CELL, 40 + (index / 8) * CELL)
		color_rect.size = Vector2(SWATCH, SWATCH)
		add_child(color_rect)
		var label := Label.new()
		label.text = "%02d" % index
		label.position = color_rect.position + Vector2(3, 2)
		var value := Color(COLORS[index])
		label.modulate = Color(1, 1, 1) if value.get_luminance() < 0.45 else Color(0, 0, 0)
		add_child(label)
