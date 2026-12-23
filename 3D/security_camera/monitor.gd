extends Node3D

@export var camera: Camera3D

@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D
@onready var sub_viewport: SubViewport = $SubViewport

func _ready() -> void:
	_set_camera_view()

func _set_camera_view():
	await get_tree().process_frame
	
	camera.reparent(sub_viewport)
	
	mesh_instance_3d.material_overlay.albedo_texture.viewport_path = sub_viewport.get_path()
