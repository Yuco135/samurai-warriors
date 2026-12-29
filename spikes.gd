extends Area2D

const DAMAGE = 10

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player or body is flying_enemy:
			body.take_spike_damage(DAMAGE)

func _on_body_entered(body: Node2D) -> void:
	if body == Player or flying_enemy:
		pass
