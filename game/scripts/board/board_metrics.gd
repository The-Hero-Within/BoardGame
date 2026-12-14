class_name BoardMetrics
extends Object

## The chessboard model is a 9 by 9 grid of 0.25-unit squares.
## It is not centered: X runs from -1 to 1.25, Z from -1.25 to 1.
const SIZE := 9
const SQUARE := 0.25
const ORIGIN_X := -1.0
const ORIGIN_Z := -1.25
const SURFACE_Y := 0.108
const LABEL_MARGIN := 0.22

static func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < SIZE and cell.y >= 0 and cell.y < SIZE

static func center(cell: Vector2i) -> Vector3:
	# File a is on White's left, the high-X side when the camera sits on White's edge.
	return Vector3(
		ORIGIN_X + (float(SIZE - cell.x) - 0.5) * SQUARE,
		SURFACE_Y,
		ORIGIN_Z + (float(cell.y) + 0.5) * SQUARE
	)

static func cell_at(point: Vector3) -> Vector2i:
	var from_min_x := int(floor((point.x - ORIGIN_X) / SQUARE))
	var file := SIZE - 1 - from_min_x
	var rank := int(floor((point.z - ORIGIN_Z) / SQUARE))
	return Vector2i(file, rank)

static func board_center() -> Vector3:
	return center(Vector2i(4, 4))

static func max_x() -> float:
	return ORIGIN_X + float(SIZE) * SQUARE

static func rank_label_position(rank_index: int) -> Vector3:
	var along_rank := center(Vector2i(0, rank_index))
	return Vector3(max_x() + LABEL_MARGIN, SURFACE_Y + 0.04, along_rank.z)

static func file_label_position(file_index: int) -> Vector3:
	var along_file := center(Vector2i(file_index, 0))
	return Vector3(along_file.x, SURFACE_Y + 0.04, ORIGIN_Z - LABEL_MARGIN)
