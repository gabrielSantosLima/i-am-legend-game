extends Area2D
## Boarded window or door with three fortification tiers and damage.

signal repaired
signal breached

const REPAIR_SECONDS := 2.0
const TIER_TEXTURES := {
	"window": ["window_broken", "window_wood", "window_stone", "window_iron"],
	"door": ["door_broken", "door_wood", "door_stone", "door_iron"],
}

@export var opening_id := "window"
@export var kind := "window"

var tier := 0
var hit_points := 0.0
var max_hit_points := 0.0
var prompt := ""

var _sprite: Sprite2D
var _repairing := false
var _progress := 0.0
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	set_process(false)
	tier = GameState.fortification_tier(opening_id)
	_sprite = Sprite2D.new()
	add_child(_sprite)
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 44) if kind == "window" else Vector2(36, 64)
	_shape.shape = rect
	add_child(_shape)
	_refresh()


func _refresh() -> void:
	max_hit_points = Fortification.hit_points(tier)
	if hit_points <= 0.0:
		hit_points = max_hit_points
	hit_points = minf(hit_points, max_hit_points)
	var textures: Array = TIER_TEXTURES.get(kind, TIER_TEXTURES["window"])
	_sprite.texture = load("res://assets/environment/openings/%s.png" % str(textures[tier]))
	prompt = _build_prompt()


func _build_prompt() -> String:
	if tier >= Fortification.MAX_TIER:
		if hit_points < max_hit_points:
			return "Hold F  Repair (1 wood)"
		return ""
	var next_tier := Fortification.next(tier)
	var cost := Fortification.cost(next_tier)
	if cost.is_empty():
		return ""
	var parts: Array[String] = []
	for resource: String in cost:
		parts.append("%d %s" % [int(cost[resource]), resource])
	return "Hold F  Upgrade (%s)" % ", ".join(parts)


func set_repairing(value: bool) -> void:
	if value:
		if tier < Fortification.MAX_TIER:
			var next_tier := Fortification.next(tier)
			if not GameState.has_resources(Fortification.cost(next_tier)):
				return
		elif hit_points >= max_hit_points or GameState.resource_amount("wood") < 1:
			return
		if not _repairing:
			_repairing = true
			set_process(true)
	else:
		_repairing = false
		set_process(false)
		if _progress > 0.0:
			_progress = 0.0
			Events.repair_progress_changed.emit(0.0)


func _process(delta: float) -> void:
	if not _repairing:
		return
	_progress = minf(_progress + delta / REPAIR_SECONDS, 1.0)
	Events.repair_progress_changed.emit(_progress)
	if _progress >= 1.0:
		_complete()


func _complete() -> void:
	_repairing = false
	_progress = 0.0
	set_process(false)
	if tier < Fortification.MAX_TIER:
		var next_tier := Fortification.next(tier)
		var cost := Fortification.cost(next_tier)
		if not GameState.spend_resources(cost):
			return
		tier = next_tier
		GameState.set_fortification(opening_id, tier)
		hit_points = Fortification.hit_points(tier)
	else:
		if not GameState.spend_resources({"wood": 1}):
			return
		hit_points = max_hit_points
	Events.repair_progress_changed.emit(0.0)
	_refresh()
	repaired.emit()


func take_damage(amount: float) -> void:
	if tier <= 0:
		return
	hit_points = maxf(hit_points - amount, 0.0)
	if hit_points <= 0.0:
		tier = 0
		hit_points = 0.0
		GameState.set_fortification(opening_id, 0)
		_refresh()
		breached.emit()


func is_up() -> bool:
	return tier > 0
