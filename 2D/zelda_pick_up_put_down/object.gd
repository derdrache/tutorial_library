extends StaticBody2D
class_name ZeldaLikeObject

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func set_collision(boolean: bool):
	collision_shape_2d.disabled = not boolean
	
	if boolean:
		z_index = 0
	else:
		z_index = 2
