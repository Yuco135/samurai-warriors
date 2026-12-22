extends CharacterBody2D

class_name flying_enemy



var SPEED = 30.0
var dir: Vector2 = Vector2.RIGHT

var is_flying_chase = true
var player: CharacterBody2D = null
var player_target: CharacterBody2D

var health = 50
var dead = false
var taking_damage = false

var is_roaming: bool 

var dealing_damage = 20



func _ready() -> void:
	Global.flying_damage_amount = dealing_damage
	Global.flying_damage_zone = $deal_damage

func _process(delta: float) -> void:
	
	if Global.player_alive:
		is_flying_chase = true
	elif not Global.player_alive:
		is_flying_chase = false
	
	
func _physics_process(delta: float) -> void:
	player = Global.player_body
	var player_valid := is_instance_valid(player)
	
	if not multiplayer.is_server():
		return
	
	if not dead:
		is_roaming = true
		if player_target:
			velocity = position.direction_to(player.position) * SPEED
			if velocity.x != 0:
				dir.x =sign(velocity.x)
		elif taking_damage:
			if player_target:
				velocity = position.direction_to(player.position) * -10
			else:
				velocity = Vector2.ZERO
		else:
			velocity += dir * SPEED * delta
	elif dead:
		velocity.y += 10 * delta
		velocity.x = 0
		
	move_and_slide()
	
	var anim := "Death" if dead else ("Hurt" if taking_damage else "Flying")
	sync_state.rpc(global_position, anim, dir.x < 0)
	update_animation(anim, dir.x < 0)

	
func get_closest_player():
	var nearest: Node2D = null
	var best_target := INF
	for p in get_tree().get_nodes_in_group("players"):
		if not is_instance_valid(p) or p.dead:
			continue
		
		var d := global_position.distance_to(p.global_position)
		if d < best_target:
			best_target = d
			nearest = p
	return nearest
	
@rpc("authority", "call_remote", "unreliable")
func sync_state(pos: Vector2, anim: String, flip: bool) -> void:
	global_position = pos
	update_animation(anim, flip)


func update_animation(anim: String, flip: bool) -> void:
	var sprite: AnimatedSprite2D = $AnimatedSprite2D
	sprite.flip_h = flip
	if sprite.animation != anim or not sprite.is_playing():
		sprite.play(anim)
		
func _on_timer_timeout() -> void:
	if not multiplayer.is_server():
		return
	
	$Timer.wait_time = choose([0.5, 0.8])
	if get_closest_player() == null:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])

func choose(array):
	array.shuffle()
	return array.front()


func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == Global.player_damage_zone:
		var damage = Global.player_damage_amount
		if multiplayer.is_server():
			take_damage(damage)
		else:
			request_damage.rpc_id(1, damage)
			
@rpc("any_peer", "call_remote", "reliable")
func request_damage(damage: int) -> void:
	if multiplayer.is_server():
		take_damage(damage)


func take_damage(damage):
	if dead:
		return
	
	health -= damage
	taking_damage = true
	if health <= 0:
		health = 0
		dead = true
		set_collision_layer_value(1, true)
		set_collision_layer_value(2, false)
		set_collision_mask_value(1, true)
		set_collision_mask_value(2, false)
		await get_tree().create_timer(1.5).timeout
		remove_enemy.rpc()
		
	elif not taking_damage:
		taking_damage = true
		await  get_tree().create_timer(0.8).timeout
		taking_damage = false
		
	print("flying enemy current health is ", health)
	
@rpc("authority", "call_local", "reliable")
func remove_enemy():
	queue_free()
