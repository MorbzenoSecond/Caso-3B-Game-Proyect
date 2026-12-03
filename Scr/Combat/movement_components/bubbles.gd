extends Node3D

var objetive : Node3D
var speed : float = 1
var origin_attack : Node3D
var is_last_attack
var objetive_group : String
var randomness = randf_range(randf_range(-0.8, -0.5), randf_range(0.8, 0.5))

var first_objetive: Vector3
var is_first_objetive_reached : bool = false
var objetive_entities_are_allies : bool

func setup(new_direction, new_objetive : Node3D):

	objetive = new_objetive
	if !objetive.origin_entity.is_entity_ally:
		objetive_entities_are_allies = true
	else:
		objetive_entities_are_allies = false
	first_objetive = global_position + Vector3(randomness, randf_range(0.2,1), randomness)
	tween()

func _process(delta: float) -> void:
	if is_first_objetive_reached:
		
		if objetive != null:
			movement(delta, objetive)

			global_position += (-global_transform.basis.z).normalized() * speed * delta

func movement(delta, new_objetive):
	var to_target : Vector3 = new_objetive.global_position - global_position
	if to_target.length_squared() > 0.0001:
		var desired_dir: Vector3 = to_target.normalized()
		var current_dir :Vector3 = -global_transform.basis.z.normalized()
		
		var rot_delta: Quaternion = Quaternion(current_dir, desired_dir)
		var target_quat: Quaternion = (rot_delta * global_transform.basis.get_rotation_quaternion()).normalized()
		var current_quat: Quaternion = global_transform.basis.get_rotation_quaternion().normalized()

		var step: float = clamp(6 * delta, 0.0, 1.0)
		global_transform.basis = Basis(current_quat.slerp(target_quat, step))

func input() -> void:
	if objetive != origin_attack.origin_entity:
		if origin_attack.origin_entity.is_entity_ally:
			pass
		else:
			objetive_entities_are_allies = !objetive_entities_are_allies
			objetive = origin_attack.origin_entity
		color_tween(Color(0.87, 0.0, 0.0, 1.0), 3)
		speed = 3
		origin_attack.successfull_inputs += 1
		$AudioStreamPlayer3D.play()

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.get_parent().is_in_group("EnemyBodyPart") and objetive_entities_are_allies:
		area.get_parent().get_damage("chaos", 1, 1)
		if is_instance_valid(origin_attack):
			origin_attack.check_if_all_invokable_freed()
			queue_free()
	if area.get_parent().is_in_group("AllyBodyPart") and not objetive_entities_are_allies:
		area.get_parent().get_damage("chaos", 1, 1)
		if is_instance_valid(origin_attack):
			origin_attack.check_if_all_invokable_freed()
			queue_free()

func tween():
	var tween = create_tween()
	tween.tween_callback(color_tween.bind(Color(0.832, 0.052, 0.87, 1.0), 3))
	tween.parallel().tween_property(self, "global_position", first_objetive, 1)

	tween.tween_property(self, "is_first_objetive_reached", true, 0)
	tween.tween_callback(color_tween.bind(Color(0.901, 0.375, 1.0, 1.0), 10))

func color_tween(new_color : Color = Color(1.0, 1.0, 1.0, 1.0), time : float = 0.2):
	var tween = create_tween()
	var particles: GPUParticles3D = $Area3D/VisualEffectPurple/GPUParticles3D
	particles.material_override = particles.material_override.duplicate()
	var mat := particles.material_override as StandardMaterial3D
	
	var particles2: GPUParticles3D = $Area3D/VisualEffectPurple/GPUParticles3D2
	particles2.material_override = particles2.material_override.duplicate()
	var mat2 := particles2.material_override as StandardMaterial3D

	tween.tween_property(mat, "emission", new_color, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.parallel().tween_property(mat2, "emission", new_color, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)

func _on_timer_timeout() -> void:
	if is_instance_valid(origin_attack):
		origin_attack.check_if_all_bubbles_freed()
		queue_free()
