extends Control

const SETTINGS = preload("res://menu/settings.gd")
const ANIMATION = preload("res://menu/menu_animation.tscn")
const MUSIC = preload("res://media/sounds/Mash_background.wav")
const CLICK = preload("res://menu/sound_menu/klick.wav")
const MENU_BUTTON = preload("res://ui/pause/images/button_menu.png")
const MENU_BUTTON_PRESSED = preload("res://ui/pause/images/button_menu_pressed.png")

var stage: Control
var menu_animation: Node2D
var settings_panel: Control
var music: AudioStreamPlayer
var click_sound: AudioStreamPlayer
var web_music_started := false


func _ready() -> void:
	stage = Control.new()
	stage.name = "Stage"
	stage.size = Vector2(480, 720)
	add_child(stage)
	menu_animation = ANIMATION.instantiate()
	stage.add_child(menu_animation)

	music = AudioStreamPlayer.new()
	var loop_stream := MUSIC.duplicate() as AudioStreamWAV
	loop_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop_stream.loop_end = roundi(loop_stream.get_length() * loop_stream.mix_rate)
	music.stream = loop_stream
	music.volume_db = SETTINGS.music_volume()
	add_child(music)
	if not OS.has_feature("web"):
		music.play()
	click_sound = AudioStreamPlayer.new()
	click_sound.stream = CLICK
	add_child(click_sound)

	_add_button("Play", "button_play", 365.0, _play)
	_add_button("Settings", "button_settings", 458.0, _open_settings)
	_add_button("Exit", "button_exit", 551.0, _exit_game)
	_add_admin_button()
	_create_settings_panel()
	_resize_stage()
	get_viewport().size_changed.connect(_resize_stage)


func _input(event: InputEvent) -> void:
	if not OS.has_feature("web") or web_music_started:
		return
	if (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		web_music_started = true
		music.stop()
		music.play()


func _add_button(button_name: String, image_name: String, y: float, callback: Callable) -> void:
	var button := TextureButton.new()
	button.name = button_name
	button.position = Vector2(95, y)
	button.size = Vector2(290, 96)
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_SCALE
	button.texture_normal = load("res://menu/images/%s.png" % image_name)
	button.texture_pressed = load("res://menu/images/%s_pressed.png" % image_name)
	button.pressed.connect(callback)
	stage.add_child(button)


func _add_admin_button() -> void:
	var button := Button.new()
	button.name = "Admin"
	button.text = "[admin]"
	button.position = Vector2(370, 676)
	button.size = Vector2(96, 32)
	button.add_theme_font_size_override("font_size", 16)
	button.pressed.connect(_open_test_level)
	stage.add_child(button)


func _create_settings_panel() -> void:
	settings_panel = Control.new()
	settings_panel.name = "SettingsPanel"
	settings_panel.size = Vector2(480, 720)
	settings_panel.visible = false
	stage.add_child(settings_panel)
	var background := Sprite2D.new()
	background.name = "Background"
	background.texture = preload("res://menu/images/background.png")
	background.position = Vector2(240, 360)
	background.scale = Vector2.ONE * 0.46875
	settings_panel.add_child(background)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.09, 0.35)
	shade.size = settings_panel.size
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_panel.add_child(shade)
	var heading := Label.new()
	heading.text = "Настройки"
	heading.position = Vector2(55, 62)
	heading.add_theme_font_size_override("font_size", 36)
	settings_panel.add_child(heading)
	var music_card := ColorRect.new()
	music_card.name = "MusicCard"
	music_card.position = Vector2(55, 150)
	music_card.size = Vector2(370, 130)
	music_card.color = Color(0.12, 0.07, 0.23, 0.90)
	music_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_panel.add_child(music_card)
	var title := Label.new()
	title.text = "Музыка"
	title.position = Vector2(20, 15)
	title.add_theme_font_size_override("font_size", 28)
	music_card.add_child(title)
	var slider := HSlider.new()
	slider.name = "MusicVolume"
	slider.position = Vector2(20, 72)
	slider.size = Vector2(330, 36)
	slider.min_value = -40.0
	slider.max_value = -6.0
	slider.step = 1.0
	slider.value = SETTINGS.music_volume()
	slider.value_changed.connect(_set_music_volume)
	music_card.add_child(slider)
	var controls_card := ColorRect.new()
	controls_card.name = "ControlsCard"
	controls_card.position = Vector2(55, 310)
	controls_card.size = Vector2(370, 230)
	controls_card.color = Color(0.12, 0.07, 0.23, 0.90)
	controls_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_panel.add_child(controls_card)
	var controls_title := Label.new()
	controls_title.text = "Управление"
	controls_title.position = Vector2(20, 15)
	controls_title.add_theme_font_size_override("font_size", 28)
	controls_card.add_child(controls_title)
	var controls_text := Label.new()
	controls_text.name = "ControlsText"
	controls_text.text = "◀ / ▶ — ходьба\n▲ — прыжок\n● — атака\nДомик вверху — пауза" if OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available()) else "A/D или ←/→ — ходьба\nW или ↑ — прыжок\nПробел — выстрел\nEsc — пауза"
	controls_text.position = Vector2(20, 65)
	controls_text.size = Vector2(330, 150)
	controls_text.add_theme_font_size_override("font_size", 20)
	controls_text.add_theme_constant_override("line_spacing", 8)
	controls_card.add_child(controls_text)
	var close := TextureButton.new()
	close.name = "MenuButton"
	close.position = Vector2(95, 570)
	close.size = Vector2(290, 96)
	close.ignore_texture_size = true
	close.stretch_mode = TextureButton.STRETCH_SCALE
	close.texture_normal = MENU_BUTTON
	close.texture_pressed = MENU_BUTTON_PRESSED
	close.pressed.connect(_close_settings)
	settings_panel.add_child(close)


func _resize_stage() -> void:
	var viewport_size := get_viewport_rect().size
	var scale_factor := minf(viewport_size.x / 480.0, viewport_size.y / 720.0)
	stage.scale = Vector2.ONE * scale_factor
	stage.position = (viewport_size - stage.size * scale_factor) * 0.5


func _play() -> void:
	click_sound.play()
	await get_tree().create_timer(0.12).timeout
	get_tree().change_scene_to_file("res://main.tscn")


func _open_test_level() -> void:
	click_sound.play()
	await get_tree().create_timer(0.12).timeout
	get_tree().change_scene_to_file("res://test_level.tscn")


func _open_settings() -> void:
	click_sound.play()
	menu_animation.hide()
	menu_animation.set_process(false)
	settings_panel.show()
	for name in ["Play", "Settings", "Exit", "Admin"]:
		stage.get_node(name).hide()


func _close_settings() -> void:
	click_sound.play()
	settings_panel.hide()
	menu_animation.show()
	menu_animation.set_process(true)
	for name in ["Play", "Settings", "Exit", "Admin"]:
		stage.get_node(name).show()


func _set_music_volume(value: float) -> void:
	music.volume_db = value
	SETTINGS.save_music_volume(value)


func _exit_game() -> void:
	click_sound.play()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()
