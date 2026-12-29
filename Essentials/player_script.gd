extends CharacterBody2D

class_name Player

@onready var animated_sprite = $AnimatedSprite2D
@onready var deal_damage_zone = $"DealDamageZone"

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const GRAVITY: float = 14.5


const WALL_JUMP_PUSHBACK = 200
const WALL_SLIDE_GRAVITY = 100
const WALL_JUMP_LOCK_TIME := 0.2
const WALL_COYOTE_TIME := 0.12
var wall_jump_lock := 0.0
var wall_coyote := 0.0
var last_wall_jump := Vector2.ZERO
var is_wall_sliding = false


const DASH_SPEED = 1300.0
var dashing = false
var can_dash = true


var attack_type: String
var current_attack = false
var weapon_equip: bool

var health = 100
var can_take_damage = true
var taking_damage = false
var dead = false

var spawn_point = Vector2(-1087.0, 3853.0)

var combo_label_token := 0

func _enter_tree() -> void:
	add_to_group("players")
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	$Camera2D.enabled = is_multiplayer_authority()
	$Camera2D/Health.visible = is_multiplayer_authority()
	$Camera2D/Combo.visible = is_multiplayer_authority()
	
	
	if is_multiplayer_authority():
		global_position = spawn_point
		$Camera2D.make_current()
		Global.player_body = self 
		Global.player_alive = true
		Global.combo_changed.connect(_on_combo_changed)
		Global.combo_lost.connect(_on_combo_lost)
	 	
		
func _on_combo_changed(value: int) -> void:
	combo_label_token += 1
	$Camera2D/Combo.text = "Combo: " + str(value)
	$Camera2D/Combo.visible = true
	
func _on_combo_lost() -> void:
	combo_label_token += 1
	var my_token := combo_label_token
	$Camera2D/Combo.position.x = 1.0
	$Camera2D/Combo.position.y = -220.0
	$Camera2D/Combo.text = "Lost Combo, WHY DID YOU LOSE IT"
	$Camera2D/Combo.visible = true
	await get_tree().create_timer(3.0).timeout
	if my_token == combo_label_token:
		$Camera2D/Combo.visible = false


func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	
	
	weapon_equip = Global.player_weapon_equip
	Global.player_damage_zone = deal_damage_zone
	Global.player_hitbox_area = $player_hitbox

	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if not dead:
		if is_on_wall() and not is_on_floor():
			last_wall_jump = get_wall_normal()
			wall_coyote = WALL_COYOTE_TIME
		else: 
			wall_coyote = max(wall_coyote - delta, 0.0)
		
		if Input.is_action_just_pressed("Jump"):
			if is_on_floor():
				velocity.y = JUMP_VELOCITY
			elif wall_coyote > 0.0:
				velocity.y = JUMP_VELOCITY
				velocity.x = last_wall_jump.x * WALL_JUMP_PUSHBACK
				wall_jump_lock = WALL_JUMP_LOCK_TIME
				wall_coyote = 0.0
				
		
		if Input.is_action_just_pressed("Dash") and can_dash:
			dashing = true
			can_dash = false
			$dash_timer.start()
			$dash_again.start()
		
		wall_jump_lock = max(wall_jump_lock - delta, 0.0)
		
		var direction := Input.get_axis("Left", "Right")
		if wall_jump_lock <= 0.0:
			if direction:
				if dashing:
					velocity.x = direction * DASH_SPEED
				else: 
					velocity.x = direction * SPEED
				
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
	
		if weapon_equip and not current_attack:
			if Input.is_action_just_pressed("Attack Left") or Input.is_action_just_pressed("Attack Right"):
				current_attack = true
				if Input.is_action_just_pressed("Attack Left") and is_on_floor():
					attack_type = "horizontal"
				elif Input.is_action_just_pressed("Attack Right") and is_on_floor():
					attack_type = "double"
				else:
					attack_type = "vertical"
				set_damage(attack_type)
				handle_attack_anim(attack_type) 
				
				
	
		if not current_attack and not taking_damage and not dead:
			if is_on_floor():
				if velocity.x == 0:
					animated_sprite.play("idle")
				elif velocity:
					animated_sprite.play("run")
					if direction == 1:
						animated_sprite.flip_h = false
						deal_damage_zone.scale.x = 1
					elif direction == -1:
						animated_sprite.flip_h = true
						deal_damage_zone.scale.x = -1
			elif not is_on_floor():
				animated_sprite.play("fall")
		check_hitbox()
	move_and_slide()
	wall_slide(delta)
	
	sync_pos.rpc(global_position, animated_sprite.animation, animated_sprite.flip_h)
	
@rpc("authority", "call_remote", "unreliable")
func sync_pos(pos: Vector2, anim: String, flip: bool):
	global_position = pos
	animated_sprite.flip_h = flip
	if animated_sprite.animation != anim or not animated_sprite.is_playing():
		animated_sprite.play(anim)

func wall_slide(delta):
	var pressing_into_wall := false
	if is_on_wall() and not is_on_floor() and velocity.y > 0.0:
		var dir := Input.get_axis("Left", "Right")
		pressing_into_wall = dir != 0.0 and sign(dir) == -sign(get_wall_normal().x)
	
	is_wall_sliding = pressing_into_wall
	if is_wall_sliding:
		velocity.y = min(velocity.y, WALL_SLIDE_GRAVITY)
		
	if is_wall_sliding:
		velocity.y += (WALL_SLIDE_GRAVITY * delta)
		velocity.y = min(velocity.y, WALL_SLIDE_GRAVITY)
		
		
#Attack Animations
func handle_attack_anim(attack_type):
	if weapon_equip:
		if current_attack:
			var animation = str(attack_type, "_attack")
			animated_sprite.play(animation)
			toggle_damage_collision(attack_type)

func _on_animated_sprite_2d_animation_finished() -> void:
	current_attack = false
	
#Taking Damage and health
func check_hitbox():
	var hitbox_areas = $player_hitbox.get_overlapping_areas()
	var damage: int = 0
	for hitbox in hitbox_areas:
		var parent = hitbox.get_parent()
		if parent is flying_enemy:
			damage = max(damage, Global.flying_damage_amount)
		elif parent is devil_boss and hitbox.name == "sword_deal_damage":
			damage = max(damage, Global.demon_boss_damage_amount)
	if damage != 0:
		take_damage(damage)

func take_spike_damage(damage: int):
	if is_multiplayer_authority():
		take_damage(damage)

func take_damage(damage: int):
	if dead or not can_take_damage or health <= 0:
		return
	
	health = max(health - damage, 0)
	sync_health.rpc(health)
	$Camera2D/Health.text = "Health: " + str(health)
	print("health: ", health)
	
	
	if health <= 0:
		$Camera2D/Health.visible = false
		sync_death.rpc()
		health = 0
		Global.player_alive = false
		velocity.x = 0
		await get_tree().create_timer(0.3).timeout
		$Camera2D.position.y = -45.0
		$Camera2D.zoom = Vector2(4, 4)
		await get_tree().create_timer(1.0).timeout
		var spawner = get_tree().get_first_node_in_group("player_spawner")
		spawner.respawn_player.rpc_id(1, name.to_int())
		queue_free()
		return
			
	taking_damage = true
	animated_sprite.play("damage")
	$"knockback timer".start()
	can_take_damage = false
	await get_tree().create_timer(1.0).timeout
	can_take_damage = true
	taking_damage = false



func heal(amount: int) -> void:
	if dead:
		return
	health += amount
	sync_health.rpc(health)
	$Camera2D/Health.text = "Health: " + str(health)

@rpc("authority", "call_remote", "reliable")
func sync_health(value: int) -> void:
	health = value
	
@rpc("authority", "call_local", "reliable")
func sync_death() -> void:
	dead = true
	animated_sprite.play("death")

#Attacking collisions
func toggle_damage_collision(attack_type):
	var damage_zone_collision = deal_damage_zone.get_node("CollisionShape2D")
	var wait_time: float
	if attack_type == "air":
		wait_time = 0.6
	elif attack_type == "horizontal":
		wait_time = 0.6
	elif attack_type == "vertical":
		wait_time = 0.6
	elif attack_type == "double":
		wait_time = 1.14
	damage_zone_collision.disabled = false
	await get_tree().create_timer(wait_time).timeout
	damage_zone_collision.disabled = true


#Dealing Damage Amount
func set_damage(attack_type):
	var current_damage_to_deal: int 
	if attack_type == "horizontal" or attack_type == "vertical":
		current_damage_to_deal = 8
	elif attack_type == "double":
		current_damage_to_deal = 16
	Global.player_damage_amount = current_damage_to_deal



func lock_camera(pos: Vector2 = Vector2.INF):
	if not is_multiplayer_authority():
		return
		
	var cam: Camera2D = $Camera2D
	if cam.top_level:
		return
	
	if pos == Vector2.INF:
		pos = cam.get_screen_center_position()
	cam.top_level = true
	cam.global_position = pos
	cam.zoom = Vector2(1.8, 1.8)


func unlock_camera():
	if not is_multiplayer_authority():
		return
	var cam: Camera2D = $Camera2D
	if not cam.top_level:
		return
	
	cam.top_level = false
	cam.position = Vector2(0, -69.0)


func _on_knockback_timer_timeout() -> void:
	var direction := Input.get_axis("Left", "Right")
	if direction == 1:
		position.x += 50
	if direction == -1:
		position.x  -= 50


func _on_dash_timer_timeout() -> void:
	dashing = false


func _on_dash_again_timeout() -> void:
	can_dash = true
