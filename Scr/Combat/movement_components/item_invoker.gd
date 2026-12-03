extends NodeInvokerClass

const ITEM_SCENE = preload("res://Scr/Combat/Movements/item_visual.tscn")

func setup(new_objetives : Array, new_origin_entity):
	super.setup(new_objetives, get_parent().fight_interface)
	for i in new_objetives:
		invoke()

func invoke():
	var scene : Node3D = ITEM_SCENE.instantiate()
	attack_delay = 0
	add_child(scene)
	scene.setup(self, "item_one", objetive.pop_front(), get_parent())
	inkoved_obj += 1
	attack_delay_speed = randf_range(0.8, 1.1)
