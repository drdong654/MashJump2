class_name PlatformGenerator
extends Node2D


signal enemy_requested(x: float, platform_y: float)
signal drop_requested(x: float, y: float)

const PLATFORM_SCENE = preload("res://world/platform.tscn")
const PLATFORM_WIDTH := 190.0
const PLATFORM_GAP_MIN := 205.0
const PLATFORM_GAP_MAX := 230.0
const HARD_GAP_MIN := 235.0
const HARD_GAP_MAX := 245.0
const PLATFORM_SHIFT_MIN := 125.0
const PLATFORM_SHIFT_MAX := 260.0

var screen_width := 480.0
var highest_platform_y := 0.0
var last_platform_x := 0.0
var platforms_until_drop := 0
var platforms_until_small := 0
var platforms_until_enemy := 0
var platforms_until_challenge := 0
var challenge_steps_remaining := 0
var platforms: Array[StaticBody2D] = []


func initialize(view_size: Vector2) -> void:
	screen_width = view_size.x
	highest_platform_y = view_size.y - 85.0
	last_platform_x = view_size.x * 0.5
	platforms_until_drop = _next_drop_interval()
	platforms_until_small = randi_range(3, 5)
	platforms_until_enemy = randi_range(4, 6)
	platforms_until_challenge = randi_range(4, 6)
	_create_platform(last_platform_x, highest_platform_y)
	generate_above(0.0)


func generate_above(camera_top: float) -> void:
	while highest_platform_y > camera_top - 280.0:
		if challenge_steps_remaining == 0:
			platforms_until_challenge -= 1
			if platforms_until_challenge == 0:
				challenge_steps_remaining = 2
				platforms_until_challenge = randi_range(5, 7)
		var hard := challenge_steps_remaining > 0
		highest_platform_y -= randf_range(HARD_GAP_MIN, HARD_GAP_MAX) if hard else randf_range(PLATFORM_GAP_MIN, PLATFORM_GAP_MAX)
		last_platform_x = _next_platform_x(hard)
		var is_small := _create_platform(last_platform_x, highest_platform_y, hard and challenge_steps_remaining == 1)
		if hard:
			challenge_steps_remaining -= 1
		platforms_until_enemy -= 1
		if platforms_until_enemy <= 0 and not is_small:
			enemy_requested.emit(last_platform_x, highest_platform_y)
			platforms_until_enemy = randi_range(4, 6)
		platforms_until_drop -= 1
		if platforms_until_drop == 0:
			drop_requested.emit(last_platform_x, highest_platform_y - 80.0)
			platforms_until_drop = _next_drop_interval()


func remove_below(bottom_limit: float) -> void:
	for index in range(platforms.size() - 1, -1, -1):
		if platforms[index].position.y > bottom_limit:
			platforms[index].queue_free()
			platforms.remove_at(index)


func _next_platform_x(hard: bool) -> float:
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	var max_x := screen_width - min_x
	var left_min := maxf(min_x, last_platform_x - PLATFORM_SHIFT_MAX)
	var left_max := minf(max_x, last_platform_x - PLATFORM_SHIFT_MIN)
	var right_min := maxf(min_x, last_platform_x + PLATFORM_SHIFT_MIN)
	var right_max := minf(max_x, last_platform_x + PLATFORM_SHIFT_MAX)
	if left_min <= left_max and (right_min > right_max or randf() < 0.5):
		return randf_range(left_min, minf(left_max, left_min + 18.0)) if hard else randf_range(left_min, left_max)
	if right_min <= right_max:
		return randf_range(maxf(right_min, right_max - 18.0), right_max) if hard else randf_range(right_min, right_max)
	return clampf(last_platform_x, min_x, max_x)


func _next_drop_interval() -> int:
	return 3 if randi_range(0, 1) == 0 else 5


func _create_platform(x: float, y: float, force_small: bool = false) -> bool:
	platforms_until_small -= 1
	var is_small := force_small or platforms_until_small <= 0
	if is_small:
		platforms_until_small = randi_range(3, 5)
	var platform = PLATFORM_SCENE.instantiate()
	platform.position = Vector2(x, y)
	add_child(platform)
	platform.configure(is_small)
	platforms.append(platform)
	return is_small
