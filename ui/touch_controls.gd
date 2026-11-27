class_name TouchControls
extends CanvasLayer


var touches := {}
var screen_size := Vector2(480, 720)
var button_size := 76.0


func _ready() -> void:
	for button in get_children():
		button.visible = OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())
	resize(get_viewport().get_visible_rect().size)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		touches[event.index] = event.position


func resize(view_size: Vector2) -> void:
	screen_size = view_size
	button_size = clampf(screen_size.x * 0.16, 60.0, 76.0)
	var edge := button_size * 0.75
	var gap := button_size * 1.2
	var center_y := screen_size.y - button_size * 0.85
	for button in get_children():
		button.size = Vector2.ONE * button_size
	$Left.position = Vector2(edge, center_y) - $Left.size * 0.5
	$Right.position = Vector2(edge + gap, center_y) - $Right.size * 0.5
	$Jump.position = Vector2(screen_size.x - edge - gap, center_y) - $Jump.size * 0.5
	$Attack.position = Vector2(screen_size.x - edge, center_y) - $Attack.size * 0.5


func controls() -> Vector3:
	var axis := 0.0
	var jump := false
	var attack := false
	for point in touches.values():
		if _hits($Attack, point):
			attack = true
		elif _hits($Jump, point):
			jump = true
		elif _hits($Left, point):
			axis -= 1.0
		elif _hits($Right, point):
			axis += 1.0
	$Left.modulate.a = 1.0 if axis < 0.0 else 0.8
	$Right.modulate.a = 1.0 if axis > 0.0 else 0.8
	$Jump.modulate.a = 1.0 if jump else 0.8
	$Attack.modulate.a = 1.0 if attack else 0.8
	return Vector3(clampf(axis, -1.0, 1.0), 1.0 if jump else 0.0, 1.0 if attack else 0.0)


func _hits(button: Control, point: Vector2) -> bool:
	return point.distance_to(button.position + button.size * 0.5) <= button_size * 0.52
