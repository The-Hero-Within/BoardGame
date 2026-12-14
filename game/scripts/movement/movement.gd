class_name Movement
extends RefCounted

## Battle movement lives in this file. The opening does not call it yet.
## Most troops move one square. Cavalry moves two in a straight line.
## A troop cannot move, turn, or attack on the turn it was bought.
## Nothing moves after that troop attacks.

func destinations(_piece: Dictionary, _from: Vector2i) -> Array[Vector2i]:
	return []
