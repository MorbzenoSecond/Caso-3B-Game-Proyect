extends Control

const TEXTURE_PROGRESS_BAR_SCENE = preload("res://Scr/UI/Components/texture_progress_bar.tscn")
var scale_array : Array = [Vector2(1,1), Vector2(-1,1), Vector2(1,-1),Vector2(-1,-1)]
var position_array : Array = [Vector2(-32,-32), Vector2(32,-32), Vector2(-32,32), Vector2(32,32)]

func _process(delta: float) -> void:
	global_position = get_global_mouse_position()

func set_entities_inputs_comants(entities_array : Array = []):
	#print(entities_array)
	clean_entities_inputs_comants()
	appear_tween()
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
				array_for_inputs.append(
					new_entry
				)
		index_number += 1
	
	var scale_array_copy = scale_array.duplicate()
	var position_array_copy = position_array.duplicate()
	for i : Dictionary in array_for_inputs:
		for key in i.keys():
			var input_button : TextureProgressBar = TEXTURE_PROGRESS_BAR_SCENE.instantiate()
			$ProgressBars.add_child(input_button)
			input_button.setup(scale_array_copy.pop_front(),  position_array_copy.pop_front(), i[key]["origin_node"], i[key]["input_origin"], i[key]["input_color"])

func clean_entities_inputs_comants():
	for node in $ProgressBars.get_children():
		node.queue_free()

func disappear_tween():
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.3)

func appear_tween():
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.3)
