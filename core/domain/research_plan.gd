class_name ResearchPlan
extends RefCounted
## Pure research progression: availability, time cost and completion.

var completed: Array[StringName] = []
var progress_minutes: Dictionary = {}
var required_minutes: Dictionary = {}


func is_completed(research_id: StringName) -> bool:
	return completed.has(research_id)


func is_available(definition: ResearchDefinition) -> bool:
	if definition == null or definition.id == &"":
		return false
	if is_completed(definition.id):
		return false
	for required: StringName in definition.requires:
		if not is_completed(required):
			return false
	return true


func progress(definition: ResearchDefinition) -> float:
	var required := float(
		required_minutes.get(str(definition.id), effective_minutes(definition, false))
	)
	if required <= 0.0:
		return 1.0
	return clampf(float(progress_minutes.get(str(definition.id), 0.0)) / required, 0.0, 1.0)


func advance(definition: ResearchDefinition, minutes: float, has_books: bool = false) -> bool:
	if not is_available(definition) or minutes <= 0.0:
		return false
	var required := effective_minutes(definition, has_books)
	required_minutes[str(definition.id)] = required
	var current := float(progress_minutes.get(str(definition.id), 0.0)) + minutes
	if current >= required:
		progress_minutes.erase(str(definition.id))
		required_minutes.erase(str(definition.id))
		completed.append(definition.id)
		return true
	progress_minutes[str(definition.id)] = current
	return false


static func effective_minutes(definition: ResearchDefinition, has_books: bool) -> float:
	if definition == null:
		return 0.0
	var base := maxf(float(definition.day_minutes), 1.0)
	if has_books:
		return base / (1.0 + maxf(definition.book_speed_bonus, 0.0))
	return base
