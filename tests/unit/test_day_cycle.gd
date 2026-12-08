extends TestCase
## Time-of-day rules.


func test_starts_at_six_in_the_morning() -> void:
	var cycle := DayCycle.new(10.0, 10.0)
	assert_eq(cycle.time_string(), "06:00", "cycle starts at 06:00")
	assert_false(cycle.is_night(), "06:00 is day")
	assert_eq(cycle.phase(), DayCycle.Phase.DAY, "phase is day")


func test_advancing_the_day_reaches_dusk() -> void:
	var cycle := DayCycle.new(10.0, 10.0)
	cycle.advance(10.0)
	assert_eq(cycle.time_string(), "18:00", "dusk after one day length")
	assert_true(cycle.is_night(), "18:00 is night")
	assert_eq(cycle.phase(), DayCycle.Phase.NIGHT, "phase is night")


func test_advancing_the_night_reaches_dawn() -> void:
	var cycle := DayCycle.new(10.0, 10.0)
	cycle.advance(10.0)
	var reached_dawn := cycle.advance(10.0)
	assert_true(reached_dawn, "dawn is reported")
	assert_eq(cycle.day_index, 2, "day index advances")
	assert_eq(cycle.time_string(), "06:00", "cycle resets to 06:00")
	assert_false(cycle.is_night(), "dawn is day again")


func test_phase_progress_is_bounded() -> void:
	var cycle := DayCycle.new(10.0, 10.0)
	assert_almost_eq(cycle.phase_progress(), 0.0, "day progress starts at zero")
	cycle.advance(5.0)
	assert_almost_eq(cycle.phase_progress(), 0.5, "half of the day elapsed")
	cycle.advance(5.0)
	assert_almost_eq(cycle.phase_progress(), 0.0, "night progress starts at zero")
	cycle.advance(5.0)
	assert_almost_eq(cycle.phase_progress(), 0.5, "half of the night elapsed")
