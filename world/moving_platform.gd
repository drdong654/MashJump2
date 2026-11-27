class_name MovingPlatform
extends AnimatableBody2D


const HALF_WIDTH := 95.0
const TRAVEL := 70.0
const SPEED := 55.0

var left_edge := 0.0
var right_edge := 0.0
var direction := 1.0


func configure_motion(arena_width: float) -> void:
	left_edge = maxf(HALF_WIDTH, position.x - TRAVEL)
	right_edge = minf(arena_width - HALF_WIDTH, position.x + TRAVEL)
	direction = -1.0 if randi_range(0, 1) == 0 else 1.0


func _physics_process(delta: float) -> void:
	if direction > 0.0:
		position.x = minf(position.x + SPEED * delta, right_edge)
		if position.x >= right_edge:
			direction = -1.0
	else:
		position.x = maxf(position.x - SPEED * delta, left_edge)
		if position.x <= left_edge:
			direction = 1.0
