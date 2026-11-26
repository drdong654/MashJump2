extends Control

const SETTINGS = preload("res://menu/settings.gd")
const ANIMATION = preload("res://menu/menu_animation.tscn")
const MUSIC = preload("res://media/sounds/Mash_background.wav")
const CLICK = preload("res://menu/sound_menu/klick.wav")

var stage: Control
var settings_panel: Control
var music: AudioStreamPlayer
var click_sound: AudioStreamPlayer


func _ready() -> void:
	stage = Control.new()
	stage.name = "Stage"
	stage.size = Vector2(480, 720)
	add_child(stage)
	stage.add_child(ANIMATION.instantiate())

	music = AudioStreamPlayer.new()
	var loop_stream := MUSIC.duplicate() as AudioStreamWAV
	loop_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop_stream.loop_end = roundi(loop_stream.get_length() * loop_stream.mix_rate)
	music.stream = loop_stream
	music.volume_db = SETTINGS.music_volume()
	add_child(music)
	music.play()
	click_sound = AudioStreamPlayer.new()
	click_sound.stream = CLICK
	add_child(click_sound)

	_add_button("Play", "button_play", 365.0, _play)
	_add_button("Settings", "button_settings", 458.0, _open_settings)
	_add_button("Exit", "button_exit", 551.0, _exit_game)
	_create_settings_panel()
	_resize_stage()
	get_viewport().size_changed.connect(_resize_stage)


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


func _create_settings_panel() -> void:
	settings_panel = Control.new()
	settings_panel.name = "SettingsPanel"
	settings_panel.position = Vector2(55, 350)
	settings_panel.size = Vector2(370, 245)
	settings_panel.visible = false
	stage.add_child(settings_panel)
	var background := ColorRect.new()
	background.color = Color(0.10, 0.06, 0.21, 0.94)
	background.size = settings_panel.size
	settings_panel.add_child(background)
	var title := Label.new()
	title.text = "Музыка"
	title.position = Vector2(32, 28)
	title.add_theme_font_size_override("font_size", 28)
	settings_panel.add_child(title)
	var slider := HSlider.new()
	slider.name = "MusicVolume"
	slider.position = Vector2(32, 94)
	slider.size = Vector2(306, 36)
	slider.min_value = -40.0
	slider.max_value = -6.0
	slider.step = 1.0
	slider.value = SETTINGS.music_volume()
	slider.value_changed.connect(_set_music_volume)
	settings_panel.add_child(slider)
	var close := Button.new()
	close.text = "Назад"
	close.position = Vector2(116, 162)
	close.size = Vector2(138, 48)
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


func _open_settings() -> void:
	click_sound.play()
	settings_panel.show()
	for name in ["Play", "Settings", "Exit"]:
		stage.get_node(name).hide()


func _close_settings() -> void:
	click_sound.play()
	settings_panel.hide()
	for name in ["Play", "Settings", "Exit"]:
		stage.get_node(name).show()


func _set_music_volume(value: float) -> void:
	music.volume_db = value
	SETTINGS.save_music_volume(value)


func _exit_game() -> void:
	click_sound.play()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()
