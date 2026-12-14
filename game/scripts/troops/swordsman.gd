class_name Swordsman
extends Troop

const ID := "swordsman"

func _init() -> void:
	id = ID
	display_name = "Swordsman"
	cost = 3
	limit = 6
	max_hp = 2
	color = Color(0.78, 0.8, 0.84)
	can_buy = true
