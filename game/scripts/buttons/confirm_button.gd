class_name ConfirmButton
extends Button

signal confirm_pressed

func _ready() -> void:
	text = "Confirm"
	pressed.connect(func() -> void: confirm_pressed.emit())

func refresh(placement: Placement) -> void:
	disabled = not placement.has_pending
