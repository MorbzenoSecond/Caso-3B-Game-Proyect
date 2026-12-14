class_name FightMovements
extends Resource

@export var damage_multiplicator : float = 1.0
@export var energy_consumtion : float = 1.0
@export var max_invokables : int = 3

@export var attack_target: attackTarget = attackTarget.can_only_target_enemies
enum attackTarget {
	can_only_target_enemies, 
	can_target_all_enemies, 
	can_only_target_himself, 
	can_only_target_allies, 
	can_target_all_allies,
	can_target_everybody
}

@export var attack_effect: attackEffect = attackEffect.neutral
enum attackEffect {
	neutral, 
	fire, 
	chaos, 
	electricity,
	cure,
}

@export var movement_icon : CompressedTexture2D

@export var description : String = "Sin descripcion"

@export var movement_uses_mouse_follower : bool = false

@export var unique_movement : bool = false

func execute(_effect, _self_node, _enemy: Node3D) -> void:
	pass
