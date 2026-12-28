extends Area2D

const HEAL_AMOUNT := 50
var collected = false



func _on_body_entered(body: Node2D) -> void:
	if collected:
		return
		
	if not body.is_in_group("players") or not body.has_method("heal"):
		return
	
	if not body.is_multiplayer_authority():
		return
		
	if body.dead:
		return
	
	collected = true
	body.heal(HEAL_AMOUNT)
	remove_pickup.rpc()
	
@rpc("any_peer", "call_local", "reliable")
func remove_pickup():
	queue_free()
