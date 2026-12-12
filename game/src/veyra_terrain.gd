## Orthographic registration of the painted basin. Cross sections are in image pixels
## (row, west bank, east bank). The player is located by the soles, not the head.
extends RefCounted

const ORIGIN := Vector2(505, 988)
const SCALE := 0.82
const DEPTH := 0.73
const SIZE := Vector2(1024, 1536)
const BANKS := [
	Vector3(140, 493, 624), Vector3(183, 404, 622),
	Vector3(230, 352, 738), Vector3(275, 247, 805),
	Vector3(324, 235, 808), Vector3(423, 299, 715),
	Vector3(473, 216, 668), Vector3(511, 234, 610),
	Vector3(531, 303, 400), Vector3(573, 316, 391),
	Vector3(614, 333, 413), Vector3(655, 342, 435),
	Vector3(675, 338, 465), Vector3(689, 281, 735),
	Vector3(741, 257, 691), Vector3(805, 282, 742),
	Vector3(846, 323, 813), Vector3(890, 335, 856),
	Vector3(930, 307, 830), Vector3(981, 220, 780),
	Vector3(1040, 260, 750), Vector3(1160, 200, 782),
	Vector3(1220, 291, 720)
]

static func pixel(p: Vector2) -> Vector2:
	return ORIGIN + Vector2(p.x, p.y * DEPTH) * SCALE

static func world(uv: Vector2) -> Vector2:
	return ((uv - ORIGIN) / SCALE) / Vector2(1, DEPTH)

static func constrain(p: Vector2) -> Vector2:
	var uv := pixel(p)
	for i in range(1, BANKS.size()):
		var b: Vector3 = BANKS[i]
		if uv.y > b.x:
			continue
		var a: Vector3 = BANKS[i - 1]
		var banks := a.lerp(b, inverse_lerp(a.x, b.x, uv.y))
		if uv.x >= banks.y and uv.x <= banks.z:
			return p
		return Vector2((clampf(uv.x, banks.y, banks.z) - ORIGIN.x) / SCALE, p.y)
	return p

static func camera(p: Vector2, size: Vector2) -> Vector2:
	var center := size * Vector2(0.5, 0.53)
	var uv := pixel(p)
	var low := center * SCALE
	var high := SIZE - (size - center) * SCALE
	for axis in 2:
		uv[axis] = clampf(uv[axis], low[axis], high[axis]) if low[axis] <= high[axis] else SIZE[axis] * 0.5
	return world(uv)
