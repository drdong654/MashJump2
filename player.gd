extends CharacterBody2D


signal shot(origin: Vector2)

const SPEED := 300.0
const JUMP_SPEED := -720.0
const SPRING_JUMP_SPEED := -900.0
const FALL_GRAVITY_MULTIPLIER := 1.45
const SHOT_COOLDOWN := 1.0
const IDLE: Texture2D = preload("res://media/player/idle.png")
const WALK_LEFT: Texture2D = preload("res://media/player/walk_left.png")
const WALK_RIGHT: Texture2D = preload("res://media/player/walk_right.png")
const JUMP_LEFT: Texture2D = preload("res://media/player/jump_up_left.png")
const JUMP_RIGHT: Texture2D = preload("res://media/player/jump_up_right.png")
const FALL: Texture2D = preload("res://media/player/fall.png")
const TRAMPOLINE_JUMP: Texture2D = preload("res://media/player/trampoline_jump.png")
const TRAMPOLINE_FLIGHT: Array[Texture2D] = [
	preload("res://media/player/trampoline_flight_01.png"),
	preload("res://media/player/trampoline_flight_02.png"),
]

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
var spring_flight_active := false
var spring_flight_time := 0.0


func _physics_process(delta: float) -> void:
	shot_cooldown_remaining = maxf(0.0, shot_cooldown_remaining - delta)
	if (Input.is_action_pressed("player_shoot") or touch_shoot) and shot_cooldown_remaining <= 0.0:
		shot_cooldown_remaining = SHOT_COOLDOWN
		shot.emit(global_position + Vector2(0.0, -48.0))
	var jump_pressed := Input.is_action_just_pressed("player_jump") or (touch_jump and not touch_jump_was_held)
	touch_jump_was_held = touch_jump
	if jump_pressed and is_on_floor() and not spring_flight_active:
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
			if collision.get_normal().dot(up_direction) <= 0.7:
				continue
			var platform := collision.get_collider()
			if platform is BreakablePlatform:
				platform.start_breaking()
			elif platform is SpringPlatform and was_falling:
				velocity.y = SPRING_JUMP_SPEED
				spring_flight_active = true
				spring_flight_time = 0.0
				platform.bounce()
				break
	if spring_flight_active:
		if velocity.y >= 0.0:
			spring_flight_active = false
		else:
			spring_flight_time += delta
	if position.x < -44.0:
		position.x = arena_width + 44.0
	elif position.x > arena_width + 44.0:
		position.x = -44.0

	if not is_on_floor() or velocity.y < 0.0:
		if spring_flight_active:
			if spring_flight_time < 0.18:
				sprite.texture = TRAMPOLINE_JUMP
				sprite.scale = Vector2.ONE * 0.067
			else:
				var frame := int((spring_flight_time - 0.18) / 0.12) % TRAMPOLINE_FLIGHT.size()
				sprite.texture = TRAMPOLINE_FLIGHT[frame]
				sprite.scale = Vector2.ONE * 0.071
		else:
			sprite.texture = (JUMP_LEFT if facing < 0.0 else JUMP_RIGHT) if velocity.y < 0.0 else FALL
			sprite.scale = Vector2.ONE * 0.08
		sprite.position.y = 0.0
		sprite.rotation = 0.0
		walk_time = 0.0
	elif direction != 0.0:
		sprite.texture = WALK_LEFT if facing < 0.0 else WALK_RIGHT
		sprite.scale = Vector2.ONE * 0.08
		walk_time += delta * 14.0
		sprite.position.y = -2.0 * absf(sin(walk_time))
		sprite.rotation = 0.03 * sin(walk_time)
	else:
		sprite.texture = IDLE
		sprite.scale = Vector2.ONE * 0.08
		sprite.position.y = 0.0
		sprite.rotation = 0.0
		walk_time = 0.0


func bounce_from_enemy() -> void:
	spring_flight_active = false
	velocity.y = -520.0
