extends Node3D

@onready var myself : Array = [self]
@onready var origin_entity = get_parent().get_parent()

@onready var animated_sprite_3D :AnimatedSprite3D = $AnimatedSprite3D
@onready var selector_position = $SelectorPosition
@onready var collision_shape = $Area3D/CollisionShape3D
@onready var liveBarNode = $LiveBar

@export var max_position_offset := Vector3(1, 1, 0.2)
@export var trauma_decay: float = 3

const MESSAGE_SCENE = preload("res://Scr/UI/Components/in_game_message.tscn")

var trauma: float = 0.0
var time: float = 0.0

var local_life : float = 0.0
var local_defense : float = 0.0

var base_local_life : float = 0.0
var base_local_defense : float = 0.0
var body_part_is_main : bool = false

#region Setup Region
func setup(body_part_data, position_index, render_priority_index):
	await positions_and_collisions_setup(body_part_data, position_index, render_priority_index)
	await level_stats_scalling_setup(body_part_data.local_life, body_part_data.local_defense, body_part_data.main_body_part)
	
	if body_part_data.health_bar_texture_under == null:
		liveBarNode.position = selector_position.position
		liveBarNode.setup(local_life, base_local_life)
		if origin_entity.main_body_part != self:
			liveBarNode.energy_control.queue_free()
		else:
			liveBarNode.setup_energy(origin_entity.true_energy_capacity, origin_entity.actual_energy_capacity)
	else:
		liveBarNode.queue_free()
		var boss_bar_node = origin_entity.FIGHT_SCENE_PATH.create_health_bar(body_part_data)
		liveBarNode = boss_bar_node
		liveBarNode.setup(local_life, base_local_life)
		liveBarNode.health_texture_process_bar.texture_progress = body_part_data.health_bar_texture_progress
		liveBarNode.health_process_bar.texture_under = body_part_data.health_bar_texture_under

		liveBarNode.health_process_bar.texture_progress = body_part_data.health_bar_texture_progress
	
	animated_sprite_3D.set_collision_size()
	
	animated_sprite_3D.play("Idle")

func level_stats_scalling_setup(new_local_life, new_local_defense, new_local_level):
	if new_local_level:
		body_part_is_main = true
	local_life = new_local_life + origin_entity.data["level"]
	local_defense = new_local_defense + origin_entity.data["level"]
	base_local_life = new_local_life + origin_entity.data["level"]
	base_local_defense = new_local_defense + origin_entity.data["level"]

func positions_and_collisions_setup(body_part_data, position_index, render_priority_index):
	name = body_part_data.character.resource_name

	animated_sprite_3D.sprite_frames = body_part_data.character
	animated_sprite_3D.render_priority = render_priority_index 
	animated_sprite_3D.material_override = animated_sprite_3D.material_override.duplicate()
	
	animated_sprite_3D.material_override.render_priority = render_priority_index
	animated_sprite_3D.material_override.set_shader_parameter("texture_albedo", animated_sprite_3D.sprite_frames.get_frame_texture("Idle", 0))
	animated_sprite_3D.material_override.set_shader_parameter("outline_width", 1)

	collision_shape.shape = body_part_data.shape3D
	collision_shape.position = body_part_data.shape_position + Vector3(0, position_index, position_index)
	animated_sprite_3D.position += Vector3(0, position_index, position_index)

	selector_position.position = body_part_data.selector_point_position
#endregion

#region select related Region
func select_body_part():
	if !check_if_can_foccuse():
		return

	origin_entity.FIGHT_SCENE_PATH.selected_enemy(myself)
	animated_sprite_3D.add_to_group("SELECTARROW")
	animated_sprite_3D.material_override.set_shader_parameter("enable_outline", true)
	animated_sprite_3D.material_override.set_shader_parameter("outline_color", Color("ffff00"))

func above_body_part():
	if !check_if_can_foccuse():
		return
	animated_sprite_3D.material_override.set_shader_parameter("enable_outline", true)
	animated_sprite_3D.material_override.set_shader_parameter("outline_color", Color("ffffff"))

func above_body_part_quit():
	if !check_if_can_foccuse():
		return
	animated_sprite_3D.material_override.set_shader_parameter("enable_outline", false)

func check_if_can_foccuse() -> bool:
	if origin_entity.FIGHT_SCENE_PATH.selected_target != null:
		match origin_entity.FIGHT_SCENE_PATH.target_enum:
			origin_entity.FIGHT_SCENE_PATH.selected_target.can_only_target_himself: 
				return false
			origin_entity.FIGHT_SCENE_PATH.selected_target.can_target_all_enemies:
				return false
			origin_entity.FIGHT_SCENE_PATH.selected_target.can_only_target_enemies:
				if origin_entity.data["type"] == "enemy":
					if !origin_entity.FIGHT_SCENE_PATH.focussed_entities.is_empty() :
						for entity in origin_entity.FIGHT_SCENE_PATH.focussed_entities:
							if entity["origin_entity"].data["type"] == "enemy":
								if entity["origin_entity"] == origin_entity:
									return true
								return false
					return true
				return false
			origin_entity.FIGHT_SCENE_PATH.selected_target.can_only_target_allies:
				if origin_entity.data["type"] == "player":
					if !origin_entity.FIGHT_SCENE_PATH.focussed_entities.is_empty() :
						for entity in origin_entity.FIGHT_SCENE_PATH.focussed_entities:
							if entity["origin_entity"].data["type"] == "player":
								if entity["origin_entity"] == origin_entity:
									return true
								return false
					return true
				return false
			origin_entity.FIGHT_SCENE_PATH.selected_target.can_target_all_allies:
				return false
			origin_entity.FIGHT_SCENE_PATH.selected_target.can_target_everybody:
				return false
		return false
	return false
#endregion

#region mouse input Region
func _on_area_3d_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouse and Input.is_action_just_pressed("click"):
		select_body_part()

func _on_area_3d_mouse_entered() -> void:
	if !animated_sprite_3D.is_in_group("SELECTARROW"):
		above_body_part()

func _on_area_3d_mouse_exited() -> void:
	if !animated_sprite_3D.is_in_group("SELECTARROW"):
		above_body_part_quit()
#endregion

#region calculate damage Region
func get_damage(damage_type, damage_multiplier : float = 1.0, damage : float = 1.0,):
	if !origin_entity.defense_delay <= origin_entity.max_defense_delay:
		await calculate_damage(damage_type,damage_multiplier, damage)
			##var resource = DialogueManager.create_resource_from_text("~ start \n " + data["name"] + ": hola,soy un "+ data["name"] +"!")
			##DialogueManager.show_example_dialogue_balloon(resource, "start")
			##FIGHT_SCENE_PATH.battle_paused = true
			##await DialogueManager.dialogue_ended
			##FIGHT_SCENE_PATH.battle_paused = false
			##FIGHT_SCENE_PATH.turns()
	else:
		point_score("chaos", "Bloqueado", )

func use_item(effect):
	local_life += effect
	check_if_body_part_is_down()
	point_score("chaos" ,str(effect))
	liveBarNode.update_life_bar(local_life, base_local_life)

func calculate_damage(damage_type, damage_multiplier, brute_damage):
	add_trauma(100)
	modulate_body_part(damage_type)
	var real_damage = (brute_damage * damage_multiplier) - local_defense
	
	if real_damage <= 0:
		real_damage = 0

	print(self.name + " | "+ "Daño bruto: " + str(brute_damage) + " Defensa local " + str(local_defense) + " Daño real " + str(real_damage))

	local_life -= real_damage

	if origin_entity.main_body_part != self:
		origin_entity.main_body_part.put_true_damage(real_damage)

	check_if_body_part_is_down()
	var message = str(real_damage)
	point_score(damage_type, message)

	print(self.name + " | "+ "A la parte: " +self.name +" le queda:  "+ str(local_life))
	liveBarNode.update_life_bar(local_life, base_local_life)

var modulate_tween : Tween

func modulate_body_part(damage_type):
	var new_modulate_color
	match damage_type:
		"neutral":
			new_modulate_color = Color(1.0, 1, 1, 1.0)
		"fire":
			new_modulate_color = Color(0.898, 0.494, 0.067, 1.0)
		"chaos":
			new_modulate_color = Color(1.0, 0.115, 0.421, 1.0)
		"electricity":
			new_modulate_color = Color(0.769, 1.0, 0.871, 1.0)
		"cure":
			new_modulate_color = Color(0.071, 1.0, 0.435, 1.0)
	if modulate_tween:
		if modulate_tween.is_running():
			modulate_tween.kill()
	modulate_tween = animated_sprite_3D.create_tween()
	modulate_tween.tween_property(animated_sprite_3D.material_override, "shader_parameter/enable_modulate", true, 0).set_ease(Tween.EASE_OUT_IN)
	modulate_tween.tween_property(animated_sprite_3D.material_override, "shader_parameter/tint_color", new_modulate_color, 0.0).set_ease(Tween.EASE_OUT_IN)
	modulate_tween.tween_interval(0.45)
	modulate_tween.tween_property(animated_sprite_3D.material_override, "shader_parameter/tint_color", Color(1.0, 1, 1, 1.0), 0.0).set_ease(Tween.EASE_OUT_IN)
	modulate_tween.tween_property(animated_sprite_3D.material_override, "shader_parameter/enable_modulate", false, 0).set_ease(Tween.EASE_OUT_IN)

#endregion
	pass

func check_if_body_part_is_down():
	if local_life <= 0:
		visible = false
		remove_from_group("EnemyBodyPart")
		if body_part_is_main:
			origin_entity.character_down()

func put_true_damage(real_damage):
	local_life -= real_damage
	if local_life <= 0:
		visible = false
		remove_from_group("EnemyBodyPart")
		if body_part_is_main:
			origin_entity.character_down()

	var message = str(real_damage)

	print(self.name + " | "+ "A la parte: " +self.name +" le queda:  "+ str(local_life))
	liveBarNode.update_life_bar(local_life, base_local_life)
#endregion

#region movement reaction Region
func _process(delta: float) -> void:
	if trauma > 0.0:
		trauma = max(trauma - trauma_decay * delta, 0.0)
		time += delta * 30.0
		_apply_shake()

func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 2.0)

func _apply_shake() -> void:
	var shake := trauma * trauma
	# Aplica desplazamiento directo usando offset y rotación
	animated_sprite_3D.offset.x = randf_range(-1.0, 1.0) * max_position_offset.x * shake
	animated_sprite_3D.offset.y = randf_range(-1.0, 1.0) * max_position_offset.y * shake
#endregion

func get_marker_position(Type : String):
	return origin_entity.get_marker_position(Type)

func point_score(damage_type, message : String):
	var scene = MESSAGE_SCENE.instantiate()
	origin_entity.add_child(scene)
	scene.position += Vector3(0, 0.3, 0.1)
	match damage_type:
		"neutral":
			scene.setup(message)
		"fire":
			scene.setup(message,Color(0.898, 0.494, 0.067, 1.0))
		"chaos":
			scene.setup(message,Color(1.0, 0.115, 0.421, 1.0))
		"electricity":
			scene.setup(message,Color(0.769, 1.0, 0.871, 1.0))
		"cure":
			scene.setup(message,Color(0.071, 1.0, 0.435, 1.0))
