extends Node3D

@onready var movements_container = $CanvasLayer/FightInterface/MovementTypeControl/ScrollContainer/VBoxContainer
@onready var fight_interface = $CanvasLayer/FightInterface
@onready var movement_card = $CanvasLayer/CharacterMovementCard
@onready var inputs_comands = $CanvasLayer/InputsComands
@onready var mouse_follower = $CanvasLayer/MouseFollower

var camera_tween : Tween
var progress_bar_tween : Tween

var charactersInBattleArray : Dictionary = {}
var turnDictionary : Dictionary = {}

var enemies_origin_nodes : Array = []
var combatientes: Array = []
var turnArray : Array = []
var selected_enemies : Array = []
var focussed_entities : Array = []

var target_enum 
var selected_target
var battle_paused : bool = false

const ENEMY_SCENE = preload("res://Scr/Entities/InFight/entity_in_fight.tscn")
const END_FIGHT_SCENE = preload("res://Scr/Combat/fight_end_scene.tscn")
const TYPE_MOVEMENT_SCENE = preload("res://Scr/UI/Components/type_attack_button.tscn")
const INPUT_BUTTONS = preload("res://Scr/UI/Components/input_buttons.tscn")
const ITEM_INVOKER_SCENE = preload("res://Scr/Combat/movement_components/ItemInvoker.tscn")
const BOSS_HEALTH_BAR_SCENE = preload("res://Scr/UI/Components/BossLiveBar.tscn")

func setup(new_character, new_enemy_nodes):
	charactersInBattleArray.merge(new_character)
	enemies_origin_nodes = new_enemy_nodes
	global_position = Vector3(0,10,0)
	$CanvasLayer.visible = true
	await set_keys()
	await turns()
	enterExitAnimation()
	$AnimationPlayer.play("ingrese")

func create_health_bar(body_part_data):
	var new_health_bar = BOSS_HEALTH_BAR_SCENE.instantiate()
	
	$CanvasLayer/BossHealthBar.add_child(new_health_bar)
	new_health_bar.sprite_texture_over.position = body_part_data.sprite_bar_position
	new_health_bar.health_process_bar.position = body_part_data.progress_bar_position
	new_health_bar.health_texture_process_bar.position = body_part_data.progress_bar_position
	
	new_health_bar.sprite_texture_over.texture = body_part_data.health_bar_texture_over

	new_health_bar.position = Vector2.ZERO
	
	return new_health_bar



func clean():
	battle_paused = false
	for e in $Enemies.get_children():
		e.queue_free()
	for e in $Characters.get_children():
		e.queue_free()
	turnArray.clear()
	charactersInBattleArray.clear()
	turnDictionary.clear()
	enemies_origin_nodes.clear()
	combatientes.clear()
	focussed_entities.clear()
	clear_entities()

func clear_entities():
	pass

func finish_fight():
	$AnimationPlayer.play_backwards("ingrese")
	await enterExitAnimation()
	$CanvasLayer.visible = false
	await clean()
	GameDataManager.MAIN.finish_fight()

func set_keys():
	if !charactersInBattleArray.is_empty():
		for key in charactersInBattleArray.keys():
			if key == "players":
				var posible_positions_characters = $CharacterPosiblePositions.get_children()
				for player in charactersInBattleArray[key]:
					var character_to_instanciate = ENEMY_SCENE.instantiate()
					$Characters.add_child(character_to_instanciate)
					character_to_instanciate.global_position = Posible_spawn_positions(posible_positions_characters)
					await character_to_instanciate.setup(player)
					combatientes.append({
						"id": combatientes.size() + 1,
						"name": player["name"],
						"data": player,
						"type": "player",
						"able_to_fight" : true,
						"current_dist": 0.0,
						"speed": character_to_instanciate.true_speed,
						"node": character_to_instanciate,
						"main_body_node" : character_to_instanciate.main_body_part
					})
					character_to_instanciate.name = player["name"]
			if key == "enemies":
				var posible_positions_enemies = $EnemyPosiblePositions.get_children()
				for enemy in charactersInBattleArray[key]:
					var character_to_instanciate = ENEMY_SCENE.instantiate()
					$Enemies.add_child(character_to_instanciate)
					character_to_instanciate.global_position = Posible_spawn_positions(posible_positions_enemies)
					await character_to_instanciate.setup(enemy)
					combatientes.append({
						"id": combatientes.size() + 1,
						"name": enemy["name"],
						"data": enemy,
						"type": "enemy",
						"able_to_fight" : true,
						"current_dist": 0.0,
						"speed": character_to_instanciate.true_speed,
						"node": character_to_instanciate,
						"main_body_node" : character_to_instanciate.main_body_part
					})
					character_to_instanciate.name = enemy["name"]

func nextTurns():
	
	if !charactersInBattleArray.is_empty():
		var turn_threshold: float = 100.0

		var hay_combatientes_activos: bool = false
		for combatiente in combatientes:
			if combatiente.get("able_to_fight", true) and combatiente.get("speed", 0.0) > 0.0:
				hay_combatientes_activos = true
				break

		if not hay_combatientes_activos:
			print_rich("[color=yellow]Aviso:[/color] No hay combatientes activos con velocidad mayor a 0.")
			return

		while turnArray.size() < 5:
			for combatiente in combatientes:
				if combatiente.get("able_to_fight", true):
					combatiente["current_dist"] += combatiente["speed"]

			while turnArray.size() < 5:
				var combatientes_listo = []
				
				for combatiente in combatientes:
					if combatiente.get("able_to_fight", true) and combatiente["current_dist"] >= turn_threshold:
						combatientes_listo.append(combatiente)

				if combatientes_listo.is_empty():
					break

				combatientes_listo.sort_custom(func(a, b): return a["current_dist"] > b["current_dist"])

				var winner = combatientes_listo[0]
				winner["current_dist"] -= turn_threshold

				var turn_snapshot: Dictionary = winner.duplicate(true)
				turnArray.append(turn_snapshot)

				if winner["type"] == "player":
					print_rich("Turno %d: [color=green][b]JUGADOR (%s)[/b][/color]" % [turnArray.size(), winner["name"]])
				else:
					print_rich("Turno %d: [color=red][b]ENEMIGO (%s)[/b][/color]" % [turnArray.size(), winner["name"]])

func turns():
	selected_enemies.clear()
	mouse_follower.disappear_tween()
	mouse_follower.clean_entities_inputs_comants()
	GameDataManager.MAIN.camera.move_camera(Vector3(0,0,0), Vector3(deg_to_rad(-15), 0,0), 2)
	if !charactersInBattleArray.is_empty():
		if battle_paused:
			return
		while turnArray.size() < 5:
			nextTurns()
			turn()

		clear_entities()
		var next_turn = turnArray.pop_front()

		for movement in movements_container.get_children():
			movement.queue_free()

		if !focussed_entities.is_empty():
			for entity : Dictionary in focussed_entities: 
				entity["already_checked"] = false
				if entity["origin_entity"] == next_turn["node"]:
					
					entity["remaining_turns"] -= 1
					if entity["remaining_turns"] <= 0:
						focussed_entities.erase(entity)

		if next_turn["type"] == "enemy" and next_turn["able_to_fight"]:
			next_turn["node"].opponent_attack_logic()
			return
		elif next_turn["type"] == "player":
			next_turn["node"]._activate_turn()
			fight_interface.appear_animation()
			$CanvasLayer/FightInterface.origin_character = next_turn["node"]
			return
		else:
			print_rich("[color=yellow]Aviso:[/color] Cola de turnos vacía.")
	$CanvasLayer/MouseFollower.disappear_tween()

func turn():
	var i = 0
	for node in $CanvasLayer/Node2D/Cards.get_children():
		if node is Node2D:
			node.enemy_of_origin = turnArray[i]["main_body_node"]
			var sprite_resource = "res://Resources/SpriteFramesResources/"+turnArray[i]["name"]+".tres"
			node.TypeCard.animation = turnArray[i]["type"]
			node.CharacterCard.sprite_frames = load(sprite_resource)
			node.CharacterCard.play("Idle")
			i += 1
	clean_entities_inputs_comants()

func enterExitAnimation():
	var tween := create_tween()
	$CanvasLayer/BackBufferCopy/ColorRect.material.set_shader_parameter("progress", 0.7)  
	$CanvasLayer/BackBufferCopy/ColorRect.material.set_shader_parameter("pixel_count", 264.0) 

	tween.tween_property($CanvasLayer/BackBufferCopy/ColorRect.material, "shader_parameter/progress", 0, 1.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

	tween.parallel().tween_property($CanvasLayer/BackBufferCopy/ColorRect.material, "shader_parameter/pixel_count", 16.0, 1.5)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN_OUT)

	await tween.finished

func Posible_spawn_positions(Posible_positions) -> Vector3:
	if !Posible_positions.is_empty():
		return Posible_positions.pop_front().global_position
	else:
		return Vector3(0,0,0)

func update_characters_in_fight(character_to_delete : Node3D):
	var target_id: int = character_to_delete.data.get("id", -1)
	for combatiente in combatientes:
		if combatiente["id"] == target_id:
			combatiente["able_to_fight"] = false
			combatiente["speed"] = 0.0
	turnArray = turnArray.filter(func(turn): return turn["node"] != character_to_delete)
	
	var check_enemies = 0
	var check_players = 0
	for combatiente in combatientes:
		if combatiente["type"] == "enemy" and combatiente["able_to_fight"]:
			check_enemies += 1
		if combatiente["type"] == "player" and combatiente["able_to_fight"]:
			check_players += 1
	if check_enemies == 0:
		instanciate_end()
	if check_players == 0:
		Defeat()
	check_enemies = 0
	check_players = 0
	nextTurns()
	turn()

func instanciate_end():
	get_parent().get_parent().music_selector("end_fight")
	var scene = END_FIGHT_SCENE.instantiate()
	for node in enemies_origin_nodes:
		node.queue_free()
	add_child(scene)

func Defeat():
	battle_paused = true
	$AnimationPlayer.play("Defeat")
	get_parent().get_parent().music_selector("end_fight")

func chooseBackgroundScenary(scenary_fight_background):
	if scenary_fight_background == "lol":
		$ColorRect3.self_modulate = Color("61bc58")

#region Button instanciate
func prepare_scape_options(node):
	modulate_body_parts(node.main_body_part, false, Color("ffffff"))
	var scape_button = TYPE_MOVEMENT_SCENE.instantiate()
	movements_container.add_child(scape_button)
	scape_button.appear_animation()
	scape_button.name_label.text = "Escapar"
	scape_button.button.button_down.connect(_on_scape_button_pressed)

func prepare_attack_options(node):
	camera_control(node.position + Vector3(-0.45, -0.2, 0), 1.1)
	modulate_body_parts(node.main_body_part)
	if node:
		for attack : Resource in node.FightResourceStats.SpecialActions:
			if !attack.unique_movement:
				var button = TYPE_MOVEMENT_SCENE.instantiate()
				movements_container.add_child(button)
				button.movement_resource = attack
				button.description_label.text = attack.description.to_upper()
				button.button.button_down.connect(_on_attack_button_pressed.bind(button, node))
				button.appear_animation()

				if attack.resource_name:
					button.number_label.text = str(int(attack.energy_consumtion))
					button.name_label.text = attack.resource_name

				match button.movement_resource.attack_target:
					button.movement_resource.attackTarget.can_only_target_himself:
						button.sprite.play("can_only_target_himself")
					button.movement_resource.attackTarget.can_target_all_enemies:
						button.sprite.play("can_target_all_enemies")
					button.movement_resource.attackTarget.can_only_target_enemies:
						button.sprite.play("can_only_target_enemies")
					button.movement_resource.attackTarget.can_only_target_allies:
						button.sprite.play("can_only_target_allies")
					button.movement_resource.attackTarget.can_target_all_allies:
						button.sprite.play("can_target_all_allies")
					button.movement_resource.attackTarget.can_target_everybody:
						button.sprite.play("can_target_everybody")

				match button.movement_resource.attack_effect:
					button.movement_resource.attackEffect.neutral:
						button.effects_animated_sprite_2D.play("neutral")
					button.movement_resource.attackEffect.fire:
						button.effects_animated_sprite_2D.play("fire")
					button.movement_resource.attackEffect.chaos:
						button.effects_animated_sprite_2D.play("chaos")
					button.movement_resource.attackEffect.electricity:
						button.effects_animated_sprite_2D.play("electricity")
				
				if button.movement_resource.movement_icon:
					button.icon.texture = load(button.movement_resource.movement_icon.load_path)

func prepare_unique_attack_options(node):
	camera_control(node.position + Vector3(-0.45, -0.2, 0), 1.1)
	modulate_body_parts(node.main_body_part)
	if node:
		for attack : FightMovements in node.FightResourceStats.SpecialActions:
			if attack.unique_movement:
				var button = TYPE_MOVEMENT_SCENE.instantiate()
				movements_container.add_child(button)
				button.movement_resource = attack
				button.description_label.text = attack.description.to_upper()
				button.button.button_down.connect(_on_attack_button_pressed.bind(button, node))
				button.appear_animation()

				if attack.resource_name:
					button.number_label.text = str(int(attack.energy_consumtion))
					button.name_label.text = attack.resource_name

				match button.movement_resource.attack_target:
					button.movement_resource.attackTarget.can_only_target_himself:
						button.sprite.play("can_only_target_himself")
					button.movement_resource.attackTarget.can_target_all_enemies:
						button.sprite.play("can_target_all_enemies")
					button.movement_resource.attackTarget.can_only_target_enemies:
						button.sprite.play("can_only_target_enemies")
					button.movement_resource.attackTarget.can_only_target_allies:
						button.sprite.play("can_only_target_allies")
					button.movement_resource.attackTarget.can_target_all_allies:
						button.sprite.play("can_target_all_allies")
					button.movement_resource.attackTarget.can_target_everybody:
						button.sprite.play("can_target_everybody")

				match button.movement_resource.attack_effect:
					button.movement_resource.attackEffect.neutral:
						button.effects_animated_sprite_2D.play("neutral")
					button.movement_resource.attackEffect.fire:
						button.effects_animated_sprite_2D.play("fire")
					button.movement_resource.attackEffect.chaos:
						button.effects_animated_sprite_2D.play("chaos")
					button.movement_resource.attackEffect.electricity:
						button.effects_animated_sprite_2D.play("electricity")
				
				if button.movement_resource.movement_icon:
					button.icon.texture = load(button.movement_resource.movement_icon.load_path)

func prepare_item_options(node):
	camera_control(node.position + Vector3(-0.45, -0.2, 0), 1.1)
	modulate_body_parts(node.main_body_part)
	if node:
		for attack : Resource in $CanvasLayer/FightInterface.FightResourceStats.SpecialActions:
			var button = TYPE_MOVEMENT_SCENE.instantiate()
			movements_container.add_child(button)
			button.movement_resource = attack
			button.description_label.text = attack.description
			button.button.button_down.connect(_on_item_button_pressed.bind(button, node))
			
			button.appear_animation()

			if attack.resource_name:
				button.number_label.text = str(int(attack.avaliable))
				button.name_label.text = attack.resource_name

			match button.movement_resource.attack_target:
				button.movement_resource.attackTarget.can_only_target_himself:
					button.sprite.play("can_only_target_himself")
				button.movement_resource.attackTarget.can_target_all_enemies:
					button.sprite.play("can_target_all_enemies")
				button.movement_resource.attackTarget.can_only_target_enemies:
					button.sprite.play("can_only_target_enemies")
				button.movement_resource.attackTarget.can_only_target_allies:
					button.sprite.play("can_only_target_allies")
				button.movement_resource.attackTarget.can_target_all_allies:
					button.sprite.play("can_target_all_allies")
				button.movement_resource.attackTarget.can_target_everybody:
					button.sprite.play("can_target_everybody")

			match button.movement_resource.attack_effect:
				button.movement_resource.attackEffect.neutral:
					button.effects_animated_sprite_2D.play("neutral")
				button.movement_resource.attackEffect.fire:
					button.effects_animated_sprite_2D.play("fire")
				button.movement_resource.attackEffect.chaos:
					button.effects_animated_sprite_2D.play("chaos")
				button.movement_resource.attackEffect.electricity:
					button.effects_animated_sprite_2D.play("electricity")
				button.movement_resource.attackEffect.cure:
					button.effects_animated_sprite_2D.play("cure")
			
			if button.movement_resource.movement_icon:
				button.icon.texture = load(button.movement_resource.movement_icon.load_path)

func _on_attack_button_pressed(button_node, node):
	if button_node.is_selected:
		_on_button_double_pressed_movement(node)
		return

	await select_entities(button_node, node)
	node.selected_attack = button_node.movement_resource
	node.main_body_part.liveBarNode.show_energy_usage(node.actual_energy_capacity)

func _on_item_button_pressed(button_node, node):
	if button_node.is_selected:
		if button_node.movement_resource.avaliable < selected_enemies.size():
			GameDataManager.MAIN.camera.add_trauma(0.5)
			return
		_on_button_double_pressed_item(node)
		return
	fight_interface.selected_attack = button_node.movement_resource
	select_entities(button_node, node)

func select_entities(button_node, node):
	await unselect_objetive()
	await clear_entities()
	
	match button_node.movement_resource.attack_target:
		button_node.movement_resource.attackTarget.can_only_target_himself: 
			camera_control(node.position + Vector3(-0.45, -0.2, 0), 1.1)
			select_itself(node)
		button_node.movement_resource.attackTarget.can_target_all_enemies:
			camera_control($EnemyPosiblePositions/Marker3D4.position + Vector3(0.4, -0.1, 0), 1.7)
			select_all_oponnents()
		button_node.movement_resource.attackTarget.can_only_target_enemies:
			camera_control($EnemyPosiblePositions/Marker3D4.position + Vector3(0.4, -0.1, 0), 1.4)
			select_random_oponents()
		button_node.movement_resource.attackTarget.can_only_target_allies:
			camera_control($CharacterPosiblePositions/Marker3D.position + Vector3(-1.3, -0.1, 0), 1.4)
			select_random_allies()
		button_node.movement_resource.attackTarget.can_target_all_allies:
			camera_control($CharacterPosiblePositions/Marker3D.position + Vector3(-1.3, -0.1, 0), 1.7)
			select_all_allies()
		button_node.movement_resource.attackTarget.can_target_everybody:
			camera_control(self.position + Vector3(0, 0.5, 0), 2.2)
			select_all_entities()
	selected_target = button_node.movement_resource.attackTarget
	target_enum = button_node.movement_resource.attack_target
	
	for movement_container in movements_container.get_children():
		movement_container.decrease_tween()
	button_node.grow_tween()

func _on_button_double_pressed_item(node):
	if node:
		modulate_body_parts(node.main_body_part, false, Color("ffffff"))
		var active_characters : Array = []
		
		camera_control()
		if !selected_enemies.is_empty():
			for movement in movements_container.get_children():
				movement.button.disabled = true
		
		var i = ITEM_INVOKER_SCENE.instantiate()
		add_child(i)
		i.global_position = node.global_position
		await i.setup(selected_enemies, node)

		active_characters.append_array(selected_enemies)
		movement_card.setup(fight_interface.selected_attack.attack_effect, fight_interface.selected_attack.attackEffect ,fight_interface.selected_attack.movement_icon, active_characters, node.data["type"])
		fight_interface.disappear_animation()

		unselect_objetive()

func _on_button_double_pressed_movement(node):
	
	if node.selected_attack:
		modulate_body_parts(node.main_body_part, false, Color("ffffff"))
		var active_characters : Array = []
		
		if node.selected_attack.energy_consumtion >= node.actual_energy_capacity:
			GameDataManager.MAIN.camera.add_trauma(0.5)
			return
		
		camera_control()
		if !selected_enemies.is_empty():
			for movement in movements_container.get_children():
				movement.button.disabled = true
		
		node.basic_attack(selected_enemies)
		print(selected_enemies)

		if node.selected_attack.attack_target != node.selected_attack.attackTarget.can_only_target_himself:
			active_characters.append(node.main_body_part)
		
		
		active_characters.append_array(selected_enemies)
		
		movement_card.setup(node.selected_attack.attack_effect, node.selected_attack.attackEffect ,node.selected_attack.movement_icon, active_characters, node.data["type"])
		fight_interface.disappear_animation()
		fight_interface.close_movement_section()

		unselect_objetive()

		node.main_body_part.liveBarNode.progress_bar_alterate(node.actual_energy_capacity - node.selected_attack.energy_consumtion, node.main_body_part.liveBarNode.energy_texture_process_bar)

func _on_scape_button_pressed():
	finish_fight()
#endregion

#region Enemy selection
func selected_enemy(Enemy_node : Array):
	var actual_arrows = get_tree().get_nodes_in_group("SELECTARROW")
	selected_enemies.clear()
	for arrow : AnimatedSprite3D in actual_arrows:
		arrow.remove_from_group("SELECTARROW")
		arrow.material_override.set_shader_parameter("enable_outline", false)
	
	for node : Node3D in Enemy_node:
		selected_enemies.append(node)

func unselect_objetive():
	var actual_arrows = get_tree().get_nodes_in_group("SELECTARROW")
	for arrow : AnimatedSprite3D in actual_arrows:
		arrow.remove_from_group("SELECTARROW")
		arrow.material_override.set_shader_parameter("enable_outline", false)

	selected_enemies.clear()

func select_random_oponents():
	if focussed_entities.is_empty():
		var all_body_parts : = get_tree().get_first_node_in_group("EnemyBodyPart")
		set_outline([all_body_parts])
	else:
		for entity in focussed_entities:
			if entity["BodyPart"].origin_entity.data["type"] == "enemy":
				if !entity["BodyPart"].get_node("AnimatedSprite3D").is_in_group("SELECTARROW"):
					set_outline(entity)
					break

func select_random_allies():
	var all_body_parts : = get_tree().get_first_node_in_group("AllyBodyPart")
	set_outline([all_body_parts])

func select_all_allies():
	var all_body_parts : Array = get_tree().get_nodes_in_group("AllyBodyPart")
	set_outline(all_body_parts)

func select_itself(node):
	set_outline(node.body_parts)

func select_all_oponnents():
	var all_body_parts : Array = get_tree().get_nodes_in_group("EnemyBodyPart")
	set_outline(all_body_parts)

func select_all_entities():
	var all_body_parts : Array = get_tree().get_nodes_in_group("BodyPart")
	set_outline(all_body_parts)

var modulate_tween : Tween

func set_outline(new_body_parts : Array):
	for i : Node3D in new_body_parts:
		selected_enemies.append(i)
		i.get_node("AnimatedSprite3D").add_to_group("SELECTARROW")
		i.get_node("AnimatedSprite3D").material_override.set_shader_parameter("enable_outline", true)
		i.get_node("AnimatedSprite3D").material_override.set_shader_parameter("outline_color", Color("ffff00"))

func modulate_body_parts(self_node, new_modulate_bool : bool = true, new_modulate_color : Color = Color("5b5b5b")):
	var all_body_parts : Array = get_tree().get_nodes_in_group("AllyBodyPart")
	if modulate_tween:
		if modulate_tween.is_running():
			modulate_tween.kill()
	for i : Node3D in all_body_parts:
		
		if i != self_node:
			modulate_tween = i.create_tween()
			modulate_tween.tween_property(i.get_node("AnimatedSprite3D").material_override, "shader_parameter/tint_color", new_modulate_color, 0.45).set_ease(Tween.EASE_OUT_IN)
#endregion

func camera_control(new_position : Vector3 = Vector3.ZERO, new_size : float = 2, duration: float = 0.35):
	if camera_tween and camera_tween.is_valid():
		camera_tween.kill()

	camera_tween = create_tween().set_parallel(true)
	camera_tween.set_trans(Tween.TRANS_CUBIC)
	camera_tween.set_ease(Tween.EASE_OUT)    
	
	camera_tween.tween_property(GameDataManager.MAIN.camera, "position:y", new_position.y, duration)
	camera_tween.tween_property(GameDataManager.MAIN.camera, "position:x", new_position.x, duration)
	camera_tween.tween_property(GameDataManager.MAIN.camera, "size", new_size, duration)

#esto es temporal

func set_entities_inputs_comants(type_action : String = "", entities_array : Array = []):
	var array_for_inputs : Array = []
	var array_for_input_order : Array = ["W", "A", "S", "D"]
	var index_number : int = 0
	for entity : Node3D in entities_array:
		if entity.is_entity_ally:
			if index_number <= 3:
				var new_entry : Dictionary = {
					str(entity.name) :{
						"origin_node" : entity,
						"input_origin" : array_for_input_order[index_number],
						"input_color" : entity.FightResourceStats.input_color
					}
				}
				entity.set_meta("Input", array_for_input_order[index_number])
				array_for_inputs.append(
					new_entry
				)
		index_number += 1
	
	for i : Dictionary in array_for_inputs:
		for key in i.keys():
			var input_button = INPUT_BUTTONS.instantiate()
			$CanvasLayer/InputsComands/VBoxContainer.add_child(input_button)
			input_button.setup(type_action, i[key]["origin_node"], i[key]["input_origin"], i[key]["input_color"])

func clean_entities_inputs_comants():
	for nodes in $CanvasLayer/InputsComands/VBoxContainer.get_children():
		nodes.queue_free()
