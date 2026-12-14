class_name DirectPunchMovement
extends FightMovements

func executed(effect, self_node : Node3D, target_nodes: Array = []):
	var target = target_nodes[0]
	var tween : Tween = self_node.create_tween()
	tween.tween_callback(sparking_shader_effect.bind(self_node))
	for i in 3:
		tween.tween_property(self_node, "global_position", 
		Vector3(
			target.get_marker_position("hit_position_3").x + randf_range(0.2, -0.2), 
			self_node.global_position.y, 
			target.get_marker_position("hit_position_3").z + randf_range(0.2, -0.2) ), 1.5)\
				.set_trans(Tween.TRANS_SINE)\
				.set_ease(Tween.EASE_OUT)
	
	tween.tween_callback(self_node.main_body_part.animated_sprite_3D.set_process.bind(true))
	tween.tween_property(self_node, "global_position:x", target.global_position.x, 0.25)\
		.set_trans(Tween.TRANS_LINEAR)

	tween.tween_callback(check_if_can_hit.bind(target, self_node, effect))

func check_if_can_hit(target, self_node, effect):
	var target_original_y_position = target.global_position.y

	var tween : Tween = self_node.create_tween()
	if target.origin_entity.defense_delay >= target.origin_entity.max_defense_delay:
		tween.tween_callback(self_node.attack.bind(effect,self_node.true_damage, target))
			
		tween.tween_callback(self_node.activate.bind(true))
	#
		tween.tween_property(self_node, "global_position:x", target.get_marker_position("hit_position_1").x -0.9, 0.25)\
			.set_ease(Tween.EASE_OUT)
		
		tween.parallel().tween_property(target.origin_entity, "global_position:y", target.global_position.y + 1, 0.2)\
			.set_ease(Tween.EASE_OUT)
		tween.tween_property(target.origin_entity, "global_position:y", target_original_y_position, 0.1)\
			.set_trans(Tween.TRANS_BOUNCE)\
			.set_ease(Tween.EASE_OUT)
	#
	else:
		tween.tween_property(self_node, "global_position", 
		Vector3(
			target.get_marker_position("hit_position_3").x + randf_range(0.2, -0.2), 
			self_node.global_position.y, 
			target.get_marker_position("hit_position_3").z + randf_range(0.2, -0.2) ), 0.8)\
				.set_trans(Tween.TRANS_BOUNCE)\
				.set_ease(Tween.EASE_OUT)
		target.point_score("chaos", "Bloqueado", )
	
	tween.tween_property(self_node, "global_position", self_node.original_position, 1)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(self_node.activate.bind(false))
	tween.tween_callback(self_node.main_body_part.animated_sprite_3D.set_process.bind(false))

	tween.tween_callback(self_node.FIGHT_SCENE_PATH.turns)

func sparking_shader_effect(enemy):
	if not is_instance_valid(enemy) or not enemy.flare:
		return

	var sprite = enemy.flare
	if not sprite.material_override:
		return

	if sprite.has_meta("spark_tween"):
		var prev_tw : Tween = sprite.get_meta("spark_tween")
		if is_instance_valid(prev_tw) and prev_tw.is_running():
			prev_tw.kill()

	var mat := sprite.material_override.duplicate() as ShaderMaterial
	var original_mat := sprite.material_override.duplicate() as ShaderMaterial
	var flare_tex : GradientTexture2D= mat.get_shader_parameter("flare_texture")

	if not (flare_tex is GradientTexture2D) or not flare_tex.gradient:
		sprite.material_override = mat
		return

	var tex_copy := flare_tex.duplicate() as GradientTexture2D
	var grad := flare_tex.gradient.duplicate() as Gradient
	tex_copy.gradient = grad
	mat.set_shader_parameter("flare_texture", tex_copy)
	sprite.material_override = mat

	if grad.get_point_count() <= 1:
		return

	var base_offset_1 : float
	if sprite.has_meta("base_offset_1"):
		base_offset_1 = sprite.get_meta("base_offset_1")
	else:
		base_offset_1 = grad.get_offset(1)
		sprite.set_meta("base_offset_1", base_offset_1)

	var start_color1 := Color(0.85, 0.38, 0.78)
	var start_color2 := Color(0.99, 0.51, 0.63)
	var start_offset := 0.01
	var target_offset := 0.2
	var duration := 4.5

	mat.set_shader_parameter("primary_color", start_color1)
	mat.set_shader_parameter("secondary_color", start_color2)
	grad.set_offset(1, start_offset)

	var tw : Tween = enemy.get_tree().create_tween()
	sprite.set_meta("spark_tween", tw)

	tw.tween_method(
		func(val: float): grad.set_offset(1, val),
		start_offset,
		target_offset,
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tw.parallel().tween_property(mat, "shader_parameter/primary_color", Color(1.0, 1.0, 1.0), duration)
	tw.parallel().tween_property(mat, "shader_parameter/secondary_color", Color(1.0, 1.0, 1.0), duration)

	tw.tween_method(
		func(val: float): grad.set_offset(1, val),
		start_offset,
		1.0,
		0.25
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tw.tween_callback(func():
		grad.set_offset(1, base_offset_1)
		mat.set_shader_parameter("primary_color", Color.BLACK)
		mat.set_shader_parameter("secondary_color", Color.BLACK)
	)
	tw.tween_property(sprite, "material_override", original_mat, 0)
