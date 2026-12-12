## Render-only pose state shared by the surface and the cabin. One cycle per pair of steps.
extends RefCounted

const SHEET = preload("res://art/veyra/pilot.png")
const CELL := Vector2(192, 224)
const SOLES := Vector2(96, 196)
const IDLE_ENDS := [0.6, 0.9, 1.2, 1.5, 1.8, 2.2, 2.3, 2.4]
var previous := Vector2.INF
var last_time := -1.0
var travelled := 0.0
var direction := 0
var walking := false

func pose(position: Vector2, clock: float, moving: bool, aim := Vector2.ZERO) -> Vector2i:
	if clock != last_time or position != previous:
		var delta := position - previous
		var distance := delta.length()
		walking = moving and distance > 0.001 and distance < 48 and clock >= last_time
		if walking:
			direction = row_for(delta)
			travelled = fposmod(travelled + distance, 56.0)
		else:
			travelled = 0.0
		previous = position
		last_time = clock
	if aim.length_squared() > 0.01:
		direction = row_for(aim)
	if walking:
		return Vector2i(roundi(travelled / 7.0) % 8, direction + 8)
	var index := 0
	while index < 7 and fposmod(clock, 2.4) >= IDLE_ENDS[index]:
		index += 1
	return Vector2i(index, direction)

static func row_for(v: Vector2) -> int:
	return posmod(roundi(atan2(v.x, v.y) * 4.0 / PI), 8)

func paint(n: Node2D, foot: Vector2, cell: Vector2i, tint: Color, zoom := 0.375, offset := Vector2.ZERO) -> void:
	n.draw_set_transform(foot, 0, Vector2(1, 0.30))
	n.draw_circle(Vector2.ZERO, 51 * zoom, Color("#100e29", 0.46))
	n.draw_set_transform(Vector2.ZERO)
	var dest := Rect2((foot + offset - SOLES * zoom).round(), CELL * zoom)
	n.draw_texture_rect_region(SHEET, dest, Rect2(Vector2(cell) * CELL, CELL), tint)
