extends Area2D


const SPEED := 600.0


func _physics_process(delta: float) -> void:
	position.y -= SPEED * delta
