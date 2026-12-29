extends Control

@onready var start_container: VBoxContainer = %StartContainer
@onready var create_game_container: VBoxContainer = %CreateGameContainer
@onready var join_game_container: VBoxContainer = %JoinGameContainer

@onready var game_ip_label: Label = %GameIPLabel

@onready var ip_input_1: LineEdit = %ipInput1
@onready var ip_input_2: LineEdit = %ipInput2
@onready var ip_input_3: LineEdit = %ipInput3
@onready var ip_input_4: LineEdit = %ipInput4

# select a port between 1024 and 65535
var port = 28960
var ipAddress = _get_ip()

func _get_ip():
	var networkList = IP.get_local_interfaces()
	
	for network in networkList:
		var isWlan = network.friendly == "WLAN"
		
		if isWlan:
			return network.addresses[0]

func _ready():
	start_container.show()
	create_game_container.hide()
	join_game_container.hide()

	game_ip_label.text = ipAddress

func _on_start_create_game_button_pressed() -> void:
	start_container.hide()
	create_game_container.show()
	
	_create_server()

func _create_server():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(port)	

	get_tree().get_multiplayer().multiplayer_peer = peer

func _on_start_join_game_button_pressed() -> void:
	start_container.hide()
	join_game_container.show()

func _on_start_game_button_pressed() -> void:
	start_game()

func _on_join_game_button_pressed() -> void:
	var ipInputLabels = [ip_input_1, ip_input_2, ip_input_3, ip_input_4]
	
	var ip = ""
	for ipInputLabel in ipInputLabels:
		if ipInputLabel.text.is_empty():
			return
		else:
			ip += ipInputLabel.text + "."

	# remove last character from string
	ip = ip.left(-1) 

	_join_server(ip)
	
	start_game()

func _join_server(serverIp):
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(serverIp, port)

	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		OS.alert("Failed to start multiplayer client.")
		
	get_tree().get_multiplayer().multiplayer_peer = peer

func start_game():
	get_tree().change_scene_to_file("res://scene.tscn")
