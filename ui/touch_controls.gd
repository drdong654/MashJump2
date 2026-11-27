class_name TouchControls
extends CanvasLayer


var touches := {}
var screen_size := Vector2(480, 720)


func _ready() -> void:
	for label in get_children():
		label.visible = OS.has_feature("mobile")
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
	$Left.position = Vector2(screen_size.x / 6.0 - 18.0, screen_size.y - 112.0)
	$Jump.position = Vector2(screen_size.x / 2.0 - 18.0, screen_size.y - 112.0)
	$Right.position = Vector2(screen_size.x * 5.0 / 6.0 - 18.0, screen_size.y - 112.0)
	$Shoot.position = Vector2(screen_size.x * 5.0 / 6.0 - 18.0, screen_size.y - 240.0)


func controls() -> Vector3:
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
