## Presentation only. Four three-quarter views follow the eight travel directions.
extends RefCounted

const SHEET = preload("res://art/veyra/pilot.png")
const CELL := Vector2(192, 272)
const SOLES := Vector2(96, 251)
const WALK_CYCLE := 48.0
const RUN_CYCLE := 80.0
const IDLE_TIME := 2.4
var previous := Vector2.INF
var last_time := -1.0
var phase := 0.0
var direction := 0
var flip := true
var walking := false
var running := false

func face(v: Vector2) -> void:
	direction = posmod(roundi(atan2(v.x, v.y) * 4.0 / PI), 8)
	# Keep the last horizontal facing when traveling straight up or down.
	if direction != 0 and direction != 4:
		flip = direction > 4

func pose(position: Vector2, clock: float, moving: bool, aim := Vector2.ZERO) -> Vector2i:
	if clock != last_time or position != previous:
		var delta := position - previous
		var distance := delta.length()
		var elapsed := clock - last_time
		walking = moving and distance > 0.001 and distance < 48 and elapsed > 0.0
		if walking:
			face(delta)
			# A partial drag walks. Hysteresis avoids flicker on the boundary.
			running = distance / elapsed > (125.0 if running else 148.0)
			var period := RUN_CYCLE if running else WALK_CYCLE
			phase = fposmod(phase + distance / period, 1.0)
		else:
			running = false
			phase = 0.0
		previous = position
		last_time = clock
	if aim.length_squared() > 0.01:
		face(aim)
	var row := 3 if direction in [3, 4, 5] else 0
	if walking:
		return Vector2i(roundi(phase * 8.0) % 8, row + (2 if running else 1))
	return Vector2i(int(fposmod(clock, IDLE_TIME) * 8.0 / IDLE_TIME) % 8, row)

func paint(n: Node2D, foot: Vector2, cell: Vector2i, tint: Color, zoom := 0.375, offset := Vector2.ZERO) -> void:
	n.draw_set_transform(foot, 0, Vector2(1, 0.30))
	n.draw_circle(Vector2.ZERO, 51 * zoom, Color("#100e29", 0.46))
	var pivot := (foot + offset).round()
	n.draw_set_transform(pivot, 0, Vector2(-1 if flip else 1, 1))
	var dest := Rect2((-SOLES * zoom).round(), CELL * zoom)
	n.draw_texture_rect_region(SHEET, dest, Rect2(Vector2(cell) * CELL, CELL), tint)
	n.draw_set_transform(Vector2.ZERO)
