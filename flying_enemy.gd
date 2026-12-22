extends CharacterBody2D

class_name flying_enemy



var SPEED = 30.0
var dir: Vector2

var is_flying_chase = false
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
	
	animation()
	
func _physics_process(delta: float) -> void:
	player = Global.player_body
	var player_valid := is_instance_valid(player)
	
	if not multiplayer.is_server():
		return
	
	if not dead:
		is_roaming = true
		if not taking_damage and is_flying_chase and Global.player_alive and player_target:
			velocity = position.direction_to(player.position) * SPEED
			if velocity.x != 0:
				dir.x =sign(velocity.x)
		elif taking_damage:
			if player_target:
				var knockback_dir = position.direction_to(player.position) * -10
				velocity = knockback_dir
			else:
				velocity = Vector2.ZERO
		else:
			velocity += dir * SPEED * delta
	elif dead:
		velocity.y += 10 * delta
		velocity.x = 0
		
	move_and_slide()
	
func animation():
	var animated_sprite = $AnimatedSprite2D
	if not dead and not taking_damage:
		animated_sprite.play("Flying")
		if dir.x == -1:
			animated_sprite.flip_h = true
		elif dir.x == 1:
			animated_sprite.flip_h = false
	elif not dead and taking_damage:
		animated_sprite.play("Hurt")
		await get_tree().create_timer(0.8).timeout
		taking_damage = false
	elif dead and is_roaming:
		is_roaming = false
		animated_sprite.play("Death")
		await get_tree().create_timer(1.5).timeout
		self.queue_free()
		set_collision_layer_value(1, true)
		set_collision_layer_value(2, false)
		set_collision_mask_value(1, true)
		set_collision_mask_value(2, false)

func _on_timer_timeout() -> void:
	$Timer.wait_time = choose([0.5, 0.8])
	if not is_flying_chase:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])

func choose(array):
	array.shuffle()
	return array.front()


func _on_hitbox_area_entered(area: Area2D) -> void:
	if area == Global.player_damage_zone:
		var damage = Global.player_damage_amount
		take_damage(damage)
		
func take_damage(damage):
	health -= damage
	taking_damage = true
	if health <= 0:
		health = 0
		dead = true
	print("flying enemy current health is ", health)
