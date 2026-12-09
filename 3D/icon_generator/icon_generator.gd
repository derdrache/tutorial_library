@tool
extends Node3D

@export var objectName: String
@export var iconSize = Vector2(512, 512):
	set(value):
		iconSize = value
		ProjectSettings.set_setting("display/window/size/viewport_width",value.x)
		ProjectSettings.set_setting("display/window/size/viewport_height",value.y)
@export_tool_button("Screenshot", "Callable") var screenshotButton = _screenshot

@onready var camera_3d: Camera3D = $Camera3D

func _screenshot():
	var sub_viewport = SubViewport.new()
	sub_viewport.size = iconSize
	sub_viewport.transparent_bg = true
	add_child(sub_viewport)

	var camera = camera_3d.duplicate()
	sub_viewport.add_child(camera)

	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	
	await RenderingServer.frame_post_draw
	
	var img = sub_viewport.get_texture().get_image()
	
	if not objectName:
		objectName = "icon"
	var savePath = "res://" + objectName + ".png"
	
	img.save_png(savePath)
	
	camera.queue_free()
	sub_viewport.queue_free()
	
