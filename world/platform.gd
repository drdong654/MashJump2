class_name GamePlatform
extends StaticBody2D


const TEXTURES = [
	preload("res://media/platform/grass.png"),
	preload("res://media/platform/mushrooms.png"),
	preload("res://media/platform/plain.png"),
	preload("res://media/platform/rocks.png"),
]
const SPRITE_Y := [13.0, 6.0, 14.0, 17.0]
const SMALL_TEXTURE: Texture2D = preload("res://media/platform/small.png")


func configure(is_small: bool) -> void:
	var sprite: Sprite2D = $Sprite2D
	var shape: RectangleShape2D = $CollisionShape2D.shape
	var texture_index := randi() % TEXTURES.size()
	sprite.texture = SMALL_TEXTURE if is_small else TEXTURES[texture_index]
	sprite.position.y = 16.0 if is_small else SPRITE_Y[texture_index]
	shape.size.x = 130.0 if is_small else 190.0
