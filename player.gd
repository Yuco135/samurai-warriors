extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var deal_damage_zone = $"DealDamageZone"

var attack_type: String
var current_attack = false
var weapon_equip: bool



func _ready() -> void:
	Global.player_body = self 

func _physics_process(delta: float) -> void:
	weapon_equip = Global.playerWeaponEquip
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Left", "Right")
	if direction:
		velocity.x = direction * SPEED
		animated_sprite.flip_h = direction < 0
		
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
			handle_attack_anim(attack_type)
				
	
	move_and_slide()
	hanle_movement_anim(direction)
	
func hanle_movement_anim(dir):
	if current_attack:
		return
	
	if is_on_floor():
		if velocity.x == 0:
			animated_sprite.play("idle")
		elif velocity:
			animated_sprite.play("run")
	elif not is_on_floor():
		animated_sprite.play("fall")
	
			
func handle_attack_anim(attack_type):
	if weapon_equip:
		if current_attack:
			var animation = str(attack_type, "_attack")
			animated_sprite.play(animation)
			print(animation)


func _on_animated_sprite_2d_animation_finished() -> void:
	current_attack = false
