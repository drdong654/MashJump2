extends Node2D


const BACKGROUND: Texture2D = preload("res://media/map_1/background.png")
const DROP_TEXTURE: Texture2D = preload("res://media/collectibles/water_drop.png")
const PROJECTILE_TEXTURE: Texture2D = preload("res://media/player/green_projectile_up.png")
const ENEMY_SCRIPT = preload("res://enemy.gd")
const PROJECTILE_SCRIPT = preload("res://projectile.gd")
const SETTINGS = preload("res://menu/settings.gd")
const PLATFORM_TEXTURES = [
	preload("res://media/platform/grass.png"),
	preload("res://media/platform/mushrooms.png"),
	preload("res://media/platform/plain.png"),
	preload("res://media/platform/rocks.png"),
]
const PLATFORM_SPRITE_Y := [13.0, 6.0, 14.0, 17.0]
const SMALL_PLATFORM_TEXTURE: Texture2D = preload("res://media/platform/small.png")
const PLATFORM_SCALE := Vector2(0.18, 0.14)
const PLATFORM_WIDTH := 190.0
const SMALL_PLATFORM_WIDTH := 130.0
const PLATFORM_GAP_MIN := 205.0
const PLATFORM_GAP_MAX := 230.0
const HARD_GAP_MIN := 235.0
const HARD_GAP_MAX := 245.0
const PLATFORM_SHIFT_MIN := 125.0
const PLATFORM_SHIFT_MAX := 260.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D

var screen_size := Vector2(480, 720)
var background_sprite: Sprite2D
var score_label: Label
var help_label: Label
var touch_left_label: Label
var touch_jump_label: Label
var touch_right_label: Label
var touch_shoot_label: Label
var game_over_panel: ColorRect
var game_over_label: Label
var platforms: Array[StaticBody2D] = []
var drops: Array[Area2D] = []
var enemies: Array[Area2D] = []
var projectiles: Array[Area2D] = []
var touches := {}
var highest_platform_y := 0.0
var last_platform_x := 0.0
var platforms_until_drop := 0
var platforms_until_small := 0
var platforms_until_enemy := 0
var platforms_until_challenge := 0
var challenge_steps_remaining := 0
var start_y := 0.0
var best_y := 0.0
var drop_count := 0
var game_over := false


func _ready() -> void:
	randomize()
	var music_stream := $Music.stream.duplicate() as AudioStreamWAV
	music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_stream.loop_begin = 0
	music_stream.loop_end = roundi(music_stream.get_length() * music_stream.mix_rate)
	$Music.stream = music_stream
	$Music.volume_db = SETTINGS.music_volume()
	$Music.play()
	screen_size = get_viewport_rect().size
	_create_background()
	_create_hud()
	camera.position = screen_size * 0.5
	camera.make_current()
	player.position = Vector2(screen_size.x * 0.5, screen_size.y - 145.0)
	player.arena_width = screen_size.x
	player.shot.connect(_create_projectile)
	start_y = player.position.y
	best_y = start_y
	highest_platform_y = screen_size.y - 85.0
	last_platform_x = screen_size.x * 0.5
	platforms_until_drop = _next_drop_interval()
	platforms_until_small = randi_range(3, 5)
	platforms_until_enemy = randi_range(4, 6)
	platforms_until_challenge = randi_range(4, 6)
	_create_platform(last_platform_x, highest_platform_y)
	_spawn_platforms_above()
	_update_score()
	get_viewport().size_changed.connect(_on_viewport_resized)


func _physics_process(_delta: float) -> void:
	if game_over:
		return
	var touch_controls := _touch_controls()
	player.touch_axis = touch_controls.x
	player.touch_jump = touch_controls.y > 0.0
	player.touch_shoot = touch_controls.z > 0.0
	if player.position.y < camera.position.y - screen_size.y * 0.1:
		camera.position.y = player.position.y + screen_size.y * 0.1
	best_y = minf(best_y, player.position.y)
	_spawn_platforms_above()
	_remove_old_objects()
	_update_score()
	if player.position.y > camera.position.y + screen_size.y * 0.5 + 80.0:
		_end_game()


func _input(event: InputEvent) -> void:
	if game_over:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_R or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
				get_tree().reload_current_scene()
		elif event is InputEventScreenTouch and event.pressed:
			get_tree().reload_current_scene()
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		touches[event.index] = event.position


func _touch_controls() -> Vector3:
	var axis := 0.0
	var jump := false
	var shoot := false
	for point in touches.values():
		if point.distance_to(Vector2(screen_size.x * 5.0 / 6.0, screen_size.y - 215.0)) < 48.0:
			shoot = true
		elif point.x < screen_size.x / 3.0:
			axis -= 1.0
		elif point.x > screen_size.x * 2.0 / 3.0:
			axis += 1.0
		else:
			jump = true
	return Vector3(clampf(axis, -1.0, 1.0), 1.0 if jump else 0.0, 1.0 if shoot else 0.0)


func _create_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	background_sprite = Sprite2D.new()
	background_sprite.texture = BACKGROUND
	background_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.add_child(background_sprite)
	_resize_background()


func _resize_background() -> void:
	background_sprite.position = screen_size * 0.5
	var scale_factor := maxf(screen_size.x / BACKGROUND.get_width(), screen_size.y / BACKGROUND.get_height())
	background_sprite.scale = Vector2.ONE * scale_factor


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	score_label = Label.new()
	score_label.position = Vector2(16, 14)
	score_label.add_theme_font_size_override("font_size", 24)
	score_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	score_label.add_theme_constant_override("shadow_offset_x", 2)
	score_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(score_label)
	help_label = Label.new()
	help_label.text = "A/D, ←/→ — ходьба   W/↑ — прыжок   Пробел — выстрел"
	if OS.has_feature("mobile"):
		help_label.text = "◀ ▶ — ходьба   ▲ — прыжок   ✦ — выстрел"
	help_label.add_theme_font_size_override("font_size", 14)
	help_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	layer.add_child(help_label)
	touch_left_label = _make_touch_label(layer, "◀")
	touch_jump_label = _make_touch_label(layer, "▲")
	touch_right_label = _make_touch_label(layer, "▶")
	touch_shoot_label = _make_touch_label(layer, "✦")
	game_over_panel = ColorRect.new()
	game_over_panel.color = Color(0.04, 0.03, 0.1, 0.82)
	game_over_panel.size = screen_size
	game_over_panel.visible = false
	layer.add_child(game_over_panel)
	game_over_label = Label.new()
	game_over_label.size = screen_size
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 30)
	game_over_panel.add_child(game_over_label)
	_position_help()


func _make_touch_label(layer: CanvasLayer, symbol: String) -> Label:
	var label := Label.new()
	label.text = symbol
	label.visible = OS.has_feature("mobile")
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 44)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	layer.add_child(label)
	return label


func _position_help() -> void:
	help_label.position = Vector2(16, screen_size.y - 36)
	touch_left_label.position = Vector2(screen_size.x / 6.0 - 18.0, screen_size.y - 112.0)
	touch_jump_label.position = Vector2(screen_size.x / 2.0 - 18.0, screen_size.y - 112.0)
	touch_right_label.position = Vector2(screen_size.x * 5.0 / 6.0 - 18.0, screen_size.y - 112.0)
	touch_shoot_label.position = Vector2(screen_size.x * 5.0 / 6.0 - 18.0, screen_size.y - 240.0)
	game_over_panel.size = screen_size
	game_over_label.size = screen_size


func _update_score() -> void:
	var height_score := maxi(0, int((start_y - best_y) / 10.0))
	score_label.text = "Капли: %d    Высота: %d" % [drop_count, height_score]


func _spawn_platforms_above() -> void:
	var camera_top := camera.position.y - screen_size.y * 0.5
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
			_create_enemy(last_platform_x, highest_platform_y)
			platforms_until_enemy = randi_range(4, 6)
		platforms_until_drop -= 1
		if platforms_until_drop == 0:
			_create_drop(last_platform_x, highest_platform_y - 80.0)
			platforms_until_drop = _next_drop_interval()


func _next_platform_x(hard: bool) -> float:
	var min_x := PLATFORM_WIDTH * 0.5 + 8.0
	var max_x := screen_size.x - min_x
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
	var platform := StaticBody2D.new()
	platform.position = Vector2(x, y)
	add_child(platform)
	var sprite := Sprite2D.new()
	var texture_index := randi() % PLATFORM_TEXTURES.size()
	sprite.texture = SMALL_PLATFORM_TEXTURE if is_small else PLATFORM_TEXTURES[texture_index]
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = PLATFORM_SCALE
	sprite.position.y = 16.0 if is_small else PLATFORM_SPRITE_Y[texture_index]
	platform.add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(SMALL_PLATFORM_WIDTH if is_small else PLATFORM_WIDTH, 12)
	collision.shape = shape
	collision.position.y = 6.0
	collision.one_way_collision = true
	collision.one_way_collision_margin = 8.0
	platform.add_child(collision)
	platforms.append(platform)
	return is_small


func _create_drop(x: float, y: float) -> void:
	var drop := Area2D.new()
	drop.position = Vector2(x, y)
	add_child(drop)
	var sprite := Sprite2D.new()
	sprite.texture = DROP_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * 0.04
	drop.add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 22.0
	collision.shape = shape
	drop.add_child(collision)
	drop.body_entered.connect(_on_drop_collected.bind(drop))
	drops.append(drop)


func _create_enemy(x: float, platform_y: float) -> void:
	var enemy: Area2D = ENEMY_SCRIPT.new()
	enemy.position = Vector2(x, platform_y - 30.0)
	enemy.left_limit = x - PLATFORM_WIDTH * 0.5 + 35.0
	enemy.right_limit = x + PLATFORM_WIDTH * 0.5 - 35.0
	enemy.direction = -1.0 if randi_range(0, 1) == 0 else 1.0
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = preload("res://media/enemy/idle_1.png")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * 0.1
	enemy.add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	collision.name = "CollisionShape2D"
	collision.shape = shape
	enemy.add_child(collision)
	add_child(enemy)
	enemy.body_entered.connect(_on_enemy_touched.bind(enemy))
	enemies.append(enemy)


func _create_projectile(origin: Vector2) -> void:
	if game_over:
		return
	var projectile: Area2D = PROJECTILE_SCRIPT.new()
	projectile.position = origin
	add_child(projectile)
	var sprite := Sprite2D.new()
	sprite.texture = PROJECTILE_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * 0.085
	projectile.add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 11.0
	collision.shape = shape
	projectile.add_child(collision)
	projectile.area_entered.connect(_on_projectile_hit.bind(projectile))
	projectiles.append(projectile)
	$ShotSound.play()


func _on_enemy_touched(body: Node2D, enemy: Area2D) -> void:
	if body != player or not enemies.has(enemy) or game_over:
		return
	if player.stomp_grace > 0.0 and player.global_position.y < enemy.global_position.y - 20.0:
		enemies.erase(enemy)
		enemy.call("die")
		player.bounce_from_enemy()
		$EnemyDeathSound.play()
	else:
		_end_game()


func _on_projectile_hit(area: Area2D, projectile: Area2D) -> void:
	if game_over or not enemies.has(area) or not projectiles.has(projectile):
		return
	enemies.erase(area)
	projectiles.erase(projectile)
	area.call("die")
	projectile.queue_free()
	$EnemyDeathSound.play()


func _on_drop_collected(body: Node2D, drop: Area2D) -> void:
	if game_over or body != player:
		return
	drop_count += 1
	drops.erase(drop)
	drop.queue_free()
	$DropSound.play()
	_update_score()


func _remove_old_objects() -> void:
	var bottom_limit := camera.position.y + screen_size.y * 0.5 + 220.0
	for index in range(platforms.size() - 1, -1, -1):
		if platforms[index].position.y > bottom_limit:
			platforms[index].queue_free()
			platforms.remove_at(index)
	for index in range(drops.size() - 1, -1, -1):
		if drops[index].position.y > bottom_limit:
			drops[index].queue_free()
			drops.remove_at(index)
	for index in range(enemies.size() - 1, -1, -1):
		if enemies[index].position.y > bottom_limit:
			enemies[index].queue_free()
			enemies.remove_at(index)
	var top_limit := camera.position.y - screen_size.y * 0.5 - 80.0
	for index in range(projectiles.size() - 1, -1, -1):
		if projectiles[index].position.y < top_limit:
			projectiles[index].queue_free()
			projectiles.remove_at(index)


func _end_game() -> void:
	game_over = true
	$Music.stop()
	$LoseSound.play()
	player.set_physics_process(false)
	for enemy in enemies:
		enemy.set_physics_process(false)
	for projectile in projectiles:
		projectile.set_physics_process(false)
	game_over_label.text = "Игра окончена\nСобрано капель: %d\n\nR / Пробел / касание — заново" % drop_count
	game_over_panel.visible = true


func _on_viewport_resized() -> void:
	screen_size = get_viewport_rect().size
	player.arena_width = screen_size.x
	camera.position.x = screen_size.x * 0.5
	_resize_background()
	_position_help()
