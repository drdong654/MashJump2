class_name PlatformGenerator
extends Node2D


signal enemy_requested(x: float, platform_y: float)
signal drop_requested(x: float, y: float)

const PLATFORM_SCENE = preload("res://world/platform.tscn")
const BREAKABLE_SCENE = preload("res://world/breakable_platform.tscn")
const SPRING_SCENE = preload("res://world/spring_platform.tscn")
const MOVING_SCENE = preload("res://world/moving_platform.tscn")
const PATTERN_LIBRARY = preload("res://systems/platform_patterns.gd")
const HEIGHT_RULES = preload("res://systems/height_rules.gd")
const PLATFORM_WIDTH := 190.0
const PLATFORM_GAP_MIN := 170.0
const PLATFORM_GAP_MAX := 210.0
const PLATFORM_SHIFT_MIN := 125.0
const PLATFORM_SHIFT_MAX := 260.0

var screen_width := 480.0
var test_mode := false
var highest_platform_y := 0.0
var starting_platform_y := 0.0
var last_platform_x := 0.0
var platforms_until_drop := 0
var platforms_until_small := 0
var platforms_until_enemy := 0
var pending_levels: Array[Dictionary] = []
var pending_random_steps := 0
var recovery_steps := 0
var recovery_after_pattern := false
var safe_next_level := false
var level_has_hazard := false
var pattern_center := 0.0
var pattern_direction := 1.0
var previous_pattern := -1
var previous_segment_random := false
var platforms: Array[StaticBody2D] = []


func initialize(view_size: Vector2, start_y: float) -> void:
	screen_width = view_size.x
	highest_platform_y = view_size.y - 85.0
	starting_platform_y = start_y
	last_platform_x = view_size.x * 0.5
	platforms_until_drop = _next_drop_interval()
	platforms_until_small = randi_range(3, 5)
	platforms_until_enemy = _next_enemy_interval()
	_create_platform(last_platform_x, highest_platform_y)
	generate_above(0.0)


func initialize_test_level(view_size: Vector2, start_y: float) -> void:
	test_mode = true
	screen_width = view_size.x
	starting_platform_y = start_y
	var center := view_size.x * 0.5
	var base_y := view_size.y - 85.0
	highest_platform_y = base_y - 850.0
	last_platform_x = center
	_create_platform(center, base_y)
	_create_platform(center - 90.0, base_y - 170.0, true)
	_create_platform(center + 80.0, base_y - 340.0, false, true)
	_create_platform(center, base_y - 510.0, false, false, false, true)
	_create_platform(center, base_y - 680.0, false, false, false, false, true)
	_create_platform(center + 80.0, base_y - 850.0)


func generate_above(camera_top: float) -> void:
	while highest_platform_y > camera_top - 280.0:
		if pending_levels.is_empty() and pending_random_steps == 0:
			_start_segment()
		var next_gap := randf_range(PLATFORM_GAP_MIN, PLATFORM_GAP_MAX) if pending_random_steps > 0 else float(pending_levels[0].gap)
		if HEIGHT_RULES.is_rest_zone(_meters_at(highest_platform_y - next_gap)):
			highest_platform_y -= 180.0
			level_has_hazard = false
			_spawn_at(last_platform_x, highest_platform_y, false, false, false, true)
			safe_next_level = false
			continue
		if pending_random_steps > 0:
			pending_random_steps -= 1
			highest_platform_y -= next_gap
			level_has_hazard = false
			var safe := recovery_steps > 0 or safe_next_level
			recovery_steps = maxi(0, recovery_steps - 1)
			var breakable := not safe and randf() < _random_breakable_chance()
			var spring := not safe and not breakable and randf() < _random_spring_chance()
			var moving := not safe and not breakable and not spring and randf() < _random_moving_chance()
			_spawn_at(_next_platform_x(), highest_platform_y, false, breakable, false, safe, spring, moving)
			safe_next_level = level_has_hazard
		else:
			if safe_next_level and _level_has_special(pending_levels[0]):
				highest_platform_y -= PLATFORM_GAP_MIN
				level_has_hazard = false
				_spawn_at(last_platform_x, highest_platform_y, false, false, false, true)
				safe_next_level = false
				continue
			var level: Dictionary = pending_levels.pop_front()
			highest_platform_y -= float(level.gap)
			level_has_hazard = false
			var safe := safe_next_level
			for lane_index in level.lanes.size():
				var lane: float = level.lanes[lane_index]
				var x: float = pattern_center + float(lane) * pattern_direction * _lane_span()
				var breakable: bool = level.get("breakable", false) or lane_index in level.get("breakable_lanes", [])
				var spring: bool = level.get("spring", false) or lane_index in level.get("spring_lanes", [])
				var moving: bool = level.get("moving", false) or lane_index in level.get("moving_lanes", [])
				var drop: bool = level.get("drop", false) or lane_index in level.get("drop_lanes", [])
				_spawn_at(x, highest_platform_y, level.get("small", false), breakable, drop, safe, spring, moving)
			safe_next_level = level_has_hazard


func _start_segment() -> void:
	if recovery_after_pattern:
		pending_random_steps = 2
		recovery_steps = 2
		recovery_after_pattern = false
		previous_segment_random = true
		return
	if not previous_segment_random and randi_range(0, 3) == 0:
		pending_random_steps = randi_range(2, 3)
		previous_segment_random = true
		return
	previous_segment_random = false
	var pattern_index := _pick_pattern()
	previous_pattern = pattern_index
	recovery_after_pattern = int(PATTERN_LIBRARY.PATTERNS[pattern_index].difficulty) >= 2
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	pattern_center = clampf(last_platform_x, min_x + _lane_span(), screen_width - min_x - _lane_span())
	pattern_direction = -1.0 if randi_range(0, 1) == 0 else 1.0
	for level in PATTERN_LIBRARY.PATTERNS[pattern_index].levels:
		pending_levels.append(level)


func _lane_span() -> float:
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	return minf(120.0, maxf(0.0, (screen_width * 0.5 - min_x) * 0.85))


func _spawn_at(x: float, y: float, force_small: bool = false, breakable: bool = false, force_drop: bool = false, safe: bool = false, spring: bool = false, moving: bool = false) -> void:
	last_platform_x = x
	if safe:
		force_small = false
		breakable = false
		spring = false
		moving = false
	var is_small := _create_platform(x, y, force_small, breakable, safe, spring, moving)
	platforms_until_enemy -= 1
	if platforms_until_enemy <= 0 and not is_small and not breakable and not spring and not moving and not safe:
		enemy_requested.emit(x, y)
		platforms_until_enemy = _next_enemy_interval()
		level_has_hazard = true
	if breakable or moving:
		level_has_hazard = true
	platforms_until_drop -= 1
	if not moving and (force_drop or platforms_until_drop <= 0 or (breakable and platforms_until_drop <= 1 and randf() < 0.7)):
		drop_requested.emit(x, y - 80.0)
		platforms_until_drop = _next_drop_interval()


func _pick_pattern() -> int:
	var difficulty := HEIGHT_RULES.difficulty(_height_meters())
	var total_weight := 0
	for index in PATTERN_LIBRARY.PATTERNS.size():
		if index != previous_pattern:
			total_weight += _weight_for_pattern(index, difficulty)
	var ticket := randi_range(0, total_weight - 1)
	for index in PATTERN_LIBRARY.PATTERNS.size():
		if index == previous_pattern:
			continue
		ticket -= _weight_for_pattern(index, difficulty)
		if ticket < 0:
			return index
	return 0


func _weight_for_pattern(index: int, difficulty: float) -> int:
	var pattern: Dictionary = PATTERN_LIBRARY.PATTERNS[index]
	if pattern.name == "moving_crossing":
		return 2 if _height_meters() >= 50.0 else 0
	return _pattern_weight(int(pattern.difficulty), difficulty)


func _pattern_weight(pattern_difficulty: int, difficulty: float) -> int:
	match pattern_difficulty:
		0:
			return maxi(1, roundi(5.0 - difficulty * 0.5))
		1:
			return maxi(0, roundi(difficulty - 1.5))
		2:
			return maxi(0, roundi((difficulty - 3.0) * 0.75))
		3:
			return maxi(0, roundi((difficulty - 6.0) * 0.5))
	return 0


func _level_has_special(level: Dictionary) -> bool:
	return level.get("breakable", false) or not level.get("breakable_lanes", []).is_empty() or level.get("spring", false) or not level.get("spring_lanes", []).is_empty() or level.get("moving", false) or not level.get("moving_lanes", []).is_empty()


func _meters_at(y: float) -> float:
	return HEIGHT_RULES.meters_from_y(starting_platform_y, y)


func _height_meters() -> float:
	return _meters_at(highest_platform_y)


func _random_breakable_chance() -> float:
	return clampf((HEIGHT_RULES.difficulty(_height_meters()) - 2.0) * 0.05, 0.0, 0.4)


func _random_spring_chance() -> float:
	return clampf((HEIGHT_RULES.difficulty(_height_meters()) - 1.5) * 0.015, 0.0, 0.1)


func _random_moving_chance() -> float:
	if _height_meters() < 50.0:
		return 0.0
	return clampf(0.03 + (_height_meters() - 50.0) * 0.0001, 0.03, 0.08)


func _next_enemy_interval() -> int:
	var interval := HEIGHT_RULES.enemy_interval(_height_meters())
	return randi_range(interval.x, interval.y)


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
	var interval := HEIGHT_RULES.drop_interval(_height_meters())
	return randi_range(interval.x, interval.y)


func _create_platform(x: float, y: float, force_small: bool = false, breakable: bool = false, safe: bool = false, spring: bool = false, moving: bool = false) -> bool:
	platforms_until_small -= 1
	var is_small := force_small if test_mode else not safe and not breakable and not spring and not moving and HEIGHT_RULES.difficulty(_height_meters()) >= 2.0 and (force_small or platforms_until_small <= 0)
	if is_small:
		platforms_until_small = randi_range(3, 5)
	var platform = (BREAKABLE_SCENE if breakable else SPRING_SCENE if spring else MOVING_SCENE if moving else PLATFORM_SCENE).instantiate()
	platform.position = Vector2(x, y)
	add_child(platform)
	if moving:
		platform.configure_motion(screen_width)
	elif not breakable and not spring:
		platform.configure(is_small)
	platforms.append(platform)
	return is_small
