class_name Knight
extends Troop

## A knight is not bought. Movement creates one when a cavalry troop dies.
const ID := "knight"

func _init() -> void:
	id = ID
	display_name = "Knight"
	cost = 0
	limit = 0
	max_hp = 1
	color = Color(0.55, 0.32, 0.2)
	can_buy = false
