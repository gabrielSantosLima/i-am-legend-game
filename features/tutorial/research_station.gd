extends Area2D
## Laboratory bench. Press E to study the next research step.

const ORDER := ["cross", "garlic", "library_key", "vampiris"]
const TITLES := {
	"cross": "Cross",
	"garlic": "Garlic bomb",
	"library_key": "Library key",
	"vampiris": "Vampiris",
}
const STUDY_SECONDS := 20.0
const STUDY_RANGE := 90.0

var prompt := "E  Study"

var _researching := false
var _studier: Node2D


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var bench := Sprite2D.new()
	bench.texture = load("res://assets/environment/props/workbench.png")
	bench.centered = false
	bench.position = Vector2(-24, -32)
	add_child(bench)
	var microscope := Sprite2D.new()
	microscope.texture = load("res://assets/environment/props/microscope.png")
	microscope.centered = false
	microscope.position = Vector2(-14, -56)
	add_child(microscope)
	var flasks := Sprite2D.new()
	flasks.texture = load("res://assets/environment/props/flasks.png")
	flasks.centered = false
	flasks.position = Vector2(20, -56)
	add_child(flasks)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 40)
	shape.shape = rect
	shape.position = Vector2(0, -20)
	add_child(shape)


func interact(by: Node) -> void:
	if _researching:
		return
	var next := _next_research()
	if next == "":
		Events.objective_changed.emit("All research is complete.")
		return
	_researching = true
	_studier = by as Node2D
	Events.objective_changed.emit("Researching %s..." % TITLES[next])
	var steps := int(STUDY_SECONDS * 10.0)
	for index in range(steps):
		await get_tree().create_timer(0.1).timeout
		if (
			not is_instance_valid(_studier)
			or _studier.global_position.distance_to(global_position) > STUDY_RANGE
		):
			Events.research_progress_changed.emit(0.0)
			Events.objective_changed.emit("Study stopped. Stay at the bench.")
			_researching = false
			return
		Events.research_progress_changed.emit(float(index + 1) / steps)
	GameState.complete_research(next)
	Events.research_progress_changed.emit(0.0)
	Events.ability_unlocked.emit(next)
	Events.objective_changed.emit("%s unlocked." % TITLES[next])
	_researching = false


func _next_research() -> String:
	for research: String in ORDER:
		if not GameState.is_researched(research):
			return research
	return ""
