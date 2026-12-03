extends NodeInvokerClass

const BUBBLES_SCENE = preload("res://Scr/Combat/movement_components/Bubbles.tscn")

func setup(new_objetive : Array, new_origin_entity):
	
	super.setup(new_objetive, new_origin_entity)

func _process(delta: float) -> void:
	if setup_is_ready:
		if inkoved_obj < max_invokable_limits_obj:
			if attack_delay <= attack_delay_speed:
				attack_delay += delta
				return
			invoke()

func invoke():
	var scene : Node3D = BUBBLES_SCENE.instantiate()
	attack_delay = 0
	get_parent().add_child(scene)
	scene.setup(global_position.direction_to(objetive.pick_random().global_position), objetive.pick_random())
	
	scene.origin_attack = self
	inkoved_obj += 1
	attack_delay_speed = randf_range(0.8, 1.1)
