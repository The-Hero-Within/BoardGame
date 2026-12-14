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
	if BoardMetrics.rank_label_position(0).x <= BoardMetrics.max_x():
		push_error("Rank labels are still on the board")
		quit(1)
		return

	var opening := Placement.new()
	if opening.stage(Vector2i(4, 0)):
		push_error("Placement was accepted before Start game")
		quit(1)
		return
	if not opening.start():
		push_error("Start game failed")
		quit(1)
		return
	if opening.stage(Vector2i(0, 2)):
		push_error("Flag was staged outside the back two rows")
		quit(1)
		return
	if not opening.stage(Vector2i(4, 0)) or not opening.has_pending:
		push_error("White flag was not staged")
		quit(1)
		return
	if opening.turn != Placement.Player.WHITE or opening.cells.has(Vector2i(4, 0)):
		push_error("A staged flag became official before Confirm")
		quit(1)
		return
	if not opening.confirm() or opening.turn != Placement.Player.BLACK:
		push_error("Confirm did not give the turn to Black")
		quit(1)
		return
	if not opening.stage(Vector2i(4, 8)) or not opening.confirm():
		push_error("Black flag confirm failed")
		quit(1)
		return
	if opening.phase != Placement.Phase.DEPLOY or opening.turn != Placement.Player.WHITE:
		push_error("Deploy did not return the view to White")
		quit(1)
		return

	opening.select(Scout.ID)
	if not opening.stage(Vector2i(0, 0)):
		push_error("White scout was not staged")
		quit(1)
		return
	if opening.points[Placement.Player.WHITE] != 10:
		push_error("Staging a scout spent a point")
		quit(1)
		return
	if not opening.confirm() or opening.points[Placement.Player.WHITE] != 9:
		push_error("Confirm did not spend the scout's point")
		quit(1)
		return
	if opening.turn != Placement.Player.BLACK:
		push_error("Confirm did not turn the board to Black")
		quit(1)
		return

	var cannon_match := Placement.new()
	cannon_match.start()
	cannon_match.stage(Vector2i(0, 0))
	cannon_match.confirm()
	cannon_match.stage(Vector2i(0, 8))
	cannon_match.confirm()
	cannon_match.select(Cannon.ID)
	if not cannon_match.stage(Vector2i(2, 0)) or not cannon_match.confirm():
		push_error("Cannon confirm failed")
		quit(1)
		return
	if not cannon_match.placing_engineer or cannon_match.turn != Placement.Player.WHITE:
		push_error("The board turned away before the engineer was confirmed")
		quit(1)
		return
	if cannon_match.points[Placement.Player.WHITE] != 1:
		push_error("Cannon did not cost 9")
		quit(1)
		return
	if not cannon_match.stage(Vector2i(3, 1)) or not cannon_match.confirm():
		push_error("Engineer confirm failed")
		quit(1)
		return
	if cannon_match.cells[Vector2i(3, 1)]["troop_id"] != Engineer.ID:
		push_error("Engineer was not stored")
		quit(1)
		return
	if cannon_match.turn != Placement.Player.BLACK:
		push_error("The board did not turn to Black after the engineer was confirmed")
		quit(1)
		return

	print("SELF_CHECK_OK")
	quit(0)
