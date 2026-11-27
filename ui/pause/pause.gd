class_name PauseUI
extends CanvasLayer


signal pause_changed(paused: bool)

@onready var overlay: ColorRect = $Overlay
@onready var resume_button: TextureButton = $Overlay/Buttons/Resume
@onready var menu_button: TextureButton = $Overlay/Buttons/Menu
@onready var home_button: TextureButton = $Home

var enabled := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.hide()
	home_button.visible = OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())
	resume_button.pressed.connect(resume)
	menu_button.pressed.connect(_go_to_menu)
	home_button.pressed.connect(pause)
	home_button.button_down.connect(_animate_home_press.bind(true))
	home_button.button_up.connect(_animate_home_press.bind(false))
	home_button.pivot_offset = home_button.size * 0.5
	resize(get_viewport().get_visible_rect().size)


func _unhandled_key_input(event: InputEvent) -> void:
	if not enabled or not event.pressed or event.echo or event.keycode != KEY_ESCAPE:
		return
	if overlay.visible:
		resume()
	else:
		pause()
	get_viewport().set_input_as_handled()


func pause() -> void:
	if not enabled or overlay.visible:
		return
	overlay.show()
	home_button.hide()
	get_tree().paused = true
	pause_changed.emit(true)
	resume_button.grab_focus()


func resume() -> void:
	if not overlay.visible:
		return
	get_tree().paused = false
	overlay.hide()
	home_button.visible = OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())
	resume_button.release_focus()
	pause_changed.emit(false)


func disable() -> void:
	enabled = false
	home_button.hide()
	if overlay.visible:
		resume()
		home_button.hide()


func resize(view_size: Vector2) -> void:
	overlay.size = view_size
	var buttons: Control = $Overlay/Buttons
	var scale_factor := minf(1.0, view_size.x / 360.0)
	buttons.scale = Vector2.ONE * scale_factor
	buttons.position = (view_size - buttons.size * scale_factor) * 0.5
	home_button.position = Vector2(view_size.x - home_button.size.x - 16.0, 12.0)


func _go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu/menu.tscn")


func _animate_home_press(pressed: bool) -> void:
	var tween := create_tween()
	tween.tween_property(home_button, "scale", Vector2.ONE * (0.9 if pressed else 1.0), 0.08)


func _exit_tree() -> void:
	if get_tree().paused:
		get_tree().paused = false
