class_name GameHUD
extends CanvasLayer


func _ready() -> void:
	$Help.visible = not (OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available()))
	$Help.text = "A/D, ←/→ — ходьба   W/↑ — прыжок   Пробел — выстрел"
	resize(get_viewport().get_visible_rect().size)


func resize(view_size: Vector2) -> void:
	$Help.position = Vector2(16, view_size.y - 36)


func update_score(drops: int, height: int) -> void:
	$Score.text = "Капли: %d    Высота: %d м" % [drops, height]
