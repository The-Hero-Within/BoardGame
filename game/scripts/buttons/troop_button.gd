class_name TroopButton
extends Button

## Shared behavior for a troop's buy button. Each troop's button file only names its troop.
signal chosen(troop_id: String, pressed_on: bool)

var troop_id := ""

func bind_troop(id: String) -> void:
	troop_id = id
	toggle_mode = true
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	toggled.connect(_on_toggled)

func refresh(placement: Placement) -> void:
	var troop := Catalog.find(troop_id)
	var left: int = placement.supply[placement.turn][troop_id]
	text = "%s    %d pt    %d left" % [troop.display_name, troop.cost, left]
	disabled = not placement.can_buy(placement.turn, troop_id)
	set_pressed_no_signal(placement.selected == troop_id)

func _on_toggled(pressed_on: bool) -> void:
	chosen.emit(troop_id, pressed_on)
