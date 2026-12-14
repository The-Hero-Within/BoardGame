class_name OtherSideButton
extends Button

signal look_requested

func _ready() -> void:
	text = "Look from the other side"
	pressed.connect(func() -> void: look_requested.emit())
