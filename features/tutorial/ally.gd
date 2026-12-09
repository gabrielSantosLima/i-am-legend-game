extends Node2D
## Autonomous ally: the dog or Ruth. Follows the player and attacks enemies.

@export var kind := "dog"

var player: Node2D

var _sprite: AnimatedSprite2D
var _cooldown := 0.0
var _special := 6.0
var _speed := 95.0


func setup(target: Node2D) -> void:
	player = target


func _ready() -> void:
	position.y = 300.0
	_sprite = AnimatedSprite2D.new()
	_sprite.position = Vector2(0, -14 if kind == "dog" else -24)
	_sprite.scale = Vector2(0.5, 0.5) if kind == "dog" else Vector2(0.75, 0.75)
	add_child(_sprite)
	_build_frames()
	_sprite.play("walk")


func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	_cooldown = maxf(_cooldown - delta, 0.0)
	_special = maxf(_special - delta, 0.0)

	var enemy := _nearest_enemy()
	var target: Node2D = enemy if enemy != null else player
	var offset := -56.0 if kind == "dog" else -64.0
	var target_x := target.global_position.x + (offset if enemy == null else 0.0)
	var dx := target_x - position.x
	if absf(dx) > 14.0:
		position.x += signf(dx) * _speed * delta
		_sprite.flip_h = dx < 0.0
		_sprite.play("walk")
	else:
		_sprite.play("idle" if enemy == null else ("bite" if kind == "dog" else "push"))
		if enemy != null and _cooldown <= 0.0:
			_cooldown = 1.2
			_attack(enemy)

	if _special <= 0.0:
		_special = 12.0 if kind == "dog" else 8.0
		_special_move()


func _attack(enemy: Node) -> void:
	if enemy.has_method("take_hit"):
		enemy.take_hit(6 if kind == "dog" else 8)
		AudioManager.play_effect("hit")
	if kind == "ruth":
		enemy.position.x += signf(enemy.position.x - position.x) * 28.0


func _special_move() -> void:
	if kind == "dog":
		_sprite.play("bark")
		for enemy: Node in get_tree().get_nodes_in_group("enemies"):
			if (
				global_position.distance_to(enemy.global_position) <= 180.0
				and enemy.has_method("stun")
			):
				enemy.stun(3.0)
	else:
		for enemy: Node in get_tree().get_nodes_in_group("enemies"):
			if global_position.distance_to(enemy.global_position) <= 150.0:
				enemy.position.x += signf(enemy.position.x - position.x) * 60.0
				if enemy.has_method("take_hit"):
					enemy.take_hit(3)


func _nearest_enemy() -> Node:
	var best: Node = null
	var best_distance := 170.0
	for enemy: Node in get_tree().get_nodes_in_group("enemies"):
		var distance := global_position.distance_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best


func _build_frames() -> void:
	var frames := SpriteFrames.new()
	if kind == "dog":
		var animations := {"idle": 8, "walk": 8, "bite": 1, "bark": 12}
		for name: String in animations:
			frames.add_animation(name)
			frames.set_animation_speed(name, 10.0)
			frames.set_animation_loop(name, name in ["idle", "walk"])
			for index in range(int(animations[name])):
				var path := "res://assets/characters/dog/dog_%s_%02d.png" % [name, index]
				var texture: Texture2D = load(path)
				if texture != null:
					var canvas := CanvasTexture.new()
					canvas.diffuse_texture = texture
					var normal_path := path.replace(".png", "_n.png")
					if ResourceLoader.exists(normal_path):
						canvas.normal_texture = load(normal_path)
					frames.add_frame(name, canvas)
	else:
		var animations := {"idle": 5, "walk": 8, "push": 6}
		for name: String in animations:
			frames.add_animation(name)
			frames.set_animation_speed(name, 10.0)
			frames.set_animation_loop(name, name in ["idle", "walk"])
			for index in range(int(animations[name])):
				var path := "res://assets/characters/ruth/ruth_%s_%02d.png" % [name, index]
				var texture: Texture2D = load(path)
				if texture != null:
					var canvas := CanvasTexture.new()
					canvas.diffuse_texture = texture
					var normal_path := path.replace(".png", "_n.png")
					if ResourceLoader.exists(normal_path):
						canvas.normal_texture = load(normal_path)
					frames.add_frame(name, canvas)
	_sprite.sprite_frames = frames
