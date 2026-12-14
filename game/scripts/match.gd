class_name Match
extends RefCounted

enum Player { WHITE, BLACK }
enum Phase { FLAGS, DEPLOY, BATTLE }
enum Kind {
	FLAG,
	SCOUT,
	SWORDSMAN,
	ARCHER,
	CAVALRY,
	SHIELDSMAN,
	CANNON,
	ENGINEER,
}

const COSTS := {
	Kind.SCOUT: 1,
	Kind.SWORDSMAN: 3,
	Kind.ARCHER: 5,
	Kind.CAVALRY: 6,
	Kind.SHIELDSMAN: 6,
	Kind.CANNON: 9,
}
const LIMITS := {
	Kind.SCOUT: 8,
	Kind.SWORDSMAN: 6,
	Kind.ARCHER: 4,
	Kind.CAVALRY: 2,
	Kind.SHIELDSMAN: 4,
	Kind.CANNON: 2,
}
const NAMES := {
	Kind.FLAG: "Flag",
	Kind.SCOUT: "Scout",
	Kind.SWORDSMAN: "Swordsman",
	Kind.ARCHER: "Archer",
	Kind.CAVALRY: "Cavalry",
	Kind.SHIELDSMAN: "Shieldsman",
	Kind.CANNON: "Cannon",
	Kind.ENGINEER: "Engineer",
}

var phase: Phase = Phase.FLAGS
var turn: Player = Player.WHITE
var points := {Player.WHITE: 10, Player.BLACK: 10}
var supply := {}
var cells := {}
var selected: int = -1
var placing_engineer := false
var notice := ""

func _init() -> void:
	supply = {
		Player.WHITE: _fresh_supply(),
		Player.BLACK: _fresh_supply(),
	}

func player_name(player: Player) -> String:
	return "White" if player == Player.WHITE else "Black"

func opponent(player: Player) -> Player:
	return Player.BLACK if player == Player.WHITE else Player.WHITE

func prompt() -> String:
	if notice != "":
		return notice
	var who := player_name(turn)
	if phase == Phase.FLAGS:
		return "%s, place your flag in the back two rows." % who
	if phase == Phase.BATTLE:
		return "The opening is set. White moves first once the battle starts."
	if placing_engineer:
		return "%s, place the engineer who comes with that cannon." % who
	if selected == -1:
		return "%s has %d points. Choose a troop, then a square in your back two rows." % [who, points[turn]]
	return "%s, place the %s. %d points left." % [who, NAMES[selected], points[turn]]

func select(kind: int) -> bool:
	notice = ""
	if phase != Phase.DEPLOY or placing_engineer:
		return false
	if not can_buy(turn, kind):
		notice = "You can't buy that right now."
		return false
	selected = kind
	return true

func clear_selection() -> void:
	if placing_engineer:
		return
	selected = -1

func forfeit_remaining() -> bool:
	notice = ""
	if phase != Phase.DEPLOY:
		return false
	if placing_engineer:
		notice = "Place the engineer first."
		return false
	points[turn] = 0
	selected = -1
	_hand_turn_along()
	return true

func try_cell(cell: Vector2i) -> bool:
	notice = ""
	if not BoardMetrics.in_bounds(cell):
		notice = "That square is off the board."
		return false
	if cells.has(cell):
		notice = "Something is already on that square."
		return false
	if phase == Phase.FLAGS:
		return _place_flag(cell)
	if phase != Phase.DEPLOY:
		notice = "The opening is already set."
		return false
	if not _is_back(turn, cell):
		notice = "That piece has to start in your back two rows."
		return false
	if placing_engineer:
		cells[cell] = _make(turn, Kind.ENGINEER)
		placing_engineer = false
		_hand_turn_along()
		return true
	if selected == -1:
		notice = "Choose a troop first."
		return false
	if not can_buy(turn, selected):
		notice = "You can't buy that right now."
		selected = -1
		return false
	var kind := selected
	points[turn] -= COSTS[kind]
	supply[turn][kind] -= 1
	cells[cell] = _make(turn, kind)
	selected = -1
	if kind == Kind.CANNON:
		placing_engineer = true
		notice = "Place the engineer who comes with that cannon."
		return true
	_hand_turn_along()
	return true

func can_buy(player: Player, kind: int) -> bool:
	if not COSTS.has(kind):
		return false
	if int(supply[player][kind]) <= 0:
		return false
	if int(points[player]) < int(COSTS[kind]):
		return false
	var empty := _empty_back_count(player)
	if kind == Kind.CANNON:
		return empty >= 2
	return empty >= 1

func can_place_something(player: Player) -> bool:
	if phase != Phase.DEPLOY:
		return false
	for kind in COSTS:
		if can_buy(player, kind):
			return true
	return false

func legal_cells() -> Array[Vector2i]:
	var open: Array[Vector2i] = []
	if phase == Phase.BATTLE:
		return open
	if phase == Phase.DEPLOY and selected == -1 and not placing_engineer:
		return open
	if phase == Phase.DEPLOY and selected == Kind.CANNON and _empty_back_count(turn) < 2:
		return open
	for cell in _back_cells(turn):
		if not cells.has(cell):
			open.append(cell)
	return open

func _place_flag(cell: Vector2i) -> bool:
	if not _is_back(turn, cell):
		notice = "The flag has to go in your back two rows."
		return false
	cells[cell] = _make(turn, Kind.FLAG)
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
		selected = -1
		return
	points[other] = 0
	if can_place_something(me):
		selected = -1
		return
	points[me] = 0
	selected = -1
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
	for kind in LIMITS:
		fresh[kind] = LIMITS[kind]
	return fresh

func _make(player: Player, kind: int) -> Dictionary:
	var hp := 1
	if kind == Kind.SWORDSMAN or kind == Kind.CANNON:
		hp = 2
	var facing := 1 if player == Player.WHITE else -1
	return {"player": player, "kind": kind, "hp": hp, "facing": facing}
