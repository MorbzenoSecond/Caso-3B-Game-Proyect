class_name BasicGroundAttackMovement
extends FightMovements

var earthAttack : PackedScene = preload("res://Scr/Combat/Movements/EarthAttack.tscn")

func executed(effect, self_node : Node3D, target_node: Array):
	for body_part in self_node.body_parts:
		body_part.animated_sprite_3D.play("attack")
	var i : Node3D = earthAttack.instantiate()
	self_node.add_child(i)
	i.setup(target_node, self_node)
