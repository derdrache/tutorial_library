extends CharacterBody3D

@export var path: Path3D

@onready var knight: Node3D = $Knight
@onready var animation_player: AnimationPlayer = $Knight/AnimationPlayer

const SPEED = 5.0
const JUMP_VELOCITY = 6.0

func _ready() -> void:
	path.add_player(self)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var horizontalDirection = Input.get_axis("ui_left", "ui_right")
	path.change_progress(horizontalDirection * SPEED * delta)
	
	if horizontalDirection and not path.is_path_end():
		var targetPosition = path.get_next_position()
		targetPosition.y = global_position.y
		look_at(targetPosition, Vector3.UP, true)

	_set_animation(horizontalDirection)

	move_and_slide()

func _set_animation(direction):
	if direction:
		animation_player.play("Running_A")
	else:
		animation_player.play("Idle")
