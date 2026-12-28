extends MultiplayerSpawner

@export var network_player: PackedScene
var respawn_time := 15.0

func _ready() -> void:
	add_to_group("player_spawner")
	multiplayer.peer_connected.connect(spawn_player)
	HighLevelNetworkHandler.server_started.connect(spawn_player.bind(1))
	
func spawn_player(id: int) -> void:
	if not multiplayer.is_server():
		return
	if get_node(spawn_path).has_node(str(id)):
		return
		
	var player: Node = network_player.instantiate()
	player.name = str(id)
	
	get_node(spawn_path).call_deferred("add_child", player)

@rpc("any_peer", "call_local", "reliable")
func respawn_player(id: int):
	if not multiplayer.is_server():
		return
	await get_tree().create_timer(respawn_time).timeout
	spawn_player(id)
