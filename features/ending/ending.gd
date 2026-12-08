extends Node2D
## Finale: the cell, Ruth's letter and the title card.

const MAIN_MENU := "res://features/ui/main_menu/main_menu.tscn"

var _stage := 0
var _text: Label
var _hint: Label
var _panel: ColorRect
var _title: Label


func _ready() -> void:
	_build_background()
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.03, 0.55)
	root.add_child(dim)

	_panel = ColorRect.new()
	_panel.position = Vector2(120, 80)
	_panel.size = Vector2(400, 200)
	_panel.color = Color(0.03, 0.035, 0.05, 0.94)
	root.add_child(_panel)
	var border := ColorRect.new()
	border.position = Vector2(120, 80)
	border.size = Vector2(400, 2)
	border.color = Color("4a4f5c")
	root.add_child(border)

	_text = Label.new()
	_text.position = Vector2(140, 104)
	_text.size = Vector2(360, 150)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.add_theme_font_size_override("font_size", 16)
	_text.add_theme_color_override("font_color", Color("c9ced6"))
	root.add_child(_text)

	_title = Label.new()
	_title.position = Vector2(80, 300)
	_title.size = Vector2(480, 40)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 28)
	_title.add_theme_color_override("font_color", Color("efc9a3"))
	root.add_child(_title)

	_hint = Label.new()
	_hint.position = Vector2(160, 330)
	_hint.size = Vector2(320, 20)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 12)
	_hint.add_theme_color_override("font_color", Color("6d7480"))
	root.add_child(_hint)

	_text.text = "The cell is cold. Ruth's letter is folded in your pocket."
	_hint.text = "E  read the letter"


func _build_background() -> void:
	var wall := Sprite2D.new()
	wall.texture = load("res://assets/environment/tiles/tile_prison_wall_01.png")
	wall.centered = false
	wall.region_enabled = true
	wall.region_rect = Rect2(0, 0, 640, 300)
	wall.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(wall)
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = load("res://assets/environment/tiles/tile_prison_floor_01.png")
	floor_sprite.centered = false
	floor_sprite.region_enabled = true
	floor_sprite.region_rect = Rect2(0, 0, 640, 60)
	floor_sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	floor_sprite.position = Vector2(0, 300)
	add_child(floor_sprite)
	for x in [420.0, 470.0]:
		var bars := Sprite2D.new()
		bars.texture = load("res://assets/environment/props/prison_bars.png")
		bars.centered = false
		bars.position = Vector2(x, 200)
		add_child(bars)
	var bed := Sprite2D.new()
	bed.texture = load("res://assets/environment/props/prison_bed.png")
	bed.centered = false
	bed.position = Vector2(80, 276)
	add_child(bed)


func _unhandled_input(event: InputEvent) -> void:
	if not (event.is_action_pressed("interact") or event.is_action_pressed("jump")):
		return
	get_viewport().set_input_as_handled()
	if _stage == 0:
		_stage = 1
		_text.text = (
			"Robert, I am sorry. They are not monsters; they are people who learned "
			+ "to live with the germ. The pills are for you, so it ends without a show. "
			+ "Do not look for me."
		)
		_hint.text = "E  close the letter"
	elif _stage == 1:
		_stage = 2
		_text.text = ""
		_title.text = "I Am Legend"
		_hint.text = "E  return to the menu"
	else:
		Router.goto(MAIN_MENU)
