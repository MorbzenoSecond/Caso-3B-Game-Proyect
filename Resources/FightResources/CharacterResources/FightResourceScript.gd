extends Resource
class_name FightMovementsResource

@export var SpecialActions : Array[FightMovements]

@export var actions_positions : Vector3 = Vector3.ZERO
@export_group("base_stats")
@export var base_speed : float
@export var base_energy : float
@export var base_natural_recuperation : float
@export var base_damage : float

@export_group("base_stats")
@export var BodyParts : Array[BodyPart]

@export_group("Inputs (temporal)")
@export var input : String = ""
@export var input_color : Color = Color(1.0, 1.0, 1.0, 1.0)
