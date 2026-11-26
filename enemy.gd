extends Area2D


const SPEED := 70.0
const FRAME_TIME := 0.16
const WALK_LEFT := [preload("res://media/enemy/walk_1.png"), preload("res://media/enemy/walk_2.png")]
const WALK_RIGHT := [preload("res://media/enemy/walk_right_1.png"), preload("res://media/enemy/walk_right_2.png")]
const IDLE := [preload("res://media/enemy/idle_1.png"), preload("res://media/enemy/idle_2.png")]
const HURT: Texture2D = preload("res://media/enemy/hurt.png")
const DEATH: Texture2D = preload("res://media/enemy/death.png")

var left_limit := 0.0
var right_limit := 0.0
var direction := 1.0
var animation_time := 0.0
var turn_pause := 0.0
var dying := false

@onready var sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	if dying:
		return
	animation_time += delta
	if turn_pause > 0.0:
		turn_pause -= delta
		sprite.texture = IDLE[int(animation_time / FRAME_TIME) % IDLE.size()]
		return
	position.x += direction * SPEED * delta
	if position.x <= left_limit:
		position.x = left_limit
		direction = 1.0
		turn_pause = 0.24
	elif position.x >= right_limit:
		position.x = right_limit
		direction = -1.0
		turn_pause = 0.24
	sprite.texture = WALK_RIGHT[int(animation_time / FRAME_TIME) % WALK_RIGHT.size()] if direction > 0.0 else WALK_LEFT[int(animation_time / FRAME_TIME) % WALK_LEFT.size()]


func die() -> void:
	if dying:
		return
	dying = true
	$CollisionShape2D.set_deferred("disabled", true)
	sprite.texture = HURT
	await get_tree().create_timer(0.12).timeout
	sprite.texture = DEATH
	await get_tree().create_timer(0.28).timeout
	queue_free()
