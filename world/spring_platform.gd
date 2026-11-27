class_name SpringPlatform
extends StaticBody2D


const FRAMES: Array[Texture2D] = [
	preload("res://media/platform/spring/mushroom_01_idle.png"),
	preload("res://media/platform/spring/mushroom_02_compressed.png"),
	preload("res://media/platform/spring/mushroom_03_release.png"),
	preload("res://media/platform/spring/mushroom_04_recover.png"),
]

var animating := false


func bounce() -> void:
	$JumpSound.play()
	if animating:
		return
	animating = true
	_play_animation()


func _play_animation() -> void:
	var mushroom: Sprite2D = $Mushroom
	for frame in range(1, FRAMES.size()):
		mushroom.texture = FRAMES[frame]
		await get_tree().create_timer(0.12, false).timeout
		if not is_inside_tree():
			return
	mushroom.texture = FRAMES[0]
	animating = false
