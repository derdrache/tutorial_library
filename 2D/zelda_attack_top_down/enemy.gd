extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 300.0

var health := 50

func _physics_process(_delta: float) -> void:
	
	animated_sprite_2d.play("idle_forward")
	
	move_and_slide()

func take_damage(damage):
	health -= damage
	
	if health <= 0:
		set_physics_process(false)
		animated_sprite_2d.play("die")
		await animated_sprite_2d.animation_finished
		queue_free()
