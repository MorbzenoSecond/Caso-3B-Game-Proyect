extends State
class_name NotControllable

func Physics_Update(delta: float) -> void:
	parent._physics_process(delta)
	
	parent.nav_agent.target_position = parent.target_pos.global_position
	parent.basic_movement(delta)
	
	if parent.nav_agent.distance_to_target() < 0.65:
		parent.CUSTOM_RUN_MAX_SPEED = 0.0
		return
	parent.CUSTOM_RUN_MAX_SPEED = parent.stats.RUN_MAX_SPEED 
