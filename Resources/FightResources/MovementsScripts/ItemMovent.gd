class_name ItemMovement
extends FightMovements

const ITEM_INVOKER_SCENE = preload("res://Scr/Combat/movement_components/ItemInvoker.tscn")

func executed(effect, self_node : Node3D, target_node: Array):
	for body_part in self_node.body_parts:
		body_part.animated_sprite_3D.play("attack")
	var i : Node3D = ITEM_INVOKER_SCENE.instantiate()
	self_node.add_child(i)
	i.setup(target_node, self_node)
