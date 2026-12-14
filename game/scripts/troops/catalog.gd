class_name Catalog
extends Object

static func buyable() -> Array[Troop]:
	var troops: Array[Troop] = [
		Scout.new(),
		Swordsman.new(),
		Archer.new(),
		Cavalry.new(),
		Shieldsman.new(),
		Cannon.new(),
	]
	return troops

static func find(id: String) -> Troop:
	for troop in _everyone():
		if troop.id == id:
			return troop
	return null

static func _everyone() -> Array[Troop]:
	var troops: Array[Troop] = buyable()
	troops.append(Flag.new())
	troops.append(Engineer.new())
	troops.append(Knight.new())
	return troops
