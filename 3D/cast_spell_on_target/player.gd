extends CharacterBody3D

@export var selectedSkill: PackedScene
@export var currentTarget: CharacterBody3D

@onready var model: Node3D = $model
@onready var animation_player: AnimationPlayer = $model/AnimationPlayer
@onready var third_person_camera: Node3D = $thirdPersonCamera
@onready var cast_cooldown: Timer = $CastCooldown

const PROJECTILE = preload("uid://c7i1nf2qwyr41")

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

func _physics_process(delta: float) -> void:
	var hasCooldown = cast_cooldown.time_left > 0
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("actionQ") and not hasCooldown:
		_shoot_skill()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (third_person_camera.global_transform.basis  * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	_set_animation(direction)

	move_and_slide()

func _shoot_skill():
	var projectile = PROJECTILE.instantiate()
	var skill = selectedSkill.instantiate()
	
	projectile.target = currentTarget
	
	projectile.add_child(skill)
	get_tree().current_scene.add_child(projectile)
	
	projectile.global_position = global_position + Vector3.UP
	
	model.look_at(currentTarget.global_position, Vector3.UP, true)
	
	cast_cooldown.start()
	

func _set_animation(direction):
	if direction:
		var targetAngle = atan2(direction.x, direction.z) - rotation.y
		model.rotation.y = lerp_angle(model.rotation.y, targetAngle, 0.1)
		
		animation_player.play("Running_A")
	else:
		animation_player.play("Idle")
