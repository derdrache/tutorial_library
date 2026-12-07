extends Node3D

@export var target: Node3D

@onready var camera_3d: Camera3D = $Camera3D

func _ready() -> void:
	top_level = true

func _physics_process(_delta: float) -> void:
	global_position = target.global_position
	rotation.y = lerp(rotation.y, get_parent().rotation.y, 0.05)

func set_current(boolean:bool):
	camera_3d.current = boolean
