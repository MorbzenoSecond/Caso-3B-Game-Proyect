class_name ArmaguedonMovement
extends FightMovements

@export var ShootType : PackedScene 
@export var ShootSpeed: float = 2.0
@export var VisualEffect : Array[PackedScene]

var BUBBLES_INVOKER_SCENE : PackedScene = preload("res://Scr/Combat/movement_components/BubblesMovement.tscn")

func executed(effect, self_node : Node3D, target_node: Array): 
	GameDataManager.MAIN.camera.move_camera(Vector3(0,0.3,0), Vector3(deg_to_rad(4),deg_to_rad(0),deg_to_rad(0)), 5)

	var tween : Tween = self_node.create_tween()
	tween.tween_property(self_node, "global_position:y", self_node.global_position.y + 2, 4)
	var i : Node3D = BUBBLES_INVOKER_SCENE.instantiate()
	self_node.add_child(i)
	tween.tween_callback(i.setup.bind(target_node, self_node))
