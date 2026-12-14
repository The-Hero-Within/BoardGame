extends Control

## Godot runs this file. The scene is res://scenes/main.tscn.
## Press Start game. Place a piece, then Confirm. The board turns only after Confirm, and only when it is the other player's turn.

var placement := Placement.new()
var board := BoardView.new()
var turn_label := TurnLabel.new()
var status_label: Label
var points_label: Label
var start_button := StartButton.new()
var confirm_button := ConfirmButton.new()
var troop_buttons: Array[TroopButton] = []
var leave_button := LeavePointsButton.new()
var other_side_button := OtherSideButton.new()
var button_group := ButtonGroup.new()

func _ready() -> void:
	_build_layout()
	board.square_pressed.connect(_on_square)
	start_button.start_pressed.connect(_on_start)
	confirm_button.confirm_pressed.connect(_on_confirm)
	leave_button.leave_pressed.connect(_on_leave)
	other_side_button.look_requested.connect(_on_look_other_side)
	for troop_button in troop_buttons:
		troop_button.chosen.connect(_on_troop)
	refresh()

func _build_layout() -> void:
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 0)
	add_child(row)
	row.add_child(board.build())

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 0)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.11, 0.12, 0.14)
	panel_style.content_margin_left = 22
	panel_style.content_margin_right = 22
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", panel_style)
	row.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	var title := Label.new()
	title.text = "100 Dawns Dynasty"
	title.add_theme_font_size_override("font_size", 26)
	column.add_child(title)
	column.add_child(turn_label)

	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size = Vector2(0, 78)
	column.add_child(status_label)

	points_label = Label.new()
	column.add_child(points_label)

	column.add_child(start_button)
	column.add_child(confirm_button)

	var troops := Label.new()
	troops.text = "Troops"
	troops.add_theme_font_size_override("font_size", 18)
	column.add_child(troops)

	troop_buttons = [
		ScoutButton.new(),
		SwordsmanButton.new(),
		ArcherButton.new(),
		CavalryButton.new(),
		ShieldsmanButton.new(),
		CannonButton.new(),
	]
	for troop_button in troop_buttons:
		troop_button.button_group = button_group
		column.add_child(troop_button)

	column.add_child(leave_button)
	column.add_child(other_side_button)

	var note := Label.new()
	note.text = "Confirm locks the piece in. The board then turns to face the other player."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.modulate = Color(0.7, 0.7, 0.74)
	column.add_child(note)

func _on_start() -> void:
	if placement.start():
		board.look_from(placement.turn)
	refresh()

func _on_square(cell: Vector2i) -> void:
	placement.stage(cell)
	refresh()

func _on_confirm() -> void:
	var before: int = placement.turn
	if placement.confirm() and placement.turn != before:
		board.look_from(placement.turn)
	refresh()

func _on_troop(troop_id: String, pressed_on: bool) -> void:
	if pressed_on:
		placement.select(troop_id)
	else:
		placement.clear_selection()
	refresh()

func _on_leave() -> void:
	if placement.forfeit_remaining():
		board.look_from(placement.turn)
	refresh()

func _on_look_other_side() -> void:
	var other := placement.opponent(board.seat)
	board.look_from(other)

func refresh() -> void:
	status_label.text = placement.prompt()
	points_label.text = "White %d    Black %d" % [
		placement.points[Placement.Player.WHITE],
		placement.points[Placement.Player.BLACK],
	]
	turn_label.refresh(placement)
	start_button.refresh(placement)
	confirm_button.refresh(placement)
	for troop_button in troop_buttons:
		troop_button.refresh(placement)
	leave_button.refresh(placement)
	board.show_legal(placement.legal_cells())
	board.show_pieces(placement.cells, placement.pending_piece())
