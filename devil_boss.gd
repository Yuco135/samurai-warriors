extends CharacterBody2D

class_name devil_boss

const SPEED = 300.0

var dir: Vector2
var player = Player
var chasing_player = false

var health = 100
var dead = false
var taking_damage = false

var is_roaming: bool
var dealing_damage = 25

func _process(delta: float) -> void:
	Global.demon_boss_damage_zone = $deal_damage
	Global.demon_boss_damage_amount = dealing_damage
	
	if Global.player_alive:
		chasing_player = true
	elif not Global.player:
		chasing_player = true
		
	animation()

func _physics_process(delta: float) -> void:
	player = Global.player_body
	if not dead:
		is_roaming = true
		if not taking_damage and chasing_player and Global.player_alive:
			velocity = position.direction_to(player.position) * SPEED
			dir.x = abs(velocity.x) / velocity.x
		elif taking_damage:
			var knocback_dir = position.direction_to(player.position) * -10
			velocity = knocback_dir
		elif not chasing_player:
			velocity += dir * SPEED * delta
	elif dead:
		velocity.x = 0

	move_and_slide()

func animation():
	var animated_sprite = $AnimatedSprite2D
	if not dead and not taking_damage:
		animated_sprite.play("Idle")
		if dir.x == 1:
			animated_sprite.flip_h = false
		elif dir.x == -1:
			animated_sprite.flip_h = true
	elif not dead and taking_damage:
		animated_sprite.play("Hurt")
		await get_tree().create_timer(0.8).timeout
		taking_damage = false
	elif dead and is_roaming:
		is_roaming = false
		animated_sprite.play("Death")
		await get_tree().create_timer(2.5).timeout
