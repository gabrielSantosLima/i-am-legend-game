extends CharacterBody2D
## Tutorial player: walk, run, jump, interact, repair and fight.

signal died

const ASSET_DIR := "res://assets/characters/player/"
const WALK_SPEED := 92.0
const RUN_SPEED := 150.0
const JUMP_VELOCITY := -300.0
const GRAVITY := 900.0
const ATTACK_DAMAGE := 15
const STEP_INTERVAL := 0.38
const OUTLINE_SHADER := preload("res://features/tutorial/interact_outline.gdshader")

const ANIMATIONS := {
	"idle": 6,
	"walk": 8,
	"run": 8,
	"jump": 8,
	"fall": 8,
	"interact": 2,
	"repair": 3,
	"attack": 5,
	"hurt": 3,
	"death": 4,
}
const SPEEDS := {
	"idle": 8.0,
	"walk": 9.0,
	"run": 13.0,
	"jump": 10.0,
	"fall": 10.0,
	"interact": 8.0,
	"repair": 8.0,
	"attack": 12.0,
	"hurt": 10.0,
	"death": 8.0,
}
const ONE_SHOT := ["interact", "attack", "hurt", "death"]

@export var max_health := 100

var health := 100
var _cooldowns := {"cross": 0.0, "garlic": 0.0, "vampiris": 0.0}
var _one_shot := false
var _last_prompt := ""
var _highlighted: Node
var _repair_target: Area2D
var _step_timer := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sensor: Area2D = $InteractionSensor
@onready var _attack_area: Area2D = $AttackArea


func _ready() -> void:
	health = max_health
	_build_frames()
	_sprite.animation_finished.connect(_on_animation_finished)
	Events.player_health_changed.emit(health, max_health)
	Events.interaction_prompt_changed.emit("")


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var speed := RUN_SPEED if Input.is_action_pressed("run") else WALK_SPEED
	velocity.x = direction * speed
	if is_on_floor() and absf(velocity.x) > 1.0:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = STEP_INTERVAL
			AudioManager.play_footstep()
	else:
		_step_timer = 0.0

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

	_cooldowns["cross"] = maxf(_cooldowns["cross"] - delta, 0.0)
	_cooldowns["garlic"] = maxf(_cooldowns["garlic"] - delta, 0.0)
	_cooldowns["vampiris"] = maxf(_cooldowns["vampiris"] - delta, 0.0)

	move_and_slide()
	_update_animation(direction)
	_update_repair()
	_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		var target := _nearest_interactable()
		if target != null and target.has_method("interact"):
			target.interact(self)
			_play_one_shot("interact")
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("attack") and not _one_shot:
		_attack()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ability_cross"):
		_use_ability("cross")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ability_garlic"):
		_use_ability("garlic")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ability_vampiris"):
		_use_ability("vampiris")
		get_viewport().set_input_as_handled()


func _nearest_interactable() -> Area2D:
	var best: Area2D = null
	var best_distance := INF
	for area: Area2D in _sensor.get_overlapping_areas():
		if not (area.has_method("interact") or area.has_method("set_repairing")):
			continue
		var distance := global_position.distance_to(area.global_position)
		if distance < best_distance:
			best_distance = distance
			best = area
	return best


func _update_prompt() -> void:
	var target := _nearest_interactable()
	var prompt := ""
	if target != null:
		prompt = str(target.get("prompt"))
	if target != _highlighted:
		_set_highlight(_highlighted, false)
		_set_highlight(target, true)
		_highlighted = target
	if prompt != _last_prompt:
		_last_prompt = prompt
		Events.interaction_prompt_changed.emit(prompt)


func _set_highlight(target: Node, on: bool) -> void:
	if not is_instance_valid(target):
		return
	for child in target.get_children():
		if child is Sprite2D:
			if on:
				var material := ShaderMaterial.new()
				material.shader = OUTLINE_SHADER
				child.material = material
			else:
				child.material = null


func _attack() -> void:
	_play_one_shot("attack")
	_attack_area.position.x = -18.0 if _sprite.flip_h else 18.0
	AudioManager.play_effect("swing")
	await get_tree().create_timer(0.12).timeout
	for area: Area2D in _attack_area.get_overlapping_areas():
		var target := area.get_parent()
		if target != null and target.has_method("take_hit"):
			target.take_hit(ATTACK_DAMAGE)


func _use_ability(ability: String) -> void:
	if not GameState.is_researched(ability):
		return
	if _cooldowns[ability] > 0.0:
		return
	AudioManager.play_effect("burst")
	var radius := 220.0 if ability == "cross" else (160.0 if ability == "garlic" else 240.0)
	if ability == "cross":
		_cooldowns[ability] = 15.0
		for enemy: Node in get_tree().get_nodes_in_group("enemies"):
			if (
				global_position.distance_to(enemy.global_position) <= radius
				and enemy.has_method("stun")
			):
				enemy.stun(4.0)
	elif ability == "vampiris":
		_cooldowns[ability] = 10.0
		for enemy: Node in get_tree().get_nodes_in_group("enemies"):
			if (
				global_position.distance_to(enemy.global_position) <= radius
				and enemy.has_method("take_hit")
			):
				enemy.take_hit(999)
	elif ability == "garlic":
		_cooldowns[ability] = 20.0
		_garlic_burst(radius)
	Events.objective_changed.emit("%s used." % ability.capitalize())


func _garlic_burst(radius: float) -> void:
	for _tick in range(4):
		await get_tree().create_timer(1.0).timeout
		for enemy: Node in get_tree().get_nodes_in_group("enemies"):
			if (
				global_position.distance_to(enemy.global_position) <= radius
				and enemy.has_method("take_hit")
			):
				enemy.take_hit(5)


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	Events.player_health_changed.emit(health, max_health)
	modulate = Color(1.0, 0.55, 0.55)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.2)
	if health <= 0:
		died.emit()


func _update_repair() -> void:
	var target := _nearest_interactable()
	if target != null and not target.has_method("set_repairing"):
		target = null
	if target != _repair_target:
		if is_instance_valid(_repair_target):
			_repair_target.set_repairing(false)
		_repair_target = target
	if _repair_target != null:
		_repair_target.set_repairing(Input.is_action_pressed("repair"))


func _update_animation(direction: float) -> void:
	if _one_shot:
		return
	if is_instance_valid(_repair_target) and Input.is_action_pressed("repair"):
		_sprite.play("repair")
		return
	if not is_on_floor():
		_sprite.play("jump" if velocity.y < 0.0 else "fall")
	elif absf(direction) > 0.01:
		_sprite.play("run" if Input.is_action_pressed("run") else "walk")
	else:
		_sprite.play("idle")
	if absf(direction) > 0.01:
		_sprite.flip_h = direction < 0.0


func _play_one_shot(name: String) -> void:
	_one_shot = true
	_sprite.play(name)


func _on_animation_finished() -> void:
	if _sprite.animation in ONE_SHOT:
		_one_shot = false


func _build_frames() -> void:
	var frames := SpriteFrames.new()
	for name: String in ANIMATIONS:
		frames.add_animation(name)
		frames.set_animation_speed(name, float(SPEEDS.get(name, 10.0)))
		frames.set_animation_loop(name, not ONE_SHOT.has(name))
		for index in range(int(ANIMATIONS[name])):
			var path := "%splayer_%s_%02d.png" % [ASSET_DIR, name, index]
			var texture: Texture2D = load(path)
			if texture != null:
				var canvas := CanvasTexture.new()
				canvas.diffuse_texture = texture
				var normal_path := path.replace(".png", "_n.png")
				if ResourceLoader.exists(normal_path):
					canvas.normal_texture = load(normal_path)
				frames.add_frame(name, canvas)
	_sprite.sprite_frames = frames
	_sprite.play("idle")
