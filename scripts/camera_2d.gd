extends Camera2D

@export var follow_strength := 6.0

func _process(delta: float) -> void:
	var target_x = get_parent().get_node("player").global_position.x
	global_position.x = lerp(global_position.x, target_x, follow_strength * delta)
