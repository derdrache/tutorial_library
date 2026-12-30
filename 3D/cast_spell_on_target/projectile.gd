extends Area3D

@export var target: CharacterBody3D

const SPEED = 10

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if not target:
		return
		
	var direction = global_position.direction_to(target.global_position)
	var targetPosition = global_position + direction * SPEED * delta
	
	look_at(targetPosition)
	
	global_position = targetPosition

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy"):
		queue_free()
