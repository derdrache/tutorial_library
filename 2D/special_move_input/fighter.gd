extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
const MAX_SAVED_INPUTS = 5

const ENERGY_BALL = preload("uid://bypqj7p7pbptf")

var specialMoves = {
	"ballLeft": [Vector2(0, 1), Vector2(-1,1), Vector2(-1, 0), "cross"],
	"ballRight":[Vector2(0, 1), Vector2(1,1), Vector2(1, 0), "cross"],
}
var lastInputs: Array = []

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("cross"):
		lastInputs.append("cross")
		#_do_punch()
	
	if _check_special_move():
		_special_move()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down").round()
	
	if direction and not _is_input_same_as_last(direction):
		lastInputs.append(direction)
	
	if direction.x:
		velocity.x = direction.x * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	_set_animation()

	move_and_slide()

	if lastInputs.size() > MAX_SAVED_INPUTS:
		lastInputs.pop_front()

func _check_special_move():
	for specialMove in specialMoves:
		var moveInputs = specialMoves[specialMove]
		
		if _contains_sequence(lastInputs, moveInputs):
			return specialMove
			
func _contains_sequence(bigArray: Array, sequenceArray: Array) -> bool:	
	for i in range(bigArray.size() - sequenceArray.size() + 1):
		if bigArray.slice(i, i + sequenceArray.size()) == sequenceArray:
			return true

	return false

func _special_move():
	var specialMove = _check_special_move()

	if specialMove == "ballLeft":
		_shoot_energy_ball(Vector2(-1, 0))
	elif specialMove == "ballRight":
		_shoot_energy_ball(Vector2(1, 0))

	lastInputs = []

func _is_input_same_as_last(input):
	var lastInput = lastInputs.back()
	
	var bothVectors = input is Vector2 and lastInput is Vector2
	var bothStrings = input is String and lastInput is String
	
	if bothVectors or bothStrings:
		return lastInput == input
	else:
		return false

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
