class_name Scout
extends Troop

const ID := "scout"

func _init() -> void:
	id = ID
	display_name = "Scout"
	cost = 1
	limit = 8
	max_hp = 1
	color = Color(0.46, 0.72, 0.4)
	can_buy = true
