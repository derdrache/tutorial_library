extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_2d: Area2D = $Area2D
@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D

const SPEED = 100.0

var lastDirection: Vector2
var damage = 30
var onAction = false
var keys = 0

func _ready() -> void:
	add_to_group("player")

	area_2d.monitoring = false
	area_2d.body_entered.connect(_on_area_2d_body_entered)

func _physics_process(_delta: float) -> void:
	if onAction:
		return
	
	if Input.is_action_just_pressed("attack"):
		_attack()
		return
	
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction:
		velocity = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()

	_set_animation(direction)
	
	if direction:
		lastDirection = direction

	_check_collision()

func _attack():
	onAction = true
	
	if lastDirection.y > 0:
		animated_sprite_2d.play("attack_down")
	elif lastDirection.y < 0:
		animated_sprite_2d.play("attack_up")
	elif lastDirection.x != 0:
		animated_sprite_2d.play("attack_side")
	
	collision_shape_2d.position = lastDirection * 10
	
	area_2d.monitoring = true
		
	await animated_sprite_2d.animation_finished
	
	area_2d.monitoring = false
	onAction = false

func _object_animation(object, targetPosition, duration):
	var tween = create_tween()
	tween.tween_property(object, "global_position", targetPosition, duration)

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
	if direction.y > 0:
		animated_sprite_2d.play("walk_down")
	elif direction.y < 0:
		animated_sprite_2d.play("walkd_up")
	elif direction.x != 0:
		animated_sprite_2d.play("walk_side")

func _idle_animation():
	if lastDirection.y > 0:
		animated_sprite_2d.play("idle_down")
	elif lastDirection.y < 0:
		animated_sprite_2d.play("idle_up")
	elif lastDirection.x != 0:
		animated_sprite_2d.play("idle_side")

func _on_area_2d_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(damage)

func add_key():
	keys += 1
	
	#showcase only
	$CanvasLayer/showcase_ui/HBoxContainer/keyLabel.text = "x"+ str(keys)

func _check_collision():
	var collision = get_last_slide_collision()
	if not collision:
		return
	
	var collider = collision.get_collider()
		
	if collider is Door and collider.can_open(self):
		collider.open_door(self)
