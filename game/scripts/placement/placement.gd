class_name Placement
extends RefCounted

enum Player { WHITE, BLACK }
enum Phase { WAITING, FLAGS, DEPLOY, BATTLE }

var phase: Phase = Phase.WAITING
var turn: Player = Player.WHITE
var points := {Player.WHITE: 10, Player.BLACK: 10}
var supply := {}
var cells := {}
var selected := ""
var placing_engineer := false
var has_pending := false
var pending_cell := Vector2i(-1, -1)
var pending_troop_id := ""
var notice := ""

func _init() -> void:
	supply = {
		Player.WHITE: _fresh_supply(),
		Player.BLACK: _fresh_supply(),
	}

func start() -> bool:
	if phase != Phase.WAITING:
		return false
	phase = Phase.FLAGS
	turn = Player.WHITE
	notice = ""
	return true

func player_name(player: Player) -> String:
	return "White" if player == Player.WHITE else "Black"

func opponent(player: Player) -> Player:
	return Player.BLACK if player == Player.WHITE else Player.WHITE

func prompt() -> String:
	if notice != "":
		return notice
	var who := player_name(turn)
	if phase == Phase.WAITING:
		return "Press Start game. White places a flag first."
	if has_pending:
		var held := Catalog.find(pending_troop_id)
		return "Confirm the %s, or click that square again to pick it up." % held.display_name
	if phase == Phase.FLAGS:
		return "%s, place your flag in the back two rows." % who
	if phase == Phase.BATTLE:
		return "The opening is set. White moves first once the battle starts."
	if placing_engineer:
		return "%s, place the engineer who comes with that cannon." % who
	if selected == "":
		return "%s has %d points. Choose a troop, then a square in your back two rows." % [who, points[turn]]
	var troop := Catalog.find(selected)
	return "%s, place the %s. %d points left." % [who, troop.display_name, points[turn]]

func select(troop_id: String) -> bool:
	notice = ""
	if phase != Phase.DEPLOY or placing_engineer:
		return false
	if not can_buy(turn, troop_id):
		notice = "You can't buy that right now."
		return false
	_clear_pending()
	selected = troop_id
	return true

func clear_selection() -> void:
	if placing_engineer:
		return
	selected = ""

func forfeit_remaining() -> bool:
	notice = ""
	if phase != Phase.DEPLOY:
		return false
	if placing_engineer:
		notice = "Place the engineer first."
		return false
	if has_pending:
		notice = "Confirm the piece you placed first."
		return false
	points[turn] = 0
	selected = ""
	_hand_turn_along()
	return true

func stage(cell: Vector2i) -> bool:
	notice = ""
	if phase == Phase.WAITING:
		notice = "Press Start game first."
		return false
	if not BoardMetrics.in_bounds(cell):
		notice = "That square is off the board."
		return false
	if has_pending and cell == pending_cell:
		_clear_pending()
		return true
	if cells.has(cell):
		notice = "Something is already on that square."
		return false
	if phase == Phase.FLAGS:
		if not _is_back(turn, cell):
			notice = "The flag has to go in your back two rows."
			return false
		_hold(cell, Flag.ID)
		return true
	if phase != Phase.DEPLOY:
		notice = "The opening is already set."
		return false
	if not _is_back(turn, cell):
		notice = "That piece has to start in your back two rows."
		return false
	if placing_engineer:
		_hold(cell, Engineer.ID)
		return true
	if selected == "":
		notice = "Choose a troop first."
		return false
	if not can_buy(turn, selected):
		notice = "You can't buy that right now."
		selected = ""
		return false
	_hold(cell, selected)
	return true

func confirm() -> bool:
	notice = ""
	if not has_pending:
		notice = "Place a piece, then confirm it."
		return false
	var cell := pending_cell
	var troop_id := pending_troop_id
	_clear_pending()
	if phase == Phase.FLAGS:
		return _place_flag(cell)
	if troop_id == Engineer.ID:
		cells[cell] = _make(turn, Engineer.ID)
		placing_engineer = false
		_hand_turn_along()
		return true
	var troop := Catalog.find(troop_id)
	points[turn] -= troop.cost
	supply[turn][troop.id] -= 1
	cells[cell] = _make(turn, troop.id)
	selected = ""
	if troop.id == Cannon.ID:
		placing_engineer = true
		notice = "Place the engineer who comes with that cannon."
		return true
	_hand_turn_along()
	return true

func pending_piece() -> Dictionary:
	if not has_pending:
		return {}
	var piece := _make(turn, pending_troop_id)
	piece["pending"] = true
	piece["cell"] = pending_cell
	return piece

func _hold(cell: Vector2i, troop_id: String) -> void:
	pending_cell = cell
	pending_troop_id = troop_id
	has_pending = true

func _clear_pending() -> void:
	has_pending = false
	pending_cell = Vector2i(-1, -1)
	pending_troop_id = ""

func can_buy(player: Player, troop_id: String) -> bool:
	if phase != Phase.DEPLOY or placing_engineer:
		return false
	var troop := Catalog.find(troop_id)
	if troop == null or not troop.can_buy:
		return false
	if int(supply[player][troop.id]) <= 0:
		return false
	if int(points[player]) < troop.cost:
		return false
	var empty := _empty_back_count(player)
	if troop.id == Cannon.ID:
		return empty >= 2
	return empty >= 1

func can_place_something(player: Player) -> bool:
	if phase != Phase.DEPLOY:
		return false
	for troop in Catalog.buyable():
		if can_buy(player, troop.id):
			return true
	return false

func legal_cells() -> Array[Vector2i]:
	var open: Array[Vector2i] = []
	if phase != Phase.FLAGS and phase != Phase.DEPLOY:
		return open
	if phase == Phase.DEPLOY and selected == "" and not placing_engineer:
		return open
	if phase == Phase.DEPLOY and selected == Cannon.ID and _empty_back_count(turn) < 2:
		return open
	for cell in _back_cells(turn):
		if not cells.has(cell):
			open.append(cell)
	return open

func _place_flag(cell: Vector2i) -> bool:
	if not _is_back(turn, cell):
		notice = "The flag has to go in your back two rows."
		return false
	cells[cell] = _make(turn, Flag.ID)
	if turn == Player.WHITE:
		turn = Player.BLACK
	else:
		phase = Phase.DEPLOY
		turn = Player.WHITE
		points = {Player.WHITE: 10, Player.BLACK: 10}
	return true

func _hand_turn_along() -> void:
	var me := turn
	var other := opponent(me)
	if can_place_something(other):
		turn = other
		selected = ""
		return
	points[other] = 0
	if can_place_something(me):
		selected = ""
		return
	points[me] = 0
	selected = ""
	placing_engineer = false
	phase = Phase.BATTLE
	turn = Player.WHITE
	notice = "The opening is set. White moves first once the battle starts."

func _is_back(player: Player, cell: Vector2i) -> bool:
	if player == Player.WHITE:
		return cell.y == 0 or cell.y == 1
	return cell.y == 7 or cell.y == 8

func _back_cells(player: Player) -> Array[Vector2i]:
	var rows: Array[int] = [0, 1]
	if player == Player.BLACK:
		rows = [7, 8]
	var found: Array[Vector2i] = []
	for y in rows:
		for x in BoardMetrics.SIZE:
			found.append(Vector2i(x, y))
	return found

func _empty_back_count(player: Player) -> int:
	var count := 0
	for cell in _back_cells(player):
		if not cells.has(cell):
			count += 1
	return count

func _fresh_supply() -> Dictionary:
	var fresh := {}
	for troop in Catalog.buyable():
		fresh[troop.id] = troop.limit
	return fresh

func _make(player: Player, troop_id: String) -> Dictionary:
	var troop := Catalog.find(troop_id)
	var facing := 1 if player == Player.WHITE else -1
	return {
		"player": player,
		"troop_id": troop_id,
		"hp": troop.max_hp,
		"facing": facing,
	}
