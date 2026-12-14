class_name Archer
extends Troop

const ID := "archer"

func _init() -> void:
	id = ID
	display_name = "Archer"
	cost = 5
	limit = 4
	max_hp = 1
	color = Color(0.38, 0.58, 0.86)
	can_buy = true
