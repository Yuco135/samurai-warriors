extends CharacterBody2D

class_name devil_boss

const GRAVITY = 900.0
var SPEED = 30.0
var dir: Vector2 = Vector2.RIGHT

var health = 50
var dead = false

@onready var deal_damage_zone = $deal_damage
var taking_damage = false
var dealing_damage = 20
var current_attack = false
var is_dealing_damage = false

var aggro_range := 600.0
var pefer_low_health := true
var player_in_range = false


func _ready() -> void:
	Global.demon_boss_damage_amount = dealing_damage
	Global.demon_boss_damage_zone = $deal_damage


func _physics_process(delta: float) -> void:
	# Clients don't simulate the enemy, they only receive state.
	if not multiplayer.is_server():
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	var target := get_target_player()
	if dead:
		velocity.x = 0
	elif taking_damage:
		if target:
			var away: float = -sign(target.global_position.x - global_position.x)
			velocity.x = away * 10.0
		else:
			velocity = Vector2.ZERO
	elif target:
		var dx: float = target.global_position.x - global_position.x
		if abs(dx) > 5.0:
			dir.x = sign(dx)
			velocity.x = dir.x * SPEED
		else: 
			velocity.x = 0.0
	else:
		velocity.x = dir.x * SPEED


	move_and_slide()
	
	if is_on_wall() and target == null:
		dir.x *= -1
	
	var anim := get_current_anim()
	sync_state.rpc(global_position, anim, dir.x > 0)
	_apply_visuals(anim, dir.x > 0)


func get_current_anim() -> String:
	if dead:
		return "Death"
	elif is_dealing_damage:
		velocity.x = 0.0
		return "Attack"
	elif taking_damage:
		return "Hurt"
	return "Walk"
	
	
@rpc("authority", "call_remote", "unreliable")
func sync_state(pos: Vector2, anim: String, flip: bool) -> void:
	global_position = pos
	_apply_visuals(anim, flip)


func _apply_visuals(anim: String, flip: bool) -> void:
	var sprite: AnimatedSprite2D = $AnimatedSprite2D
	sprite.flip_h = flip
	
	if sprite.animation != anim or not sprite.is_playing():
		sprite.play(anim)

func get_target_player() -> Node2D:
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
		elif p.health > weakest.health:
			weakest = p
		elif p.health == weakest.health:
			if global_position.distance_to(p.global_position) < global_position.distance_to(weakest.global_position):
				weakest = p
		
	return weakest if weakest != null else closest
		




func _on_dir_timer_timeout() -> void:
	if not multiplayer.is_server():
		return
	$dir_timer.wait_time = choose([0.5, 0.8])
	if get_target_player() == null:
		dir = choose([Vector2.RIGHT, Vector2.LEFT])

func choose(array):
	array.shuffle()
	return array.front()


func _on_hitbox_area_entered(area: Area2D) -> void:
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
	give_combo(attacker_id)
	print("devil boss enemy current health is ", health)
	if health <= 0:
		health = 0
		dead = true
		_die()
	elif not taking_damage:
		taking_damage = true
		await get_tree().create_timer(0.8).timeout
		taking_damage = false
		
	
	
func give_combo(attacker_id: int) -> void:
	if attacker_id == multiplayer.get_unique_id():
		Global.add_combo()
	else:
		Global.add_combo.rpc_id(attacker_id)
	
	
func _die() -> void:
	print("You win")
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)
	await get_tree().create_timer(3.5).timeout
	remove_enemy.rpc()


@rpc("authority", "call_local", "reliable")
func remove_enemy() -> void:
	queue_free()


func _on_deal_damage_area_entered(area: Area2D) -> void:
	if area == Global.player_hitbox_area:
		is_dealing_damage = true
		await get_tree().create_timer(3.0).timeout
		is_dealing_damage = false
