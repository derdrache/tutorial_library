extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0

const ENERGY_BALL = preload("uid://bypqj7p7pbptf")

var lastDirection: float = 1

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("attack"):
		var shootDirection: Vector2 = Vector2.RIGHT
		if lastDirection < 0:
			shootDirection = Vector2.LEFT
		_shoot_energy_ball(shootDirection)

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		lastDirection = direction
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	_set_animation()

	move_and_slide()

func _shoot_energy_ball(direction):
	var energyBall = ENERGY_BALL.instantiate()

	energyBall.direction = direction
		
	get_tree().current_scene.add_child(energyBall)
	
	energyBall.global_position = global_position

func _set_animation():
	if velocity.x > 0:
		animated_sprite_2d.flip_h = false
	elif velocity.x < 0:
		animated_sprite_2d.flip_h = true
		
	if velocity:
		animated_sprite_2d.play("move_forward")
	else:
		animated_sprite_2d.play("idle")
