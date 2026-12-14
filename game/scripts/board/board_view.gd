class_name BoardView
extends Node

signal square_pressed(cell: Vector2i)

const FILES := ["a", "b", "c", "d", "e", "f", "g", "h", "i"]

var host: SubViewportContainer
var viewport: SubViewport
var camera: Camera3D
var piece_root: Node3D
var highlight_root: Node3D
var hover_mark: MeshInstance3D
var seat := Placement.Player.WHITE

func build() -> SubViewportContainer:
	host = SubViewportContainer.new()
	host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.stretch = true
	host.mouse_filter = Control.MOUSE_FILTER_STOP
	host.gui_input.connect(_on_gui_input)

	viewport = SubViewport.new()
	viewport.handle_input_locally = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.size = Vector2i(1080, 900)
	host.add_child(viewport)

	var world := Node3D.new()
	viewport.add_child(world)
	_add_lights(world)
	_add_camera(world)
	world.add_child(load("res://assets/chessboard.glb").instantiate())
	_add_highlights(world)
	_add_hover(world)
	piece_root = Node3D.new()
	world.add_child(piece_root)
	_add_coordinates(world)
	look_from(seat)
	return host

func look_from(player: Placement.Player) -> void:
	seat = player
	var look := BoardMetrics.board_center() + Vector3(0, 0.02, 0)
	var side := -1.0 if player == Placement.Player.WHITE else 1.0
	var position := look + Vector3(0.0, 4.35, side * 4.15)
	camera.look_at_from_position(position, look, Vector3.UP)

func show_legal(cells: Array[Vector2i]) -> void:
	var legal := {}
	for cell in cells:
		legal[cell] = true
	for mark in highlight_root.get_children():
		mark.visible = legal.has(mark.get_meta("cell"))

func show_pieces(cells: Dictionary, pending: Dictionary = {}) -> void:
	for child in piece_root.get_children():
		child.queue_free()
	for cell in cells:
		piece_root.add_child(_make_piece(cell, cells[cell]))
	if not pending.is_empty():
		piece_root.add_child(_make_piece(pending["cell"], pending))

func _add_lights(world: Node3D) -> void:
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

func _add_camera(world: Node3D) -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 38
	world.add_child(camera)

func _add_highlights(world: Node3D) -> void:
	highlight_root = Node3D.new()
	world.add_child(highlight_root)
	var highlight_mesh := PlaneMesh.new()
	highlight_mesh.size = Vector2(BoardMetrics.SQUARE * 0.92, BoardMetrics.SQUARE * 0.92)
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.35, 0.78, 0.42, 0.42)
	for y in BoardMetrics.SIZE:
		for x in BoardMetrics.SIZE:
			var cell := Vector2i(x, y)
			var mark := MeshInstance3D.new()
			mark.mesh = highlight_mesh
			mark.material_override = material
			mark.position = BoardMetrics.center(cell) + Vector3(0, 0.004, 0)
			mark.visible = false
			mark.set_meta("cell", cell)
			highlight_root.add_child(mark)

func _add_hover(world: Node3D) -> void:
	hover_mark = MeshInstance3D.new()
	var hover_mesh := PlaneMesh.new()
	hover_mesh.size = Vector2(BoardMetrics.SQUARE * 0.96, BoardMetrics.SQUARE * 0.96)
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.95, 0.78, 0.28, 0.55)
	hover_mark.mesh = hover_mesh
	hover_mark.material_override = material
	hover_mark.visible = false
	world.add_child(hover_mark)

func _add_coordinates(world: Node3D) -> void:
	for x in BoardMetrics.SIZE:
		var file_label := _make_label(FILES[x])
		file_label.position = BoardMetrics.file_label_position(x)
		world.add_child(file_label)
	for y in BoardMetrics.SIZE:
		var rank_label := _make_label(str(y + 1))
		rank_label.position = BoardMetrics.rank_label_position(y)
		world.add_child(rank_label)

func _make_label(text: String) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.pixel_size = 0.0011
	label.modulate = Color(0.85, 0.84, 0.8)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 6
	label.outline_modulate = Color(0, 0, 0, 0.65)
	return label

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_move_hover(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _cell_under(event.position)
		if BoardMetrics.in_bounds(cell):
			square_pressed.emit(cell)

func _move_hover(screen_position: Vector2) -> void:
	var cell := _cell_under(screen_position)
	var legal := false
	for mark in highlight_root.get_children():
		if mark.visible and mark.get_meta("cell") == cell:
			legal = true
			break
	if legal:
		hover_mark.position = BoardMetrics.center(cell) + Vector3(0, 0.012, 0)
		hover_mark.visible = true
	else:
		hover_mark.visible = false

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

func _viewport_point(local_position: Vector2) -> Vector2:
	if host.size.x < 2.0 or host.size.y < 2.0:
		return local_position
	return local_position * Vector2(viewport.size) / host.size

func _make_piece(cell: Vector2i, piece: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.position = BoardMetrics.center(cell)
	var troop := Catalog.find(piece["troop_id"])
	var player: int = piece["player"]
	var color := troop.color
	if player == Placement.Player.WHITE:
		color = color.lerp(Color(0.96, 0.94, 0.9), 0.28)
	else:
		color = color.lerp(Color(0.05, 0.05, 0.07), 0.62)
	var mesh_instance := troop.build_body()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	if piece.get("pending", false):
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color.a = 0.45
	mesh_instance.material_override = material
	root.add_child(mesh_instance)

	var label := Label3D.new()
	label.text = troop.display_name
	label.font_size = 42
	label.pixel_size = 0.00115
	label.position = Vector3(0, 0.2, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 8
	label.modulate = Color(0.96, 0.95, 0.92) if player == Placement.Player.BLACK else Color(0.12, 0.1, 0.08)
	label.outline_modulate = Color(0, 0, 0, 0.8)
	root.add_child(label)
	return root
