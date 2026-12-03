extends Node3D

@export var curve : Curve
var origin_attack
var effect 

func setup(new_origin_attack, item, target, fight_node):
	
	
	origin_attack = new_origin_attack
	fight_node.fight_interface.selected_attack.avaliable -= 1
	effect = fight_node.fight_interface.selected_attack.effect
	$Sprite3D.texture = fight_node.fight_interface.selected_attack.movement_icon
	var tween = create_tween()
	var random_speed = randf_range(1,1.2)
	tween.tween_property(self, "global_position", target.global_position + Vector3(0,0.6,0), random_speed).set_custom_interpolator(func(t: float) -> float:
		if curve == null:
			return t
		return curve.sample(t)
	)
	tween.parallel().tween_property(self, "rotation:z", deg_to_rad(540), random_speed ).set_custom_interpolator(func(t: float) -> float:
		if curve == null:
			return t
		return curve.sample(t)
	)
	tween.tween_property($Sprite3D, "texture", fight_node.fight_interface.selected_attack.empty_icon, 0)
	tween.tween_property($RigidBody3D/MeshInstance3D.material_override, "albedo_color", fight_node.fight_interface.selected_attack.liquid_color, 0)
	
	tween.tween_property($RigidBody3D, "gravity_scale", 0.1, 0)
	tween.tween_property($RigidBody3D/Area3D, "monitoring", true, 0)
	tween.tween_interval(0.7)
	tween.tween_property($Sprite3D, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.7).set_custom_interpolator(func(t: float) -> float:
		if curve == null:
			return t
		return curve.sample(t)
	)

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.get_parent().is_in_group("AllyBodyPart") or area.get_parent().is_in_group("EnemyBodyPart") :
		area.get_parent().use_item(effect)
		origin_attack.check_if_all_invokable_freed()
		queue_free()
