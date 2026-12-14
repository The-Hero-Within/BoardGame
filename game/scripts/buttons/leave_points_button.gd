class_name LeavePointsButton
extends Button

signal leave_pressed

func _ready() -> void:
	text = "Leave the rest of these points unspent"
	pressed.connect(func() -> void: leave_pressed.emit())

func refresh(placement: Placement) -> void:
	disabled = placement.phase != Placement.Phase.DEPLOY or placement.placing_engineer
