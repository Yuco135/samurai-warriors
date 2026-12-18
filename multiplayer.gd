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
	print("connected successfully, my id: ", multiplayer.get_unique_id())
	
func on_peer_connected(id: int):
	print("Peer connected successfully " + str(id))
	if not multiplayer.is_server():
		return
	create_player(id)
	
func create_player(id: int):
	var path = "res://player.tscn" if id == 1 else "res://player2.tscn"
	var player = load(path).instantiate()
	player.name = str(id)   # must be set BEFORE add_child
	$Players.add_child(player)
		
	
func _on_create_server_pressed() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_CLIENTS)
	multiplayer.multiplayer_peer = peer
	create_player(1)


func _on_create_client_pressed() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_client("127.0.0.1", PORT)
	multiplayer.multiplayer_peer = peer


func _on_send_info_pressed() -> void:
	if multiplayer.is_server():
		ping.rpc()
