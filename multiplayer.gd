extends Node

const PORT = 4251
const MAX_CLIENTS = 10

var address: String = "LocalHost"

func _ready() -> void:
	$"Multiplayer/Create Server".visible = true
	$"Multiplayer/Create Client".visible = true
	
	multiplayer.connected_to_server.connect(on_connected)
	multiplayer.peer_connected.connect(on_peer_connected)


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
	if $Players.has_node(str(id)):
		return
	
	var path = "res://player.tscn" if id == 1 else "res://player2.tscn"
	var player = load(path).instantiate()
	player.name = str(id)
	$Players.add_child(player, true)
		
	
func _on_create_server_pressed() -> void:
	if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_CLIENTS)
	multiplayer.multiplayer_peer = peer
	create_player(1)
	print("server made")
	$"Multiplayer/Create Server".visible = false
	$"Multiplayer/Create Client".visible = false

func _on_create_client_pressed() -> void:
	if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	
	var peer = ENetMultiplayerPeer.new()
	peer.create_client("127.0.0.1", PORT)
	multiplayer.multiplayer_peer = peer
	$"Multiplayer/Create Client".visible = false
	$"Multiplayer/Create Server".visible = false
