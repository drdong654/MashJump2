extends Node2D

@export var test_mode := false

const BACKGROUND: Texture2D = preload("res://media/map_1/background.png")
const DROP_SCENE = preload("res://world/drop.tscn")
const DROP_SPLASH_SCENE = preload("res://world/drop_splash.tscn")
const ENEMY_SCENE = preload("res://world/enemy.tscn")
const PROJECTILE_SCENE = preload("res://world/projectile.tscn")
const SETTINGS = preload("res://menu/settings.gd")
const HEIGHT_RULES = preload("res://systems/height_rules.gd")

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var generator: PlatformGenerator = $PlatformGenerator
@onready var hud: GameHUD = $HUD
@onready var touch_controls: TouchControls = $TouchControls
@onready var game_over_ui: GameOverUI = $GameOver
@onready var pause_ui: PauseUI = $Pause
@onready var background_sprite: Sprite2D = $Background/Sprite2D

var screen_size := Vector2(480, 720)
var drops: Array[Area2D] = []
var enemies: Array[Area2D] = []
var projectiles: Array[Area2D] = []
var start_y := 0.0
var best_y := 0.0
var drop_count := 0
var game_over := false
var web_music_started := false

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
	_resize_background()
	hud.resize(screen_size)
	touch_controls.resize(screen_size)
	game_over_ui.resize(screen_size)
	camera.position = screen_size * 0.5
	camera.make_current()
	player.position = Vector2(screen_size.x * 0.5, screen_size.y - 135.0)
	player.arena_width = screen_size.x
	player.shot.connect(_create_projectile)
	start_y = player.position.y
	best_y = start_y
	generator.enemy_requested.connect(_create_enemy)
	generator.drop_requested.connect(_create_drop)
	if test_mode:
		generator.initialize_test_level(screen_size, start_y)
	else:
		generator.initialize(screen_size, start_y)
	pause_ui.pause_changed.connect(_on_pause_changed)
	_update_score()
	get_viewport().size_changed.connect(_on_viewport_resized)

func _physics_process(_delta: float) -> void:
	if game_over:
		return
	var controls: Vector3 = touch_controls.controls()
	player.touch_axis = controls.x
	player.touch_jump = controls.y > 0.0
	player.touch_shoot = controls.z > 0.0
	if player.position.y < camera.position.y - screen_size.y * 0.1:
		camera.position.y = player.position.y + screen_size.y * 0.1
	best_y = minf(best_y, player.position.y)
	if not test_mode:
		generator.generate_above(camera.position.y - screen_size.y * 0.5)
	_remove_old_objects()
	_update_score()
	if player.position.y > camera.position.y + screen_size.y * 0.5:
		_end_game()

func _input(event: InputEvent) -> void:
	if OS.has_feature("web") and not web_music_started:
		if (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
			web_music_started = true
			$Music.stop()
			$Music.play()
	if not game_over:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			get_tree().reload_current_scene()
	elif event is InputEventScreenTouch and event.pressed:
		get_tree().reload_current_scene()

func _resize_background() -> void:
	background_sprite.position = screen_size * 0.5
	var scale_factor := maxf(screen_size.x / BACKGROUND.get_width(), screen_size.y / BACKGROUND.get_height())
	background_sprite.scale = Vector2.ONE * scale_factor

func _update_score() -> void:
	var height_score := int(HEIGHT_RULES.meters_from_y(start_y, best_y))
	hud.update_score(drop_count, height_score)

func _create_drop(x: float, y: float) -> void:
	var drop: Area2D = DROP_SCENE.instantiate()
	drop.position = Vector2(x, y)
	add_child(drop)
	drop.body_entered.connect(_on_drop_collected.bind(drop))
	drops.append(drop)

func _create_enemy(x: float, platform_y: float) -> void:
	var enemy: Area2D = ENEMY_SCENE.instantiate()
	enemy.position = Vector2(x, platform_y - 30.0)
	enemy.left_limit = x - 190.0 * 0.5 + 35.0
	enemy.right_limit = x + 190.0 * 0.5 - 35.0
	enemy.direction = -1.0 if randi_range(0, 1) == 0 else 1.0
	add_child(enemy)
	enemy.body_entered.connect(_on_enemy_touched.bind(enemy))
	enemies.append(enemy)

func _create_projectile(origin: Vector2) -> void:
	if game_over:
		return
	var projectile: Area2D = PROJECTILE_SCENE.instantiate()
	projectile.position = origin
	add_child(projectile)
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
	if game_over or body != player or not drops.has(drop):
		return
	drop_count += 1
	drops.erase(drop)
	var splash: Sprite2D = DROP_SPLASH_SCENE.instantiate()
	add_child(splash)
	splash.global_position = drop.global_position
	drop.queue_free()
	$DropSound.play()
	_update_score()

func _remove_old_objects() -> void:
	var bottom_limit := camera.position.y + screen_size.y * 0.5 + 220.0
	generator.remove_below(camera.position.y + screen_size.y * 0.5 + 44.0)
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
	pause_ui.disable()
	$Music.stop()
	$LoseSound.play()
	player.set_physics_process(false)
	for enemy in enemies:
		enemy.set_physics_process(false)
	for projectile in projectiles:
		projectile.set_physics_process(false)
	game_over_ui.show_game_over(drop_count, int(HEIGHT_RULES.meters_from_y(start_y, best_y)))

func _on_viewport_resized() -> void:
	screen_size = get_viewport_rect().size
	player.arena_width = screen_size.x
	camera.position.x = screen_size.x * 0.5
	generator.screen_width = screen_size.x
	_resize_background()
	hud.resize(screen_size)
	touch_controls.resize(screen_size)
	game_over_ui.resize(screen_size)
	pause_ui.resize(screen_size)


func _on_pause_changed(_paused: bool) -> void:
	touch_controls.touches.clear()
