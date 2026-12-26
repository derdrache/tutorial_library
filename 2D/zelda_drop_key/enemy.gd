@tool
extends CharacterBody2D

@export var hasKey = false:
	set(value):
		hasKey = value
		if Engine.is_editor_hint():
			%keySprite.visible = hasKey

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var key_sprite: Sprite2D = %keySprite

const KEY_SCENE = preload("uid://8iup1xft6po8")

const SPEED = 300.0

var health := 50

func _ready() -> void:
	key_sprite.hide()

func _physics_process(_delta: float) -> void:
	
	animated_sprite_2d.play("idle_forward")
	
	move_and_slide()

func take_damage(damage):
	health -= damage
	
	if health <= 0:
		await _die_animation()
		if hasKey:
			_drop_key()
		queue_free()

func _die_animation():
	set_physics_process(false)
	animated_sprite_2d.play("die")
	await animated_sprite_2d.animation_finished	

func _drop_key():
	var keyScene = KEY_SCENE.instantiate()
	get_tree().current_scene.add_child(keyScene)
	keyScene.global_position = global_position
