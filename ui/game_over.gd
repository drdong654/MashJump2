class_name GameOverUI
extends CanvasLayer


func _ready() -> void:
	hide_game_over()
	resize(get_viewport().get_visible_rect().size)


func resize(view_size: Vector2) -> void:
	$Panel.size = view_size
	$Panel/Message.size = view_size


func show_game_over(drops: int) -> void:
	$Panel/Message.text = "Игра окончена\nСобрано капель: %d\n\nR / Пробел / касание — заново" % drops
	$Panel.visible = true


func hide_game_over() -> void:
	$Panel.visible = false
