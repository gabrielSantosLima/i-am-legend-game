extends CanvasLayer
## HUD: segmented clock, objective, resources, quick slots, inventory and repair bar.

const TEXT := Color("c9ced6")
const ACCENT := Color("efc9a3")
const DIM := Color("93b4c4")
const BORDER := Color("4a4f5c")
const PANEL := Color("0e1118")
const SLOT := Color("151a24")

const QUICK_SLOTS := ["wood", "stakes"]
const ITEMS := {
	"wood": ["Wood", "icon_wood"],
	"stone": ["Stone", "icon_stone"],
	"iron": ["Iron", "icon_iron"],
	"fuel": ["Fuel", "icon_fuel"],
	"stakes": ["Stake", "icon_stake"],
	"cross": ["Cross", "icon_cross"],
	"garlic": ["Garlic", "icon_garlic"],
	"garlic_bomb": ["Garlic bomb", "icon_garlic_bomb"],
	"key": ["Library key", "icon_key"],
	"book": ["Book", "icon_book"],
	"letter": ["Letter", "icon_letter"],
	"pills": ["Pills", "icon_pills"],
	"medical": ["Medical kit", "icon_medical"],
	"flashlight": ["Flashlight", "icon_flashlight"],
	"battery": ["Battery", "icon_battery"],
	"candle": ["Candle", "icon_candle"],
}

var _root: Control
var _phase_label: Label
var _objective_label: Label
var _wood_label: Label
var _fuel_label: Label
var _power_label: Label
var _health_fill: TextureRect
var _time_label: Label
var _day_label: Label
var _prompt_panel: ColorRect
var _prompt_label: Label
var _repair_panel: ColorRect
var _repair_fill: ColorRect
var _research_panel: ColorRect
var _research_fill: ColorRect
var _ability_icons: Dictionary = {}
var _fade: ColorRect
var _quick_icons: Array[TextureRect] = []
var _quick_counts: Array[Label] = []
var _inventory_root: Control
var _inventory_grid: GridContainer
var _inventory_open := false


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build()
	Events.clock_ticked.connect(_on_clock_ticked)
	Events.phase_changed.connect(_on_phase_changed)
	Events.resource_changed.connect(_on_resource_changed)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.objective_changed.connect(_on_objective_changed)
	Events.interaction_prompt_changed.connect(_on_prompt_changed)
	Events.repair_progress_changed.connect(_on_repair_progress_changed)
	Events.player_health_changed.connect(_on_health_changed)
	Events.power_changed.connect(_on_power_changed)
	Events.research_progress_changed.connect(_on_research_progress_changed)
	Events.ability_unlocked.connect(_on_ability_unlocked)
	_on_clock_ticked(GameClock.minute_of_day())
	_on_phase_changed(int(GameClock.cycle.phase()))
	_on_resource_changed("wood", GameState.resource_amount("wood"))
	_on_health_changed(100, 100)
	_on_power_changed(false)
	_on_prompt_changed("")
	_on_repair_progress_changed(0.0)
	_refresh_quick_slots()
	_fade_in()


func _build() -> void:
	var vignette := TextureRect.new()
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.texture = load("res://assets/fx/vignette.png")
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(vignette)

	var bottom_bar := ColorRect.new()
	bottom_bar.position = Vector2(0, 302)
	bottom_bar.size = Vector2(640, 58)
	bottom_bar.color = Color(0.03, 0.035, 0.05, 0.92)
	bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bottom_bar)
	var bar_edge := ColorRect.new()
	bar_edge.position = Vector2(0, 302)
	bar_edge.size = Vector2(640, 1)
	bar_edge.color = Color(0.29, 0.31, 0.36, 0.9)
	bar_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bar_edge)

	var clock := Control.new()
	clock.set_script(load("res://features/ui/hud/day_clock.gd"))
	clock.position = Vector2(532, 4)
	_root.add_child(clock)
	_time_label = _label(
		"06:00", Vector2(528, 100), Vector2(104, 16), 14, TEXT, HORIZONTAL_ALIGNMENT_CENTER
	)
	_day_label = _label(
		"Day 1", Vector2(528, 116), Vector2(104, 14), 11, DIM, HORIZONTAL_ALIGNMENT_CENTER
	)

	_phase_label = _label(
		"Day phase", Vector2(20, 12), Vector2(120, 24), 16, DIM, HORIZONTAL_ALIGNMENT_LEFT
	)

	var objective_bg := ColorRect.new()
	objective_bg.position = Vector2(150, 10)
	objective_bg.size = Vector2(320, 26)
	objective_bg.color = Color(0.03, 0.035, 0.05, 0.82)
	objective_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(objective_bg)
	_objective_label = _label(
		"", Vector2(156, 13), Vector2(308, 20), 14, ACCENT, HORIZONTAL_ALIGNMENT_CENTER
	)

	var wood_icon := TextureRect.new()
	wood_icon.texture = load("res://assets/ui/icons/icon_wood.png")
	wood_icon.position = Vector2(18, 326)
	wood_icon.size = Vector2(16, 16)
	wood_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(wood_icon)
	_wood_label = _label(
		"0", Vector2(38, 323), Vector2(60, 20), 16, TEXT, HORIZONTAL_ALIGNMENT_LEFT
	)

	var fuel_icon := TextureRect.new()
	fuel_icon.texture = load("res://assets/ui/icons/icon_fuel.png")
	fuel_icon.position = Vector2(92, 326)
	fuel_icon.size = Vector2(16, 16)
	fuel_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(fuel_icon)
	_fuel_label = _label(
		"0", Vector2(112, 323), Vector2(32, 20), 16, TEXT, HORIZONTAL_ALIGNMENT_LEFT
	)
	_power_label = _label(
		"Power: off", Vector2(18, 306), Vector2(120, 14), 11, DIM, HORIZONTAL_ALIGNMENT_LEFT
	)

	var health_frame := TextureRect.new()
	health_frame.texture = load("res://assets/ui/hud/health_frame.png")
	health_frame.position = Vector2(18, 40)
	health_frame.size = Vector2(64, 10)
	health_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(health_frame)
	_health_fill = TextureRect.new()
	_health_fill.texture = load("res://assets/ui/hud/health_fill.png")
	_health_fill.position = Vector2(20, 42)
	_health_fill.size = Vector2(60, 6)
	_health_fill.stretch_mode = TextureRect.STRETCH_SCALE
	_health_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_health_fill)

	for index in range(2):
		var slot := _make_slot(Vector2(30, 30))
		slot.position = Vector2(276 + index * 36, 314)
		_root.add_child(slot)
		var icon := TextureRect.new()
		icon.position = Vector2(7, 5)
		icon.size = Vector2(16, 16)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		_quick_icons.append(icon)
		var count := _label(
			"0", Vector2(2, 18), Vector2(26, 10), 10, TEXT, HORIZONTAL_ALIGNMENT_RIGHT
		)
		count.reparent(slot)
		count.position = Vector2(2, 18)
		_quick_counts.append(count)

	_prompt_panel = ColorRect.new()
	_prompt_panel.position = Vector2(190, 44)
	_prompt_panel.size = Vector2(260, 22)
	_prompt_panel.color = Color(0.03, 0.035, 0.05, 0.9)
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_prompt_panel)
	_prompt_label = _label(
		"", Vector2(194, 47), Vector2(252, 18), 14, TEXT, HORIZONTAL_ALIGNMENT_CENTER
	)
	_prompt_panel.visible = false

	_repair_panel = ColorRect.new()
	_repair_panel.position = Vector2(220, 68)
	_repair_panel.size = Vector2(200, 14)
	_repair_panel.color = Color(0.03, 0.035, 0.05, 0.92)
	_repair_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_repair_panel)
	_repair_fill = ColorRect.new()
	_repair_fill.position = Vector2(2, 2)
	_repair_fill.size = Vector2(0, 10)
	_repair_fill.color = Color("d96b2b")
	_repair_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_repair_panel.add_child(_repair_fill)
	_repair_panel.visible = false

	_research_panel = ColorRect.new()
	_research_panel.position = Vector2(220, 84)
	_research_panel.size = Vector2(200, 12)
	_research_panel.color = Color(0.03, 0.035, 0.05, 0.92)
	_research_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_research_panel)
	_research_fill = ColorRect.new()
	_research_fill.position = Vector2(2, 2)
	_research_fill.size = Vector2(0, 8)
	_research_fill.color = Color("6f8a55")
	_research_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_research_panel.add_child(_research_fill)
	_research_panel.visible = false

	var ability_names := ["cross", "garlic", "vampiris"]
	for index in range(ability_names.size()):
		var ability := str(ability_names[index])
		var icon := TextureRect.new()
		icon.texture = load("res://assets/ui/icons/ability_%s.png" % ability)
		icon.position = Vector2(150 + index * 28, 318)
		icon.size = Vector2(24, 24)
		icon.modulate = (
			Color(1, 1, 1, 1) if GameState.is_researched(ability) else Color(1, 1, 1, 0.25)
		)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(icon)
		_ability_icons[ability] = icon

	_label(
		"A/D move  Shift run  Space jump  E collect  F repair  I inventory  1/2/3 abilities",
		Vector2(96, 344),
		Vector2(524, 14),
		10,
		Color("93b4c4"),
		HORIZONTAL_ALIGNMENT_RIGHT
	)

	_build_inventory()

	_fade = ColorRect.new()
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0.02, 0.02, 0.03, 1.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade)


func _build_inventory() -> void:
	_inventory_root = Control.new()
	_inventory_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inventory_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inventory_root.visible = false
	_root.add_child(_inventory_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.68)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inventory_root.add_child(dim)

	var panel_bg := ColorRect.new()
	panel_bg.position = Vector2(150, 52)
	panel_bg.size = Vector2(340, 268)
	panel_bg.color = PANEL
	_inventory_root.add_child(panel_bg)
	_border(panel_bg.get_parent(), Rect2(150, 52, 340, 268), BORDER)

	var title := _label(
		"INVENTORY", Vector2(166, 62), Vector2(240, 22), 18, ACCENT, HORIZONTAL_ALIGNMENT_LEFT
	)
	title.reparent(_inventory_root)
	title.position = Vector2(166, 62)
	var hint := _label(
		"I / Esc to close", Vector2(166, 296), Vector2(300, 16), 11, DIM, HORIZONTAL_ALIGNMENT_LEFT
	)
	hint.reparent(_inventory_root)
	hint.position = Vector2(166, 296)

	_inventory_grid = GridContainer.new()
	_inventory_grid.columns = 5
	_inventory_grid.position = Vector2(166, 92)
	_inventory_grid.add_theme_constant_override("h_separation", 6)
	_inventory_grid.add_theme_constant_override("v_separation", 6)
	_inventory_root.add_child(_inventory_grid)


func _border(parent: Node, rect: Rect2, color: Color) -> void:
	var top := ColorRect.new()
	top.position = rect.position
	top.size = Vector2(rect.size.x, 1)
	top.color = color
	parent.add_child(top)
	var bottom := ColorRect.new()
	bottom.position = rect.position + Vector2(0, rect.size.y - 1)
	bottom.size = Vector2(rect.size.x, 1)
	bottom.color = color
	parent.add_child(bottom)
	var left := ColorRect.new()
	left.position = rect.position
	left.size = Vector2(1, rect.size.y)
	left.color = color
	parent.add_child(left)
	var right := ColorRect.new()
	right.position = rect.position + Vector2(rect.size.x - 1, 0)
	right.size = Vector2(1, rect.size.y)
	right.color = color
	parent.add_child(right)


func _make_slot(size: Vector2) -> Control:
	var slot := Control.new()
	slot.custom_minimum_size = size
	slot.size = size
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background := ColorRect.new()
	background.size = size
	background.color = SLOT
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(background)
	var top := ColorRect.new()
	top.size = Vector2(size.x, 1)
	top.color = BORDER
	slot.add_child(top)
	var bottom := ColorRect.new()
	bottom.position = Vector2(0, size.y - 1)
	bottom.size = Vector2(size.x, 1)
	bottom.color = BORDER
	slot.add_child(bottom)
	var left := ColorRect.new()
	left.size = Vector2(1, size.y)
	left.color = BORDER
	slot.add_child(left)
	var right := ColorRect.new()
	right.position = Vector2(size.x - 1, 0)
	right.size = Vector2(1, size.y)
	right.color = BORDER
	slot.add_child(right)
	return slot


func _label(
	text: String, position: Vector2, size: Vector2, font_size: int, color: Color, align: int
) -> Label:
	var label := Label.new()
	label.text = text
	label.position = position
	label.size = size
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(label)
	return label


func _fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 0.0, 1.2)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if _inventory_open:
			_close_inventory()
		elif not get_tree().paused:
			_open_inventory()
		get_viewport().set_input_as_handled()
	elif _inventory_open and event.is_action_pressed("pause"):
		_close_inventory()
		get_viewport().set_input_as_handled()


func _open_inventory() -> void:
	_inventory_open = true
	_inventory_root.visible = true
	get_tree().paused = true
	_refresh_inventory()


func _close_inventory() -> void:
	_inventory_open = false
	_inventory_root.visible = false
	get_tree().paused = false


func _item_count(item_id: String) -> int:
	return int(GameState.resources.get(item_id, 0)) + int(GameState.inventory.get(item_id, 0))


func _visible_items() -> Array[String]:
	var result: Array[String] = []
	for item_id: String in ITEMS:
		if _item_count(item_id) > 0:
			result.append(item_id)
	result.sort()
	return result


func _refresh_inventory() -> void:
	for child: Node in _inventory_grid.get_children():
		child.queue_free()
	var visible_items := _visible_items()
	for index in range(20):
		var slot := _make_slot(Vector2(58, 44))
		_inventory_grid.add_child(slot)
		if index >= visible_items.size():
			continue
		var item_id := visible_items[index]
		var info: Array = ITEMS[item_id]
		var icon := TextureRect.new()
		icon.texture = load("res://assets/ui/icons/%s.png" % str(info[1]))
		icon.position = Vector2(4, 4)
		icon.size = Vector2(16, 16)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		var name := _label(
			str(info[0]), Vector2(4, 24), Vector2(50, 12), 9, TEXT, HORIZONTAL_ALIGNMENT_LEFT
		)
		name.reparent(slot)
		name.position = Vector2(4, 24)
		var count := _label(
			str(_item_count(item_id)),
			Vector2(38, 2),
			Vector2(16, 12),
			10,
			ACCENT,
			HORIZONTAL_ALIGNMENT_RIGHT
		)
		count.reparent(slot)
		count.position = Vector2(38, 2)


func _refresh_quick_slots() -> void:
	for index in range(_quick_icons.size()):
		var item_id := str(QUICK_SLOTS[index])
		var info: Array = ITEMS.get(item_id, ["", "icon_wood"])
		_quick_icons[index].texture = load("res://assets/ui/icons/%s.png" % str(info[1]))
		_quick_counts[index].text = str(_item_count(item_id))


func _on_clock_ticked(_minute: int) -> void:
	_time_label.text = GameClock.time_string()
	_day_label.text = "Day %d" % GameClock.cycle.day_index


func _on_phase_changed(phase: int) -> void:
	var night := phase == DayCycle.Phase.NIGHT
	_phase_label.text = "Night" if night else "Day phase"
	_phase_label.add_theme_color_override(
		"font_color", Color("93b4c4") if night else Color("efc9a3")
	)
	_day_label.text = "Day %d" % GameClock.cycle.day_index


func _on_resource_changed(resource_id: String, amount: int) -> void:
	if resource_id == "wood":
		_wood_label.text = str(amount)
	elif resource_id == "fuel":
		_fuel_label.text = str(amount)
	_refresh_quick_slots()
	if _inventory_open:
		_refresh_inventory()


func _on_inventory_changed(_item_id: String, _amount: int) -> void:
	_refresh_quick_slots()
	if _inventory_open:
		_refresh_inventory()


func _on_objective_changed(text: String) -> void:
	_objective_label.text = text


func _on_prompt_changed(text: String) -> void:
	_prompt_panel.visible = text != ""
	_prompt_label.text = text


func _on_repair_progress_changed(progress: float) -> void:
	_repair_panel.visible = progress > 0.0
	_repair_fill.size.x = 196.0 * clampf(progress, 0.0, 1.0)


func _on_health_changed(current: int, maximum: int) -> void:
	var ratio := clampf(float(current) / float(maximum), 0.0, 1.0)
	if _health_fill != null:
		_health_fill.size.x = 60.0 * ratio
		_health_fill.texture = load(
			(
				"res://assets/ui/hud/health_fill.png"
				if ratio > 0.3
				else "res://assets/ui/hud/health_fill_low.png"
			)
		)


func _on_research_progress_changed(progress: float) -> void:
	if _research_panel == null:
		return
	_research_panel.visible = progress > 0.0
	_research_fill.size.x = 196.0 * clampf(progress, 0.0, 1.0)


func _on_ability_unlocked(ability: String) -> void:
	var icon: TextureRect = _ability_icons.get(ability)
	if icon != null:
		icon.modulate = Color.WHITE


func _on_power_changed(has_power: bool) -> void:
	if _power_label == null:
		return
	_power_label.text = "Power: on" if has_power else "Power: off"
	_power_label.add_theme_color_override(
		"font_color", Color("6f8a55") if has_power else Color("c0433f")
	)
