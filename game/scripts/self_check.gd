extends SceneTree

func _init() -> void:
	var center: Vector3 = BoardMetrics.center(Vector2i(0, 0))
	if not is_equal_approx(center.x, 1.125) or not is_equal_approx(center.z, -1.125):
		push_error("Square a1 is not on the model grid: %s" % center)
		quit(1)
		return
	if BoardMetrics.cell_at(center) != Vector2i(0, 0):
		push_error("Picking did not round-trip a1")
		quit(1)
		return
	if BoardMetrics.cell_at(BoardMetrics.center(Vector2i(8, 8))) != Vector2i(8, 8):
		push_error("Picking did not round-trip i9")
		quit(1)
		return

	var opening := Match.new()
	if opening.try_cell(Vector2i(0, 2)):
		push_error("Flag accepted outside the back two rows")
		quit(1)
		return
	if not opening.try_cell(Vector2i(4, 0)):
		push_error("White flag was rejected")
		quit(1)
		return
	if opening.turn != Match.Player.BLACK:
		push_error("Black did not receive the next flag placement")
		quit(1)
		return
	if not opening.try_cell(Vector2i(4, 8)):
		push_error("Black flag was rejected")
		quit(1)
		return
	if opening.phase != Match.Phase.DEPLOY or opening.points[Match.Player.WHITE] != 10:
		push_error("Deploy did not start with 10 points")
		quit(1)
		return

	opening.select(Match.Kind.SCOUT)
	if opening.try_cell(Vector2i(4, 8)):
		push_error("White placed a piece on Black's flag")
		quit(1)
		return
	if not opening.try_cell(Vector2i(0, 0)):
		push_error("White scout was rejected")
		quit(1)
		return
	if opening.points[Match.Player.WHITE] != 9 or opening.turn != Match.Player.BLACK:
		push_error("Scout purchase did not spend a point and pass the turn")
		quit(1)
		return
	opening.select(Match.Kind.SCOUT)
	if opening.try_cell(Vector2i(1, 0)):
		push_error("Black placed in White's rows")
		quit(1)
		return

	var cannon_match := Match.new()
	cannon_match.try_cell(Vector2i(0, 0))
	cannon_match.try_cell(Vector2i(0, 8))
	cannon_match.select(Match.Kind.CANNON)
	if not cannon_match.try_cell(Vector2i(2, 0)):
		push_error("Cannon purchase was rejected")
		quit(1)
		return
	if not cannon_match.placing_engineer or cannon_match.turn != Match.Player.WHITE:
		push_error("Engineer placement did not stay with the buyer")
		quit(1)
		return
	if cannon_match.points[Match.Player.WHITE] != 1:
		push_error("Cannon did not cost 9")
		quit(1)
		return
	if not cannon_match.try_cell(Vector2i(3, 1)):
		push_error("Engineer was rejected")
		quit(1)
		return
	if cannon_match.cells[Vector2i(3, 1)]["kind"] != Match.Kind.ENGINEER:
		push_error("Engineer was not stored")
		quit(1)
		return

	var board = load("res://assets/chessboard.glb")
	if board == null:
		push_error("chessboard.glb did not import")
		quit(1)
		return

	print("SELF_CHECK_OK")
	quit(0)
