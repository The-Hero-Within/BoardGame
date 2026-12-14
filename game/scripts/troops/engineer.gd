class_name Engineer
extends Troop

const ID := "engineer"

func _init() -> void:
	id = ID
	display_name = "Engineer"
	cost = 0
	limit = 0
	max_hp = 1
	color = Color(0.86, 0.5, 0.22)
	can_buy = false
