class_name PlatformGenerator
extends Node2D


signal enemy_requested(x: float, platform_y: float)
signal drop_requested(x: float, y: float)

const PLATFORM_SCENE = preload("res://world/platform.tscn")
const BREAKABLE_SCENE = preload("res://world/breakable_platform.tscn")
const PATTERN_LIBRARY = preload("res://systems/platform_patterns.gd")
const PLATFORM_WIDTH := 190.0
const PLATFORM_GAP_MIN := 170.0
const PLATFORM_GAP_MAX := 210.0
const PLATFORM_SHIFT_MIN := 125.0
const PLATFORM_SHIFT_MAX := 260.0

var screen_width := 480.0
var highest_platform_y := 0.0
var last_platform_x := 0.0
var platforms_until_drop := 0
var platforms_until_small := 0
var platforms_until_enemy := 0
var pending_levels: Array[Dictionary] = []
var pending_random_steps := 0
var pattern_center := 0.0
var pattern_direction := 1.0
var previous_pattern := -1
var previous_segment_random := false
var platforms: Array[StaticBody2D] = []


func initialize(view_size: Vector2) -> void:
	screen_width = view_size.x
	highest_platform_y = view_size.y - 85.0
	last_platform_x = view_size.x * 0.5
	platforms_until_drop = _next_drop_interval()
	platforms_until_small = randi_range(3, 5)
	platforms_until_enemy = randi_range(4, 6)
	_create_platform(last_platform_x, highest_platform_y)
	generate_above(0.0)


func generate_above(camera_top: float) -> void:
	while highest_platform_y > camera_top - 280.0:
		if pending_levels.is_empty() and pending_random_steps == 0:
			_start_segment()
		if pending_random_steps > 0:
			pending_random_steps -= 1
			highest_platform_y -= randf_range(PLATFORM_GAP_MIN, PLATFORM_GAP_MAX)
			_spawn_at(_next_platform_x(), highest_platform_y, false, randf() < 0.35)
		else:
			var level: Dictionary = pending_levels.pop_front()
			highest_platform_y -= float(level.gap)
			for lane_index in level.lanes.size():
				var lane: float = level.lanes[lane_index]
				var x: float = pattern_center + float(lane) * pattern_direction * _lane_span()
				var breakable: bool = level.get("breakable", false) or lane_index in level.get("breakable_lanes", [])
				var drop: bool = level.get("drop", false) or lane_index in level.get("drop_lanes", [])
				_spawn_at(x, highest_platform_y, level.get("small", false), breakable, drop)


func _start_segment() -> void:
	if not previous_segment_random and randi_range(0, 3) == 0:
		pending_random_steps = randi_range(2, 3)
		previous_segment_random = true
		return
	previous_segment_random = false
	var pattern_index := _pick_pattern()
	if pattern_index == previous_pattern:
		pattern_index = _pick_pattern()
		if pattern_index == previous_pattern:
			pattern_index = (pattern_index + 1) % PATTERN_LIBRARY.PATTERNS.size()
	previous_pattern = pattern_index
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	pattern_center = clampf(last_platform_x, min_x + _lane_span(), screen_width - min_x - _lane_span())
	pattern_direction = -1.0 if randi_range(0, 1) == 0 else 1.0
	for level in PATTERN_LIBRARY.PATTERNS[pattern_index].levels:
		pending_levels.append(level)


func _lane_span() -> float:
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	return minf(120.0, maxf(0.0, (screen_width * 0.5 - min_x) * 0.85))


func _spawn_at(x: float, y: float, force_small: bool = false, breakable: bool = false, force_drop: bool = false) -> void:
	last_platform_x = x
	var is_small := _create_platform(x, y, force_small, breakable)
	platforms_until_enemy -= 1
	if platforms_until_enemy <= 0 and not is_small and not breakable:
		enemy_requested.emit(x, y)
		platforms_until_enemy = randi_range(4, 6)
	platforms_until_drop -= 1
	if force_drop or (breakable and randf() < 0.7) or platforms_until_drop <= 0:
		drop_requested.emit(x, y - 80.0)
		platforms_until_drop = _next_drop_interval()


func _pick_pattern() -> int:
	var total_weight := 0
	for pattern in PATTERN_LIBRARY.PATTERNS:
		total_weight += int(pattern.get("weight", 1))
	var ticket := randi_range(0, total_weight - 1)
	for index in PATTERN_LIBRARY.PATTERNS.size():
		ticket -= int(PATTERN_LIBRARY.PATTERNS[index].get("weight", 1))
		if ticket < 0:
			return index
	return 0


func remove_below(bottom_limit: float) -> void:
	for index in range(platforms.size() - 1, -1, -1):
		if not is_instance_valid(platforms[index]):
			platforms.remove_at(index)
		elif platforms[index].position.y > bottom_limit:
			platforms[index].queue_free()
			platforms.remove_at(index)


func _next_platform_x() -> float:
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	var max_x := screen_width - min_x
	var left_min := maxf(min_x, last_platform_x - PLATFORM_SHIFT_MAX)
	var left_max := minf(max_x, last_platform_x - PLATFORM_SHIFT_MIN)
	var right_min := maxf(min_x, last_platform_x + PLATFORM_SHIFT_MIN)
	var right_max := minf(max_x, last_platform_x + PLATFORM_SHIFT_MAX)
	if left_min <= left_max and (right_min > right_max or randf() < 0.5):
		return randf_range(left_min, left_max)
	if right_min <= right_max:
		return randf_range(right_min, right_max)
	return clampf(last_platform_x, min_x, max_x)


func _next_drop_interval() -> int:
	return 3 if randi_range(0, 1) == 0 else 5


func _create_platform(x: float, y: float, force_small: bool = false, breakable: bool = false) -> bool:
	platforms_until_small -= 1
	var is_small := not breakable and (force_small or platforms_until_small <= 0)
	if is_small:
		platforms_until_small = randi_range(3, 5)
	var platform = (BREAKABLE_SCENE if breakable else PLATFORM_SCENE).instantiate()
	platform.position = Vector2(x, y)
	add_child(platform)
	if not breakable:
		platform.configure(is_small)
	platforms.append(platform)
	return is_small
