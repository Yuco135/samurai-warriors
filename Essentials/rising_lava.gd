extends Area2D

const LAVA_DAMAGE = 20

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player or body is flying_enemy:
			body.take_lava_damage(LAVA_DAMAGE)


func _on_timer_timeout() -> void:
	$LavaExplosion.play()
	$AnimationPlayer.play("lava_Rising")
