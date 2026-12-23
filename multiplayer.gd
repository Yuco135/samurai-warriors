extends Node

const PORT = 4251
const MAX_CLIENTS = 10
const SERVER_URL = "ws://127.0.0.1:4251"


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
	
func _on_create_server_pressed() -> void:
	print("server button pressed")
	if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		print("already have a peer, ignoring")
		return
	var peer := WebSocketMultiplayerPeer.new()
	var error := peer.create_server(PORT)
	print("create_server result: ", error)  # 0 = OK
	if error != OK:
		return
	multiplayer.multiplayer_peer = peer
	create_player(1)
	$"Multiplayer/Create Server".visible = false
	$"Multiplayer/Create Client".visible = false


func _on_create_client_pressed() -> void:
	print("client button pressed")
	if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	var peer := WebSocketMultiplayerPeer.new()
	var error := peer.create_client(SERVER_URL)
	print("create_client result: ", error)
	if error != OK:
		return
	multiplayer.multiplayer_peer = peer
	$"Multiplayer/Create Server".visible = false
	$"Multiplayer/Create Client".visible = false

func on_peer_connected(id: int) -> void:
	print("peer connected: ", id, " | am server: ", multiplayer.is_server())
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
