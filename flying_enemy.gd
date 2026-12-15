extends CharacterBody2D


const SPEED = 300.0
var dir: Vector2

var is_flying_chase = false

func _physics_process(delta: float) -> void:
	pass

func move(delta):
	if not is_flying_chase:
		velocity += dir * SPEED * delta
	move_and_slide()

func _on_timer_timeout() -> void:
	$Timer.wait_time = choose([1.0, 1.5, 2.0])
	if not is_flying_chase:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])
		print(dir)

func choose(array):
	array.shuffle()
	return array.front()
