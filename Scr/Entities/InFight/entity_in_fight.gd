extends Node3D

@onready var hit_position_1 = $Node3D/HitPosition1
@onready var hit_position_2 = $Node3D/HitPosition2
@onready var hit_position_3 = $Node3D/HitPosition3
@onready var actions_positions = $ActionsPosition
@onready var original_position = global_position
@onready var FIGHT_SCENE_PATH = get_parent().get_parent()
@onready var flare = $Marker3D/Sprite3D

@export var FightResourceStats : FightMovementsResource
@export var is_entity_boss : bool = false

const BODY_PART_SCENE = preload("res://Scr/Combat/body_part.tscn")

# test_tools
@onready var shield_status : AnimatedSprite3D = $AnimatedSprite3D

var true_damage : float = 0.0
var true_speed : float = 0.0
var main_body_part
var body_parts : Array
var data : Dictionary
var selected_attack : Resource
var true_energy_capacity : float
var true_energy_recuperation : float
var actual_energy_capacity : float
var is_entity_ally : bool

const max_defense_delay : float = 0.3
var defense_delay : float = 0.3
var defense_executed_delay : float = 1.4
const max_defense_executed_delay : float = 1.4


var can_input : bool = true

#region Setup Region
func _ready() -> void:
	var mat : ShaderMaterial = flare.material_override 
	if mat:
		mat = mat.duplicate() as ShaderMaterial
		flare.material_override = mat

	await get_tree().process_frame
	original_position = global_position

func setup(character_data : Dictionary):
	if character_data:
		data = character_data
		match character_data["type"] as String:
			"player":
				shield_status.visible = true
				is_entity_ally = true
				hit_position_1.position.x = 0.2
				hit_position_2.position.x = 0.7
				hit_position_3.position.x = 0.15
			"enemy":
				shield_status.visible = false
				is_entity_ally = false
				hit_position_1.position.x = -0.2
				hit_position_2.position.x = -0.75
				hit_position_3.position.x = -0.15

		var ResourceDirection = "res://Resources/FightResources/CharacterResources/"+data["name"]+"FightResource.tres"
		if FileAccess.file_exists(ResourceDirection):
			FightResourceStats = load(ResourceDirection)
			level_stats_scalling()

		actions_positions.position =  FightResourceStats.actions_positions

		actual_energy_capacity = true_energy_capacity / 4

		var render_priority_index : int = 0
		var position_index : float = 0.00

		if !FightResourceStats.BodyParts.is_empty():
			for body_part in FightResourceStats.BodyParts:
				var scene : Node3D = BODY_PART_SCENE.instantiate()
				$BodyParts.add_child(scene)
				scene.name = body_part.character.resource_name
				scene.get_node("AnimatedSprite3D").set_collision_size()

				if body_part.main_body_part:
					main_body_part = scene

				body_parts.append(scene)

				render_priority_index -= 1
				position_index -= 0.01
				scene.setup(body_part, position_index, render_priority_index)
				match character_data["type"]:
					"player":
						scene.add_to_group("AllyBodyPart")
					"enemy":
						scene.add_to_group("EnemyBodyPart")

func level_stats_scalling():
	true_energy_capacity =  FightResourceStats.base_energy + data["level"]
	true_energy_recuperation = FightResourceStats.base_natural_recuperation + data["level"]
	true_damage = FightResourceStats.base_damage + data["level"]
	true_speed = FightResourceStats.base_speed + data["level"]
#endregion

func basic_attack(target_nodes: Array):
	var selected_entities : Array
	if is_entity_ally:
		FIGHT_SCENE_PATH.set_entities_inputs_comants("Attack", [self])
		if selected_attack.movement_uses_mouse_follower:
			FIGHT_SCENE_PATH.mouse_follower.set_entities_inputs_comants([self])
		FIGHT_SCENE_PATH.mouse_follower.appear_tween()
	else:
		for node in target_nodes:
			selected_entities.append(node.origin_entity)
			FIGHT_SCENE_PATH.mouse_follower.appear_tween()
		if selected_attack.movement_uses_mouse_follower:
			FIGHT_SCENE_PATH.mouse_follower.set_entities_inputs_comants(selected_entities)
		FIGHT_SCENE_PATH.set_entities_inputs_comants("Defend", selected_entities)
	var effect: String = ""
	match selected_attack.attack_effect:
		selected_attack.attackEffect.neutral:
			effect = "neutral"
		selected_attack.attackEffect.fire:
			effect = "fire"
		selected_attack.attackEffect.chaos:
			effect = "chaos"
		selected_attack.attackEffect.electricity:
			effect = "electricity"

	actual_energy_capacity -= selected_attack.energy_consumtion
	var i
	if selected_attack:
		i = selected_attack
		
		i.executed(effect, self, target_nodes)
		return

func activate(status):
	main_body_part.animated_sprite_3D.set_process(status)

func activate_input():
	if defense_executed_delay >= max_defense_executed_delay:
		defense_executed_delay = 0
		defense_delay = 0

func _process(delta: float) -> void:
	if defense_delay <= max_defense_delay:
		defense_delay += delta
		shield_status.animation = "Green"
		can_input = false
		return

	if defense_executed_delay <= max_defense_executed_delay:
		defense_executed_delay += delta
		shield_status.animation = "Yellow"
		
		return
	shield_status.animation = "None"
	can_input = true

func provoque():
	var turns = 3
	var provoque_status : = {"origin_entity": self, "BodyPart" : main_body_part, "remaining_turns": turns, "already_checked" : false}
	for entity in FIGHT_SCENE_PATH.focussed_entities:
		if entity["origin_entity"] == provoque_status["origin_entity"]:
			FIGHT_SCENE_PATH.focussed_entities.erase(entity)
	FIGHT_SCENE_PATH.focussed_entities.append(provoque_status)

func opponent_attack_logic():
	await main_body_part.liveBarNode.update_progress_bar(true_energy_capacity, true_energy_recuperation,actual_energy_capacity)
	selected_attack = FightResourceStats.SpecialActions.pick_random()
	var posible_characters : Array = []
	var selected_characters : Array = []
	for character in FIGHT_SCENE_PATH.combatientes:
		if character["type"] == "player" and character.able_to_fight:
			posible_characters.append(character["node"].get_node("BodyParts").get_child(0))
	match selected_attack.attack_target:
		selected_attack.attackTarget.can_target_all_enemies:
			for posible_character in posible_characters:
				selected_characters.append(posible_character)
		selected_attack.attackTarget.can_only_target_himself:
			pass
		selected_attack.attackTarget.can_only_target_enemies:
			if FIGHT_SCENE_PATH.focussed_entities.is_empty():
				selected_characters.append(posible_characters.pick_random())
			else:
				var player_in_foccused : bool = false
				for entity in FIGHT_SCENE_PATH.focussed_entities:

					if entity["BodyPart"].origin_entity.data["type"] == "player":
						selected_characters.append(entity["BodyPart"])
						player_in_foccused = true
						break

					if !player_in_foccused:
						selected_characters.append(posible_characters.pick_random())
	#print(posible_characters)
	basic_attack(selected_characters)
	var active_characters : Array = []
	for selected_character in selected_characters:
		active_characters.append(selected_character)
	active_characters.append(main_body_part)
	main_body_part.liveBarNode.show_energy_usage(actual_energy_capacity)
	actual_energy_capacity -= selected_attack.energy_consumtion
	main_body_part.liveBarNode.progress_bar_alterate(actual_energy_capacity, main_body_part.liveBarNode.energy_texture_process_bar)
	FIGHT_SCENE_PATH.movement_card.setup(selected_attack.attack_effect, selected_attack.attackEffect, selected_attack.movement_icon, active_characters, data["type"] )

func attack(damage_type, damage, Character_node : Node3D):
	Character_node.get_damage(damage_type, selected_attack.damage_multiplicator, damage)
	
func _activate_turn():
	selected_attack = null
	main_body_part.liveBarNode.update_progress_bar(true_energy_capacity, true_energy_recuperation,actual_energy_capacity)

func get_marker_position(Type : String) -> Vector3:
	match Type as String:
		"hit_position_1":
			return hit_position_1.global_position
		"hit_position_2":
			return hit_position_2.global_position
		"hit_position_3":
			return hit_position_2.global_position
	return Vector3.ZERO

func pick_random_character() -> Node3D:
	var characters : Array = []
	for combatiente in FIGHT_SCENE_PATH.combatientes:
		if combatiente["type"] == "player" and combatiente["able_to_fight"]:
			characters.append(combatiente["node"])
	return characters.pick_random().body_parts.pick_random()

# esto es temporal
func character_down():
	for body_part : Node3D in $BodyParts.get_children():
		body_part.animated_sprite_3D.visible = false
	FIGHT_SCENE_PATH.update_characters_in_fight(self)
	if !FIGHT_SCENE_PATH.focussed_entities.is_empty():
		for entity : Dictionary in FIGHT_SCENE_PATH.focussed_entities: 
			if entity["origin_entity"] == self:
				FIGHT_SCENE_PATH.focussed_entities.erase(entity)
