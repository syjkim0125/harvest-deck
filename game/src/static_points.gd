extends RefCounted
## Static, sector-local point index. No simulation or save-state ownership.
## Stable insertion order and exact distance checks preserve discovery semantics.
const SMALL_SCAN := 32
var cell_size: float
var points: Array[Vector2] = []
var ids: Array[String] = []
var buckets: Dictionary = {}
var last_candidates := 0

func _init(size: float = 256.0) -> void:
	cell_size = maxf(size,1.0)

func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x/cell_size),floori(p.y/cell_size))

func add_point(id: String, p: Vector2) -> void:
	# Registration is append-only. Caller owns unique IDs and rebuilds on sector change.
	var ordinal := ids.size()
	ids.append(id)
	points.append(p)
	var key := cell_of(p)
	if not buckets.has(key):
		buckets[key] = []
	buckets[key].append(ordinal)

func within(center: Vector2, radius: float) -> Array[String]:
	var result: Array[String] = []
	last_candidates = 0
	if radius <= 0.0:
		return result
	var low := cell_of(center-Vector2.ONE*radius)
	var high := cell_of(center+Vector2.ONE*radius)
	var span := high-low+Vector2i.ONE
	# Tiny sectors or very broad queries cost less with a direct scan.
	if points.size() <= SMALL_SCAN or float(span.x)*float(span.y) >= points.size():
		for i in range(points.size()):
			last_candidates += 1
			if center.distance_to(points[i]) < radius:
				result.append(ids[i])
		return result
	var candidates: Array[int] = []
	for y in range(low.y,high.y+1):
		for x in range(low.x,high.x+1):
			var key := Vector2i(x,y)
			if buckets.has(key):
				for ordinal in buckets[key]:
					candidates.append(int(ordinal))
	candidates.sort()
	for i in candidates:
		last_candidates += 1
		if center.distance_to(points[i]) < radius:
			result.append(ids[i])
	return result
