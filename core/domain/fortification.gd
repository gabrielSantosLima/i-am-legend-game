class_name Fortification
extends RefCounted
## Pure rules for opening protection tiers.

enum Tier { NONE, WOOD, STONE, IRON }

const MAX_TIER := Tier.IRON


static func next(tier: int) -> int:
	if tier >= MAX_TIER:
		return MAX_TIER
	return tier + 1


static func can_upgrade(tier: int) -> bool:
	return tier < MAX_TIER


static func cost(tier: int) -> Dictionary:
	match tier:
		Tier.WOOD:
			return {"wood": 5}
		Tier.STONE:
			return {"stone": 4}
		Tier.IRON:
			return {"iron": 3}
	return {}


static func hit_points(tier: int) -> float:
	match tier:
		Tier.WOOD:
			return 60.0
		Tier.STONE:
			return 140.0
		Tier.IRON:
			return 260.0
	return 0.0


static func display_name(tier: int) -> String:
	match tier:
		Tier.NONE:
			return "Unprotected"
		Tier.WOOD:
			return "Wood"
		Tier.STONE:
			return "Stone"
		Tier.IRON:
			return "Iron"
	return "Unknown"
