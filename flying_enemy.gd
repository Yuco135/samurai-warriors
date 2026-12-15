extends CharacterBody2D


const SPEED = 30.0
var dir: Vector2

var is_flying_chase = false

func _process(delta: float) -> void:
	move(delta)
	animation()
	
func move(delta):
	if not is_flying_chase:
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
	$Timer.wait_time = choose([1.0, 1.5, 2.0])
	if not is_flying_chase:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])
		print(dir)

func choose(array):
	array.shuffle()
	return array.front()
