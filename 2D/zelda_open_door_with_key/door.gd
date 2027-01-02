@tool
extends StaticBody2D
class_name Door

@export var isClosed: bool = true:
	set(value):
		isClosed = value
		_set_door_sprite()
@export var doorDirection: DOOR_DIRECTIONS = DOOR_DIRECTIONS.DOOR_DOWN:
	set(value):
		doorDirection = value
		_set_door_sprite()

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

enum DOOR_DIRECTIONS {DOOR_DOWN, DOOR_TOP, DOOR_LEFT, DOOR_RIGHT}

func _ready() -> void:
	_set_door_sprite()
	
	if not isClosed:
		collision_shape_2d.disabled = true

func _set_door_sprite():
	var doorGroup = $openDoors
	
	if isClosed:
		$openDoors.hide()
		$closeDoors.show()
		doorGroup = $closeDoors
	else:
		$openDoors.show()
		$closeDoors.hide()
	
	for i in doorGroup.get_child_count():
		doorGroup.get_child(i).visible = i == doorDirection

func can_open(player):
	return player.keys > 0

func open_door(player):
	if player.keys == 0:
		return
	
	player.keys -= 1

	collision_shape_2d.disabled = true
	isClosed = false
	
	_set_door_sprite()
