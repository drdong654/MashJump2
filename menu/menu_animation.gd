extends Node2D

const CYCLE_SECONDS := 7.6
const FRONT := preload("res://media/player/idle.png")
const LOOK_LEFT := preload("res://menu/images/mushroom_look_left.png")
const LOOK_RIGHT := preload("res://menu/images/mushroom_look_right.png")
const ENEMY := preload("res://menu/images/menu_monster.png")

var elapsed := 0.0
var hero: Sprite2D
var monster: Sprite2D

func _ready() -> void:
	add_sprite("Background", preload("res://menu/images/background.png"), Vector2(240, 360), Vector2(0.46875, 0.46875), 0)
	add_sprite("Platform", preload("res://menu/images/hero_platform.png"), Vector2(240, 315), Vector2(0.18, 0.18), 1)
	hero = add_sprite("Mushroom", FRONT, Vector2(240, 261), Vector2(0.115, 0.115), 2)
	monster = add_sprite("Monster", ENEMY, Vector2(48, 675), Vector2(0.09, 0.09), 2)
	add_sprite("Bush", preload("res://menu/images/monster_bush.png"), Vector2(61, 679), Vector2(0.11, 0.11), 3)
	_update_animation()

func add_sprite(sprite_name: String, sprite_texture: Texture2D, sprite_position: Vector2, sprite_scale: Vector2, layer: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = sprite_name
	sprite.texture = sprite_texture
	sprite.position = sprite_position
	sprite.scale = sprite_scale
	sprite.z_index = layer
	add_child(sprite)
	return sprite

func _process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, CYCLE_SECONDS)
	_update_animation()


func _update_animation() -> void:
	var peek := smoothstep(5.25, 6.05, elapsed)
	var retreat := smoothstep(6.75, 7.30, elapsed)
	var exposure := peek * (1.0 - retreat)
	monster.position = Vector2(48.0 + 20.0 * exposure, 675.0 - 40.0 * exposure)
	monster.visible = elapsed >= 5.25 and elapsed < 7.30

	if elapsed >= 5.95 and elapsed < 6.35:
		hero.texture = LOOK_LEFT
	elif elapsed >= 6.35 and elapsed < 6.75:
		hero.texture = LOOK_RIGHT
	else:
		hero.texture = FRONT
