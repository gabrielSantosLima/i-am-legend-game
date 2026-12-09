extends Node2D
## Night enemy. Attacks the barricades, enters when they break, hunts the player.

const ASSET_DIR := "res://assets/characters/vampire/"
const ANIMATIONS := {"idle": 4, "walk": 4, "attack": 4, "burn": 4}
const ATTACK_RANGE := 14.0
const ATTACK_COOLDOWN := 1.2
const CHASE_SPEED := 34.0
const GENERATOR_DAMAGE := 5.0

@export var speed := 26.0
@export var max_health := 30.0

var player: Node2D
var barricade: Area2D
var generator: Area2D
var door: Area2D

var health := 30.0
var _sprite: AnimatedSprite2D
var _burning := false
var _stun := 0.0
var _cooldown := 0.0


func setup(
	target_player: Node2D, target_barricade: Area2D, target_generator: Area2D, target_door: Area2D
) -> void:
	player = target_player
	barricade = target_barricade
	generator = target_generator
	door = target_door


func _ready() -> void:
	position.y = 300.0
	health = max_health
	add_to_group("enemies")
	_sprite = AnimatedSprite2D.new()
	_sprite.position = Vector2(0, -16)
	_sprite.scale = Vector2(1.0, 1.0)
	add_child(_sprite)
	_build_frames()
	_sprite.play("walk")
	var hurtbox := Area2D.new()
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 28)
	shape.shape = rect
	shape.position = Vector2(0, -16)
	hurtbox.add_child(shape)
	add_child(hurtbox)


func _physics_process(delta: float) -> void:
	if _burning:
		return
	if _stun > 0.0:
		_stun -= delta
		modulate = Color(0.7, 0.85, 1.0)
		return
	modulate = Color.WHITE
	_cooldown = maxf(_cooldown - delta, 0.0)

	var player_valid := player != null and is_instance_valid(player)
	var generator_valid := generator != null and is_instance_valid(generator)
	var barrier := _blocking_barrier()
	var barrier_up := _is_up(barrier)
	var chasing := player_valid and not barrier_up
	var target: Node = null
	if chasing:
		target = player
	elif barrier_up:
		target = barrier
	elif generator_valid:
		target = generator
	elif player_valid:
		target = player

	var target_x := position.x
	if target != null:
		target_x = target.global_position.x + (30.0 if target == barrier else 0.0)
	var dx := target_x - position.x
	if absf(dx) > ATTACK_RANGE:
		position.x += signf(dx) * (CHASE_SPEED if chasing else speed) * delta
		_sprite.flip_h = dx < 0.0
		_sprite.play("walk")
	else:
		_sprite.play("attack")
		if _cooldown <= 0.0:
			_cooldown = ATTACK_COOLDOWN
			_strike(target, barrier)


func _blocking_barrier() -> Area2D:
	if door != null and is_instance_valid(door) and _is_up(door):
		if barricade != door and position.x > door.global_position.x:
			return door
	return barricade


func _is_up(target: Area2D) -> bool:
	return target != null and is_instance_valid(target) and target.is_up()


func _strike(target: Node, barrier: Area2D) -> void:
	if target == barrier and barrier != null:
		barrier.take_damage(6.0)
	elif target == generator:
		generator.take_damage(GENERATOR_DAMAGE)
	elif target == player and player.has_method("take_damage"):
		player.take_damage(8)


func take_hit(amount: int) -> void:
	if _burning:
		return
	health -= amount
	AudioManager.play_effect("hit")
	modulate = Color(1.0, 0.4, 0.4)
	if health <= 0.0:
		burn()


func stun(seconds: float) -> void:
	_stun = maxf(_stun, seconds)


func burn() -> void:
	if _burning:
		return
	_burning = true
	_sprite.play("burn")
	await _sprite.animation_finished
	queue_free()


func _build_frames() -> void:
	var frames := SpriteFrames.new()
	for name: String in ANIMATIONS:
		frames.add_animation(name)
		frames.set_animation_speed(name, 10.0)
		frames.set_animation_loop(name, name != "burn")
		for index in range(int(ANIMATIONS[name])):
			var path := "%svampire_%s_%02d.png" % [ASSET_DIR, name, index]
			var texture: Texture2D = load(path)
			if texture != null:
				var canvas := CanvasTexture.new()
				canvas.diffuse_texture = texture
				var normal_path := path.replace(".png", "_n.png")
				if ResourceLoader.exists(normal_path):
					canvas.normal_texture = load(normal_path)
				frames.add_frame(name, canvas)
	_sprite.sprite_frames = frames
