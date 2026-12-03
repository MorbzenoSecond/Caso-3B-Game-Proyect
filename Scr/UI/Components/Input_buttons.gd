extends Control

@onready var button : Sprite2D = $Node2D/front
@onready var backGround : Sprite2D = $Node2D/background
@onready var actions : Node2D = $Node2D/Node2D
var input_commmand : String = ""
var origin_node = null

func setup(type_action : String = "Defend", new_origin_node : Node3D = null, new_input_command : String = "", new_color_scheme : Color = Color(1.0, 1.0, 1.0, 1.0)):
	if type_action == "Attack":
		$Node2D/Node2D/actionTypeIcon.region_rect = Rect2(7,0,7,10)
	origin_node = new_origin_node
	input_commmand = new_input_command
	$Node2D/Node2D/Letter.play(new_input_command)
	button.modulate = new_color_scheme

func _process(delta: float) -> void:
	if origin_node:
		if InputMap.has_action(input_commmand):
			if Input.is_action_just_pressed(input_commmand):
				origin_node.activate_input()
	if InputMap.has_action(input_commmand):
		if Input.is_action_pressed(input_commmand):
			input_pressed(Rect2(0.0, 16.0, 16.0, 16.0), Rect2(16.0, 16.0, 16.0, 16.0), Vector2(0,3), Color("8d8d8d"))
		else:
			input_pressed()

func input_pressed(rect1 : Rect2 = Rect2(0.0, 0.0, 16.0, 16.0), rect2 : Rect2 = Rect2(16.0, 0.0, 16.0, 16.0), new_position : Vector2 = Vector2.ZERO, new_modulate : Color = Color("ffffff")):
	modulate = new_modulate
	actions.position = new_position
	button.region_rect = rect1
	backGround.region_rect = rect2
