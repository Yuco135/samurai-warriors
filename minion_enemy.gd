extends CharacterBody2D


const SPEED = 300.0
var dir: Vector2

var is_flying_chase

func _physics_process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	$Timer.wait_time = choose([1.0, 1.5, 2.0])

func choose(array):
	array.shuffle()
	return array.front()
