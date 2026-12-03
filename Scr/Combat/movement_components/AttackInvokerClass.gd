extends Node3D
class_name NodeInvokerClass

@export var max_invokable_limits_obj : int = 4
@export var speed : float = 1
@export var invokable_obj : PackedScene

var collision : Object
var origin_entity : Object

var attack_delay : float = 0.5
var attack_delay_speed : float = randf_range(0.8, 1.1)

var setup_is_ready = false
var objetive : Array

var inkoved_obj : int = 0
var freed_inkoved_obj : int
var successfull_inputs : int

var IN_GAME_MESSAGE : PackedScene = preload("res://Scr/UI/Components/in_game_message.tscn")

func setup(new_objetive : Array, new_origin_entity):
	max_invokable_limits_obj = new_origin_entity.selected_attack.max_invokables
	setup_is_ready = true
	objetive.append_array(new_objetive) 
	origin_entity = new_origin_entity

func invoke():
	attack_delay = 0
	inkoved_obj += 1

func check_if_all_invokable_freed():
	freed_inkoved_obj += 1
	if freed_inkoved_obj >= max_invokable_limits_obj:
		finish_attack()

func finish_attack():
	origin_entity.FIGHT_SCENE_PATH.turns()
	get_attack_status()
	queue_free()

func get_attack_status():
	var scene = IN_GAME_MESSAGE.instantiate()
	get_parent().add_child(scene)
	var input_success_rate = successfull_inputs / max_invokable_limits_obj * 100
	if input_success_rate >= 90:
		scene.setup("EXCELENTE!!", Color(0.0, 1.0, 0.886, 1.0))
		print("ataque ejecutado con exito")
	elif input_success_rate >= 50:
		scene.setup("Bien")
		print("ataque ejectutado Masomenos")
	else:
		scene.setup("Pesimo", Color(0.416, 0.416, 0.416, 1.0))
		print("ataque ejectutado pobremente")
