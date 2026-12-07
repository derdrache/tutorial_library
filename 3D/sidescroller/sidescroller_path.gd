extends Path3D

@onready var movement_path_follow: PathFollow3D = $movementPathFollow
@onready var next_position_path_follow: PathFollow3D = $nextPositionPathFollow
@onready var smooth_camera: Node3D = $movementPathFollow/SmoothCamera

func activate(boolean: bool):
	smooth_camera.set_current(boolean)

func add_player(player):
	await get_tree().physics_frame
	
	player.reparent(movement_path_follow)
	player.global_position = movement_path_follow.global_position
	
	smooth_camera.target = player

func change_progress(value):
	movement_path_follow.progress += value
	next_position_path_follow.progress = movement_path_follow.progress + value

func get_next_position():
	return next_position_path_follow.global_position

func is_path_end():
	return next_position_path_follow.progress == 0.0 or next_position_path_follow.progress == 1.0
