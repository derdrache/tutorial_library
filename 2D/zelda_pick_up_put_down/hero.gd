extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var object_lift_marker: Marker2D = $ObjectLiftMarker

const SPEED = 100.0

var lastDirection: Vector2
var onAction = false
var liftedObject: Node2D

func _physics_process(_delta: float) -> void:
	if onAction:
		return
	
	if Input.is_action_just_pressed("interaction") and not liftedObject:
		_pick_up()
		return
	elif Input.is_action_just_pressed("interaction") and liftedObject:
		_put_down()
		return

	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction:
		ray_cast_2d.target_position = direction * 12
		velocity = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()

	_set_animation(direction)
	
	if direction:
		lastDirection = direction

func _pick_up():
	if not ray_cast_2d.is_colliding() or not ray_cast_2d.get_collider() is ZeldaLikeObject:
		return

	var object = ray_cast_2d.get_collider()
	liftedObject = object
	liftedObject.set_collision(false)
	
	onAction = true
	
	if lastDirection.y > 0:
		animated_sprite_2d.play("pick_up_down")
	elif lastDirection.y < 0:
		animated_sprite_2d.play("pick_up_up")
	elif lastDirection.x != 0:
		animated_sprite_2d.play("pick_up_side")
	
	await animated_sprite_2d.animation_finished
	
	liftedObject.reparent(object_lift_marker)
	liftedObject.global_position = object_lift_marker.global_position
	
	onAction = false

func _put_down():
	if ray_cast_2d.is_colliding():
		pass
		
	onAction = true

	if lastDirection.y > 0:
		animated_sprite_2d.play_backwards("pick_up_down")
	elif lastDirection.y < 0:
		animated_sprite_2d.play_backwards("pick_up_up")
	elif lastDirection.x != 0:
		animated_sprite_2d.play_backwards("pick_up_side")
	
	await animated_sprite_2d.animation_finished
	
	liftedObject.reparent(get_tree().current_scene)
	liftedObject.global_position = ray_cast_2d.global_position + ray_cast_2d.target_position
	liftedObject.set_collision(true)
	
	liftedObject = null
	onAction = false


func _set_animation(direction):
	if direction.x > 0:
		animated_sprite_2d.flip_h = false
	elif direction.x < 0:
		animated_sprite_2d.flip_h = true

	if direction:
		_walk_animation(direction)
	else:
		_idle_animation()

func _walk_animation(direction):
	if liftedObject:
		if direction.y > 0:
			animated_sprite_2d.play("pick_up_walk_down")
		elif direction.y < 0:
			animated_sprite_2d.play("pick_up_walk_up")
		elif direction.x != 0:
			animated_sprite_2d.play("pick_up_walk_side")
	else:
		if direction.y > 0:
			animated_sprite_2d.play("walk_down")
		elif direction.y < 0:
			animated_sprite_2d.play("walkd_up")
		elif direction.x != 0:
			animated_sprite_2d.play("walk_side")

func _idle_animation():
	if liftedObject:
		if lastDirection.y > 0:
			animated_sprite_2d.play("idle_pick_up_down")
		elif lastDirection.y < 0:
			animated_sprite_2d.play("idle_pick_up_up")
		elif lastDirection.x != 0:
			animated_sprite_2d.play("idle_pick_up_side")
	else:
		if lastDirection.y > 0:
			animated_sprite_2d.play("idle_down")
		elif lastDirection.y < 0:
			animated_sprite_2d.play("idle_up")
		elif lastDirection.x != 0:
			animated_sprite_2d.play("idle_side")
