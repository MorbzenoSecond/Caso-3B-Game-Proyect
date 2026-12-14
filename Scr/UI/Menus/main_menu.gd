extends Control

var entities : Array
var entities_names : Array[String]
var selected_node
var card_nodes : Array[Control]
var member_entities : Array = []

const CHARACTER_CARD_MENU = preload("res://Scr/UI/Components/character_card_menu.tscn")

func set_characters():
	entities = GameDataManager.data["Characters"].duplicate()
	for i : Dictionary in GameDataManager.data["Characters"]:
		var card = CHARACTER_CARD_MENU.instantiate()
		$CharactersCards/ScrollContainer/HBoxContainer.add_child(card)
		card.setup(self, str(i["name"]))
		card_nodes.append(card)
		entities_names.append(str(i["name"]))
		if i["party_status"] == "available":
			card.modulate = Color(0.41, 0.41, 0.41, 1.0)
		card.set_meta("data", i)
		i["node_in_menu"] = card

	for entity in entities:
		if entity["party_status"] == "leader":
			$Node2D.get_child(0).get_node("Button").button_down.connect(_on_button_pressed.bind($Node2D.get_child(0)))
			$Node2D.get_child(0).set_meta("is_leader", true)
			$Node2D.get_child(0).set_meta("data", entity)
			$Node2D.get_child(0).set_meta("number", 0)
			member_entities.append($Node2D.get_child(0).get_meta("data"))

	var i = 1
	for entity in entities:
		if entity["party_status"] == "member":
			$Node2D.get_child(i).get_node("Button").button_down.connect(_on_button_pressed.bind($Node2D.get_child(i)))
			$Node2D.get_child(i).set_meta("is_leader", false)
			$Node2D.get_child(i).set_meta("data", entity)
			$Node2D.get_child(i).set_meta("number", i)
			member_entities.append($Node2D.get_child(i).get_meta("data"))
			i += 1
	update_photos()

func update_photos():
	#member_entities = []
	for entity in entities:
		if entity["party_status"] != "available":
			
			member_entities.append(entity)
	var i = 0
	for entity : Node2D in $Node2D.get_children():
		if member_entities[i]["party_status"] != "available":
			entity.get_node("CharacterCard").play(member_entities[i]["name"])
			i += 1


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_down"):
		move_tween(0)
	if Input.is_action_just_pressed("ui_up"):
		move_tween(-649)

var tween : Tween

func move_tween(movement):
	if tween:
		if tween.is_running():
			tween.kill()
	
	tween = create_tween()
	
	tween.tween_property(self, "position", Vector2(0, movement), 0.5).set_ease(Tween.EASE_IN_OUT)

func select_character_to_change(node):
	if node == null or selected_node == null:
		return
	var incoming_data = node.get_meta("data") as Dictionary
	var outgoing_data = selected_node.get_meta("data")
	
	if incoming_data.get("party_status") == "member" or incoming_data.get("party_status") == "leader":
		return
	var previous_incoming_status: String = incoming_data.get("party_status", "available")
	
	if selected_node.get_meta("is_leader"):
		incoming_data["party_status"] = "leader"
	else:
		incoming_data["party_status"] = "member"
	outgoing_data["party_status"] = previous_incoming_status
	
	
	var menu_node : Node = outgoing_data.get("node_in_menu")
	menu_node.set_meta("data", outgoing_data.duplicate(true))
	selected_node.set_meta("data", incoming_data.duplicate(true))
	###
	#print("--------------------------------------------------------------------------------------------------------------------------")
	#print(node.get_meta("data"))
	#print(selected_node.get_meta("data"))
	#print("--------------------------------------------------------------------------------------------------------------------------")
	###
	selected_node.get_node("CharacterCard").play(str(node.get_meta("data")["name"]))
	update_character_cards_status()

	entities.set(outgoing_data["id"] -1, outgoing_data)
	entities.set(incoming_data["id"] -1, incoming_data)
	
	GameDataManager.data["Characters"] = entities
	GameDataManager.MAIN.update_characters()

func update_character_cards_status():
	for i in $CharactersCards/ScrollContainer/HBoxContainer.get_children():
		if i.get_meta("data")["party_status"] == "member":
			i.modulate = Color(1.0, 1.0, 1.0, 1.0)
		elif i.get_meta("data")["party_status"] == "leader":
			i.modulate = Color(0.516, 1.0, 0.948, 1.0)
		else:
			i.modulate = Color(0.41, 0.41, 0.41, 1.0)

func _on_button_pressed(node3D) -> void:
	
	selected_node = node3D
