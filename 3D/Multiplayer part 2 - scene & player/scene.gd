extends Node3D

@onready var players: Node3D = $Players

const PLAYER = preload("uid://cj2p5wtxoody5")

func _ready() -> void:	
	if not multiplayer.is_server():
		return
	
	_add_player(1)

	multiplayer.peer_connected.connect(_on_player_connected)	

func _add_player(id: int):
	var player = PLAYER.instantiate()
	player.peer_id = id
	players.add_child(player, true)

func _on_player_connected(id):
	_add_player(id)
