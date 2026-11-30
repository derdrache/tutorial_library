extends CharacterBody3D

@onready var model: Node3D = $model
@onready var animation_player: AnimationPlayer = $model/AnimationPlayer
@onready var third_person_camera: Node3D = $thirdPersonCamera

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const FLY_SPEED = 20.0
const HORIZONTAL_MODEL_DEGREE = 75

var onFly = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor() and not onFly:
		velocity += get_gravity() * delta
	elif is_on_floor() and onFly:
		_stop_flying()

	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("actionQ") and is_on_floor():
		_start_flying()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (third_person_camera.global_transform.basis  * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0

	if onFly:
		_fly_movement()
	elif direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	_set_animation(direction)

	move_and_slide()

func _start_flying():
	onFly = true
	# adjust the camera to look up a little, for a better start
	third_person_camera.rotation_degrees.x += 15
	# sets the character to a horizontal position
	model.rotation_degrees.x = HORIZONTAL_MODEL_DEGREE
	
	global_position.y += 1

func _fly_movement():
	if not Input.is_action_pressed("ui_up"):
		return
	
	velocity = -third_person_camera.global_transform.basis.z * FLY_SPEED
	# model looks in the direction of flight and is then laid back down horizontally
	model.look_at(global_position + velocity, Vector3.UP, true)
	model.rotation_degrees.x += HORIZONTAL_MODEL_DEGREE

func _stop_flying():
	onFly = false
	# set the character to his default position
	model.rotation_degrees.x = 0 

func _set_animation(direction):
	if onFly:
		animation_player.play("Jump_Idle")
	elif direction:
		var targetAngle = atan2(direction.x, direction.z) - rotation.y
		model.rotation.y = lerp_angle(model.rotation.y, targetAngle, 0.1)
		
		animation_player.play("Running_A")
	else:
		animation_player.play("Idle")
