class_name Shieldsman
extends Troop

const ID := "shieldsman"

func _init() -> void:
	id = ID
	display_name = "Shieldsman"
	cost = 6
	limit = 4
	max_hp = 1
	color = Color(0.62, 0.66, 0.74)
	can_buy = true
