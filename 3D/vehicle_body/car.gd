extends VehicleBody3D

@export var power = 400
@export var maxSteering = 0.8

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	steering = move_toward(steering, -input_dir.x * maxSteering, delta * 10)
	engine_force = -input_dir.y * power
