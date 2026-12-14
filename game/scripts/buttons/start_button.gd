class_name StartButton
extends Button

signal start_pressed

func _ready() -> void:
	text = "Start game"
	pressed.connect(func() -> void: start_pressed.emit())

func refresh(placement: Placement) -> void:
	var waiting := placement.phase == Placement.Phase.WAITING
	disabled = not waiting
	text = "Start game" if waiting else "Game started"
