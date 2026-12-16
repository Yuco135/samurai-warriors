extends CharacterBody2D


const SPEED = 30.0
var dir: Vector2

var is_flying_chase = false

var player = CharacterBody2D

func _process(delta: float) -> void:
	move(delta)
	animation()
	
func move(delta):
	if is_flying_chase:
		player = Global.player_body
		velocity = position.direction_to(player.position) * SPEED
		dir.x = abs(velocity.x) / velocity.x
	elif not is_flying_chase:
		velocity += dir * SPEED * delta
	move_and_slide()
	
func animation():
	var animated_sprite = $AnimatedSprite2D
	animated_sprite.play("Flying")
	if dir.x == -1:
		animated_sprite.flip_h = true
	elif dir.x == 1:
		animated_sprite.flip_h = false

func _on_timer_timeout() -> void:
	$Timer.wait_time = choose([0.5, 0.8])
	if not is_flying_chase:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])

func choose(array):
	array.shuffle()
	return array.front()
