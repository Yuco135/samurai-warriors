extends Node

const IP_ADDRESS: String = "localhost"
const PORT: int = 42069

var peer: ENetMultiplayerPeer

signal server_started

func start_server() -> void:
	peer = ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT)
	if error != OK:
		push_error("couldnt make server: %s" % error_string(error))
		return
	multiplayer.multiplayer_peer = peer
	server_started.emit()

func start_client() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADDRESS, PORT)
	multiplayer.multiplayer_peer = peer
