extends Control

const KIND_COLOR := {
	Match.Kind.FLAG: Color(0.86, 0.62, 0.16),
	Match.Kind.SCOUT: Color(0.46, 0.72, 0.4),
	Match.Kind.SWORDSMAN: Color(0.78, 0.8, 0.84),
	Match.Kind.ARCHER: Color(0.38, 0.58, 0.86),
	Match.Kind.CAVALRY: Color(0.72, 0.42, 0.26),
	Match.Kind.SHIELDSMAN: Color(0.62, 0.66, 0.74),
	Match.Kind.CANNON: Color(0.32, 0.33, 0.36),
	Match.Kind.ENGINEER: Color(0.86, 0.5, 0.22),
}
const FILES := ["a", "b", "c", "d", "e", "f", "g", "h", "i"]

var opening := Match.new()
var seat := Match.Player.WHITE
var board_host: SubViewportContainer
var viewport: SubViewport
var camera: Camera3D
var piece_root: Node3D
var highlight_root: Node3D
var hover_mark: MeshInstance3D
var status_label: Label
var points_label: Label
var troop_buttons := {}
var done_button: Button
var button_group := ButtonGroup.new()

func _ready() -> void:
	_build_layout()
	_build_world()
	refresh()

func _build_layout() -> void:
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 0)
	add_child(row)

	board_host = SubViewportContainer.new()
	board_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_host.stretch = true
	board_host.mouse_filter = Control.MOUSE_FILTER_STOP
	board_host.gui_input.connect(_on_board_input)
	row.add_child(board_host)

	viewport = SubViewport.new()
	viewport.handle_input_locally = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.size = Vector2i(1080, 900)
	board_host.add_child(viewport)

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

	var subtitle := Label.new()
	subtitle.text = "Opening on a 9×9 board"
	subtitle.modulate = Color(0.75, 0.75, 0.78)
	column.add_child(subtitle)

	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size = Vector2(0, 78)
	column.add_child(status_label)

	points_label = Label.new()
	points_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(points_label)

	var troops := Label.new()
	troops.text = "Troops"
	troops.add_theme_font_size_override("font_size", 18)
	column.add_child(troops)

	for kind in Match.COSTS:
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = button_group
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_troop.bind(kind))
		column.add_child(button)
		troop_buttons[kind] = button

	done_button = Button.new()
	done_button.text = "Leave the rest of these points unspent"
	done_button.pressed.connect(_on_done)
	column.add_child(done_button)

	var seat_button := Button.new()
	seat_button.text = "Look from the other side"
	seat_button.pressed.connect(_on_swap_seat)
	column.add_child(seat_button)

	var note := Label.new()
	note.text = "White's back rows are ranks 1 and 2, nearest you when you sit on White's side. Black's are ranks 8 and 9."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.modulate = Color(0.7, 0.7, 0.74)
	column.add_child(note)

func _build_world() -> void:
	var world := Node3D.new()
	viewport.add_child(world)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.17, 0.18, 0.21)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.7, 0.66)
	environment.ambient_light_energy = 0.55
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	world.add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -36, 0)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	world.add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 140, 0)
	fill.light_energy = 0.35
	world.add_child(fill)

	camera = Camera3D.new()
	camera.current = true
	camera.fov = 38
	world.add_child(camera)

	var board = load("res://assets/chessboard.glb").instantiate()
	world.add_child(board)

	highlight_root = Node3D.new()
	world.add_child(highlight_root)
	var highlight_mesh := PlaneMesh.new()
	highlight_mesh.size = Vector2(BoardMetrics.SQUARE * 0.92, BoardMetrics.SQUARE * 0.92)
	var highlight_material := StandardMaterial3D.new()
	highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	highlight_material.albedo_color = Color(0.35, 0.78, 0.42, 0.42)
	for cell in _all_cells():
		var mark := MeshInstance3D.new()
		mark.mesh = highlight_mesh
		mark.material_override = highlight_material
		mark.position = BoardMetrics.center(cell) + Vector3(0, 0.004, 0)
		mark.visible = false
		highlight_root.add_child(mark)
		mark.set_meta("cell", cell)

	hover_mark = MeshInstance3D.new()
	var hover_mesh := PlaneMesh.new()
	hover_mesh.size = Vector2(BoardMetrics.SQUARE * 0.96, BoardMetrics.SQUARE * 0.96)
	var hover_material := StandardMaterial3D.new()
	hover_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hover_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hover_material.albedo_color = Color(0.95, 0.78, 0.28, 0.55)
	hover_mark.mesh = hover_mesh
	hover_mark.material_override = hover_material
	hover_mark.visible = false
	world.add_child(hover_mark)

	piece_root = Node3D.new()
	world.add_child(piece_root)
	_add_coordinates(world)
	_place_camera()

func _add_coordinates(world: Node3D) -> void:
	for x in BoardMetrics.SIZE:
		var file_label := Label3D.new()
		file_label.text = FILES[x]
		file_label.font_size = 64
		file_label.pixel_size = 0.0011
		file_label.modulate = Color(0.85, 0.84, 0.8)
		file_label.position = BoardMetrics.center(Vector2i(x, 0)) + Vector3(0, 0.02, -0.22)
		file_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		world.add_child(file_label)
	for y in BoardMetrics.SIZE:
		var rank_label := Label3D.new()
		rank_label.text = str(y + 1)
		rank_label.font_size = 64
		rank_label.pixel_size = 0.0011
		rank_label.modulate = Color(0.85, 0.84, 0.8)
		rank_label.position = BoardMetrics.center(Vector2i(0, y)) + Vector3(-0.24, 0.02, 0)
		rank_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		world.add_child(rank_label)

func _all_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in BoardMetrics.SIZE:
		for x in BoardMetrics.SIZE:
			cells.append(Vector2i(x, y))
	return cells

func _on_board_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_move_hover(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _cell_under(event.position)
		if BoardMetrics.in_bounds(cell):
			opening.try_cell(cell)
			refresh()

func _viewport_point(local_position: Vector2) -> Vector2:
	if board_host.size.x < 2.0 or board_host.size.y < 2.0:
		return local_position
	return local_position * Vector2(viewport.size) / board_host.size

func _cell_under(screen_position: Vector2) -> Vector2i:
	var point := _viewport_point(screen_position)
	var origin := camera.project_ray_origin(point)
	var direction := camera.project_ray_normal(point)
	if absf(direction.y) < 0.0001:
		return Vector2i(-1, -1)
	var distance := (BoardMetrics.SURFACE_Y - origin.y) / direction.y
	if distance < 0.0:
		return Vector2i(-1, -1)
	return BoardMetrics.cell_at(origin + direction * distance)

func _move_hover(screen_position: Vector2) -> void:
	var cell := _cell_under(screen_position)
	var legal := false
	for candidate in opening.legal_cells():
		if candidate == cell:
			legal = true
			break
	if legal:
		hover_mark.position = BoardMetrics.center(cell) + Vector3(0, 0.012, 0)
		hover_mark.visible = true
	else:
		hover_mark.visible = false

func _on_troop(kind: int) -> void:
	var button: Button = troop_buttons[kind]
	if button.button_pressed:
		opening.select(kind)
	else:
		opening.clear_selection()
	refresh()

func _on_done() -> void:
	opening.forfeit_remaining()
	refresh()

func _on_swap_seat() -> void:
	seat = opening.opponent(seat)
	_place_camera()

func _place_camera() -> void:
	var look := BoardMetrics.board_center() + Vector3(0, 0.02, 0)
	var side := -1.0 if seat == Match.Player.WHITE else 1.0
	camera.position = look + Vector3(0.0, 4.35, side * 4.15)
	camera.look_at(look, Vector3.UP)

func refresh() -> void:
	status_label.text = opening.prompt()
	points_label.text = "White %d    Black %d" % [opening.points[Match.Player.WHITE], opening.points[Match.Player.BLACK]]
	var deploying := opening.phase == Match.Phase.DEPLOY
	for kind in troop_buttons:
		var button: Button = troop_buttons[kind]
		var left: int = opening.supply[opening.turn][kind]
		button.text = "%s    %d pt    %d left" % [Match.NAMES[kind], Match.COSTS[kind], left]
		button.disabled = not deploying or opening.placing_engineer or not opening.can_buy(opening.turn, kind)
		button.set_pressed_no_signal(opening.selected == kind)
	done_button.disabled = not deploying or opening.placing_engineer
	_refresh_highlights()
	_refresh_pieces()

func _refresh_highlights() -> void:
	var legal := {}
	for cell in opening.legal_cells():
		legal[cell] = true
	for mark in highlight_root.get_children():
		mark.visible = legal.has(mark.get_meta("cell"))

func _refresh_pieces() -> void:
	for child in piece_root.get_children():
		child.queue_free()
	for cell in opening.cells:
		piece_root.add_child(_make_piece(cell, opening.cells[cell]))

func _make_piece(cell: Vector2i, piece: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.position = BoardMetrics.center(cell)
	var kind: int = piece["kind"]
	var player: int = piece["player"]
	var mesh_instance := MeshInstance3D.new()
	var color: Color = KIND_COLOR[kind]
	if player == Match.Player.WHITE:
		color = color.lerp(Color(0.96, 0.94, 0.9), 0.28)
	else:
		color = color.lerp(Color(0.05, 0.05, 0.07), 0.62)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	if kind == Match.Kind.FLAG:
		var pole := CylinderMesh.new()
		pole.top_radius = 0.012
		pole.bottom_radius = 0.012
		pole.height = 0.22
		mesh_instance.mesh = pole
		mesh_instance.position.y = 0.11
	elif kind == Match.Kind.CANNON:
		var barrel := BoxMesh.new()
		barrel.size = Vector3(0.11, 0.07, 0.16)
		mesh_instance.mesh = barrel
		mesh_instance.position.y = 0.06
	else:
		var body := CylinderMesh.new()
		body.top_radius = 0.055
		body.bottom_radius = 0.065
		body.height = 0.1 if kind != Match.Kind.CAVALRY else 0.14
		mesh_instance.mesh = body
		mesh_instance.position.y = body.height * 0.5
	mesh_instance.material_override = material
	root.add_child(mesh_instance)

	var label := Label3D.new()
	label.text = Match.NAMES[kind]
	label.font_size = 42
	label.pixel_size = 0.00115
	label.position = Vector3(0, 0.2, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 8
	label.modulate = Color(0.96, 0.95, 0.92) if player == Match.Player.BLACK else Color(0.12, 0.1, 0.08)
	label.outline_modulate = Color(0, 0, 0, 0.8)
	root.add_child(label)
	return root
