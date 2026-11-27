extends CharacterBody2D


signal shot(origin: Vector2)

const SPEED := 300.0
const JUMP_SPEED := -720.0
const FALL_GRAVITY_MULTIPLIER := 1.45
const SHOT_COOLDOWN := 1.0
const IDLE: Texture2D = preload("res://media/player/idle.png")
const WALK_LEFT: Texture2D = preload("res://media/player/walk_left.png")
const WALK_RIGHT: Texture2D = preload("res://media/player/walk_right.png")
const JUMP_LEFT: Texture2D = preload("res://media/player/jump_up_left.png")
const JUMP_RIGHT: Texture2D = preload("res://media/player/jump_up_right.png")
const FALL: Texture2D = preload("res://media/player/fall.png")

@onready var sprite: Sprite2D = $Idle

var arena_width := 480.0
var touch_axis := 0.0
var touch_jump := false
var touch_shoot := false
var touch_jump_was_held := false
var facing := 1.0
var walk_time := 0.0
var shot_cooldown_remaining := 0.0
var was_falling := false
var stomp_grace := 0.0


func _physics_process(delta: float) -> void:
	shot_cooldown_remaining = maxf(0.0, shot_cooldown_remaining - delta)
	if (Input.is_action_pressed("player_shoot") or touch_shoot) and shot_cooldown_remaining <= 0.0:
		shot_cooldown_remaining = SHOT_COOLDOWN
		shot.emit(global_position + Vector2(0.0, -48.0))
	var jump_pressed := Input.is_action_just_pressed("player_jump") or (touch_jump and not touch_jump_was_held)
	touch_jump_was_held = touch_jump
	if jump_pressed and is_on_floor():
		velocity.y = JUMP_SPEED
		$JumpSound.play()
	elif not is_on_floor():
		velocity += get_gravity() * delta * (FALL_GRAVITY_MULTIPLIER if velocity.y > 0.0 else 1.0)

	var direction := Input.get_axis("player_left", "player_right")
	if touch_axis != 0.0:
		direction = touch_axis
	velocity.x = direction * SPEED
	if direction != 0.0:
		facing = signf(direction)

	was_falling = velocity.y > 0.0
	stomp_grace = 0.12 if was_falling else maxf(0.0, stomp_grace - delta)
	move_and_slide()
	if is_on_floor():
		for index in get_slide_collision_count():
			var collision := get_slide_collision(index)
			if collision.get_normal().dot(up_direction) > 0.7 and collision.get_collider() is BreakablePlatform:
				collision.get_collider().start_breaking()
	if position.x < -44.0:
		position.x = arena_width + 44.0
	elif position.x > arena_width + 44.0:
		position.x = -44.0

	if not is_on_floor():
		sprite.texture = (JUMP_LEFT if facing < 0.0 else JUMP_RIGHT) if velocity.y < 0.0 else FALL
		sprite.position.y = 0.0
		sprite.rotation = 0.0
		walk_time = 0.0
	elif direction != 0.0:
		sprite.texture = WALK_LEFT if facing < 0.0 else WALK_RIGHT
		walk_time += delta * 14.0
		sprite.position.y = -2.0 * absf(sin(walk_time))
		sprite.rotation = 0.03 * sin(walk_time)
	else:
		sprite.texture = IDLE
		sprite.position.y = 0.0
		sprite.rotation = 0.0
		walk_time = 0.0


func bounce_from_enemy() -> void:
	velocity.y = -520.0
