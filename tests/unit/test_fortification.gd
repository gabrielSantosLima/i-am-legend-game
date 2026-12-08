extends TestCase
## Fortification tier rules.


func test_tiers_upgrade_in_order() -> void:
	assert_eq(Fortification.next(Fortification.Tier.NONE), Fortification.Tier.WOOD, "none to wood")
	assert_eq(
		Fortification.next(Fortification.Tier.WOOD), Fortification.Tier.STONE, "wood to stone"
	)
	assert_eq(
		Fortification.next(Fortification.Tier.STONE), Fortification.Tier.IRON, "stone to iron"
	)
	assert_eq(Fortification.next(Fortification.Tier.IRON), Fortification.Tier.IRON, "iron is max")


func test_upgrade_availability() -> void:
	assert_true(Fortification.can_upgrade(Fortification.Tier.NONE), "none can upgrade")
	assert_true(Fortification.can_upgrade(Fortification.Tier.STONE), "stone can upgrade")
	assert_false(Fortification.can_upgrade(Fortification.Tier.IRON), "iron cannot upgrade")


func test_costs_match_tiers() -> void:
	assert_eq(Fortification.cost(Fortification.Tier.WOOD), {"wood": 5}, "wood costs wood")
	assert_eq(Fortification.cost(Fortification.Tier.STONE), {"stone": 4}, "stone costs stone")
	assert_eq(Fortification.cost(Fortification.Tier.IRON), {"iron": 3}, "iron costs iron")
	assert_eq(Fortification.cost(Fortification.Tier.NONE), {}, "no cost when unprotected")


func test_hit_points_never_decrease() -> void:
	var previous := 0.0
	for tier: int in range(Fortification.Tier.NONE, Fortification.MAX_TIER + 1):
		var points := Fortification.hit_points(tier as Fortification.Tier)
		assert_true(points >= previous, "hit points do not decrease at tier %d" % tier)
		previous = points
	assert_eq(
		Fortification.hit_points(Fortification.Tier.NONE), 0.0, "unprotected has no hit points"
	)
