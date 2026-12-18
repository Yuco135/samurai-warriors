extends Node

const PORT = 4251
const MAX_CLIENTS = 2

var address: String = "LocalHost"

func _ready() -> void:
	multiplayer.connected_to_server.connect(on_connected)
	multiplayer.peer_connected.connect(on_peer_connected)

@rpc("any_peer")
func pong():
	print("Pong (called by client on server)")
	
@rpc
func ping():
	print("Ping (called by server on client)")
	pong.rpc_id(1)

@rpc("call_local")
func get_message(message: String):
	print(message)

func on_connected():
	print("connected succesfully")
	
func on_peer_connected(id: int):
	print("Peer connected successfully " + str(id))
	if not multiplayer.is_server():
		return
	
	create_player(id)
	
func create_player(id: int):
	var player = load("res://player.tscn").instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	$Players.add_child(player)
		
	
func _on_create_server_pressed() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_CLIENTS)
	multiplayer.multiplayer_peer = peer
	create_player(1)


func _on_create_client_pressed() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(address, PORT)
	multiplayer.multiplayer_peer = peer


func _on_send_info_pressed() -> void:
	if multiplayer.is_server():
		ping.rpc()
