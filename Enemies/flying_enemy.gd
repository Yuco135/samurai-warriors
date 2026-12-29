extends CharacterBody2D

class_name flying_enemy

var SPEED = 30.0
var dir: Vector2 = Vector2.RIGHT

var health = 50
var dead = false
var taking_damage = false
var dealing_damage = 20

var aggro_range := 600.0
var pefer_low_health := true

func _ready() -> void:
	Global.flying_damage_amount = dealing_damage
	Global.flying_damage_zone = $deal_damage


func _physics_process(delta: float) -> void:
	# Clients don't simulate the enemy, they only receive state.
	if not multiplayer.is_server():
		return

	var target := get_target_player()
	if dead:
		velocity.y += 10 * delta
		velocity.x = 0
	elif taking_damage:
		if target:
			velocity = global_position.direction_to(target.global_position) * -10
		else:
			velocity = Vector2.ZERO
	elif target:
		velocity = global_position.direction_to(target.global_position) * SPEED
		if velocity.x != 0:
			dir.x = sign(velocity.x)
	else:
		velocity += dir * SPEED * delta

	move_and_slide()

	var anim := "Death" if dead else ("Hurt" if taking_damage else "Flying")
	sync_state.rpc(global_position, anim, dir.x < 0)
	_apply_visuals(anim, dir.x < 0)


func get_target_player() -> Node2D:
	var container := get_tree().current_scene.get_node_or_null("players")
	if container == null:
		return null
		
	var alive: Array[Node2D] = []
	for p in get_tree().get_nodes_in_group("players"):
		if not is_instance_valid(p) or p.get("dead") == true:
			continue
		alive.append(p)
	
	if alive.is_empty():
		return null
	
	var closest: Node2D = alive[0]
	var closest_dist := INF
	for p in alive:
		var d:= global_position.distance_to(p.global_position)
		if d < closest_dist:
			closest_dist = d
			closest = p
			
	if not pefer_low_health:
		return closest
	
	var weakest: Node2D = null
	for p in alive:
		if global_position.distance_to(p.global_position) > aggro_range:
			continue
		if weakest == null:
			weakest = p
		elif p.health < weakest.health:
			weakest = p
		elif p.health < weakest.health:
			if global_position.distance_to(p.global_position) < global_position.distance_to(weakest.global_position):
				weakest = p
		
	return weakest if weakest != null else closest
		


@rpc("authority", "call_remote", "unreliable")
func sync_state(pos: Vector2, anim: String, flip: bool) -> void:
	global_position = pos
	_apply_visuals(anim, flip)


func _apply_visuals(anim: String, flip: bool) -> void:
	var sprite: AnimatedSprite2D = $AnimatedSprite2D
	sprite.flip_h = flip
	if sprite.animation != anim or not sprite.is_playing():
		sprite.play(anim)


func _on_timer_timeout() -> void:
	if not multiplayer.is_server():
		return
	$Timer.wait_time = choose([0.5, 0.8])
	if get_target_player() == null:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])


func choose(array):
	array.shuffle()
	return array.front()


func _on_hitbox_area_entered(area: Area2D) -> void:
	# Each peer only knows its own player's damage zone, so every peer checks
	# its own attacks and reports them to the server.
	if area == Global.player_damage_zone:
		var damage = Global.player_damage_amount
		if multiplayer.is_server():
			take_damage(damage, 1)
		else:
			request_damage.rpc_id(1, damage)


@rpc("any_peer", "call_remote", "reliable")
func request_damage(damage: int) -> void:
	if multiplayer.is_server():
		take_damage(damage, multiplayer.get_remote_sender_id())


func take_damage(damage, attacker_id: int) -> void:
	if dead:
		return
	health -= damage
	if attacker_id != 0:
		give_combo(attacker_id)
		
	print("flying enemy current health is ", health)
	if health <= 0:
		health = 0
		dead = true
		_die()
	elif not taking_damage:
		taking_damage = true
		await get_tree().create_timer(0.8).timeout
		taking_damage = false
		
func take_spike_damage(damage: int):
	if multiplayer.is_server() and not taking_damage:
		take_damage(damage, 0)
	
	
func give_combo(attacker_id: int) -> void:
	if attacker_id == multiplayer.get_unique_id():
		Global.add_combo()
	else:
		Global.add_combo.rpc_id(attacker_id)
	
	
func _die() -> void:
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	await get_tree().create_timer(1.5).timeout
	remove_enemy.rpc()


@rpc("authority", "call_local", "reliable")
func remove_enemy() -> void:
	queue_free()
