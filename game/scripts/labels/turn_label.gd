class_name TurnLabel
extends Label

func _ready() -> void:
	add_theme_font_size_override("font_size", 22)

func refresh(placement: Placement) -> void:
	if placement.turn == Placement.Player.WHITE:
		text = "White's turn"
	else:
		text = "Black's turn"
