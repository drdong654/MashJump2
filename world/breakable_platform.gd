class_name BreakablePlatform
extends StaticBody2D


const FRAME_TIME := 0.35
const FRAMES: Array[Texture2D] = [
	preload("res://media/platform/breakable/01_intact.png"),
	preload("res://media/platform/breakable/02_cracked.png"),
	preload("res://media/platform/breakable/03_fractured.png"),
	preload("res://media/platform/breakable/04_broken.png"),
]

var breaking := false


func start_breaking() -> void:
	if breaking:
		return
	breaking = true
	_crumble()


func _crumble() -> void:
	for frame in range(1, FRAMES.size()):
		await get_tree().create_timer(FRAME_TIME, false).timeout
		if not is_inside_tree():
			return
		$Sprite2D.texture = FRAMES[frame]
	$CollisionShape2D.set_deferred("disabled", true)
	var tween := create_tween().set_parallel(true)
	tween.tween_property($Sprite2D, "position:y", 110.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property($Sprite2D, "modulate:a", 0.0, 0.55)
	await tween.finished
	queue_free()
