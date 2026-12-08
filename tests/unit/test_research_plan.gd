extends TestCase
## Research progression rules.


func _definition(id: StringName, minutes: int, bonus: float = 0.0) -> ResearchDefinition:
	var definition := ResearchDefinition.new()
	definition.id = id
	definition.day_minutes = minutes
	definition.book_speed_bonus = bonus
	return definition


func test_research_requires_prerequisites() -> void:
	var cross := _definition(&"cross", 60)
	var garlic := _definition(&"garlic", 60)
	garlic.requires.append(&"cross")
	var plan := ResearchPlan.new()
	assert_true(plan.is_available(cross), "first research is available")
	assert_false(plan.is_available(garlic), "locked research is not available")
	assert_true(plan.advance(cross, 60.0), "first research completes")
	assert_true(plan.is_completed(&"cross"), "first research marked complete")
	assert_true(plan.is_available(garlic), "dependent research unlocks")


func test_books_reduce_required_time() -> void:
	var cross := _definition(&"cross", 60, 0.5)
	assert_almost_eq(ResearchPlan.effective_minutes(cross, false), 60.0, "base time")
	assert_almost_eq(ResearchPlan.effective_minutes(cross, true), 40.0, "books reduce time")
	var plan := ResearchPlan.new()
	assert_false(plan.advance(cross, 20.0, true), "progress below threshold does not complete")
	assert_almost_eq(plan.progress(cross), 0.5, "half progress stored")
	assert_true(plan.advance(cross, 20.0, true), "completes with enough effective time")


func test_partial_progress_is_tracked() -> void:
	var cross := _definition(&"cross", 60)
	var plan := ResearchPlan.new()
	assert_false(plan.advance(cross, 30.0), "half progress does not complete")
	assert_almost_eq(plan.progress(cross), 0.5, "half progress stored")
	assert_true(plan.advance(cross, 30.0), "second half completes")
	assert_true(plan.is_completed(&"cross"), "completed after total time")


func test_completed_research_is_not_available_again() -> void:
	var cross := _definition(&"cross", 10)
	var plan := ResearchPlan.new()
	plan.advance(cross, 10.0)
	assert_false(plan.is_available(cross), "completed research cannot restart")
