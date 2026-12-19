extends RefCounted

# Metres east and north. The unpowered gate blocks the central service lane.
const POINTS: Array[Vector2] = [
	Vector2(30,40), Vector2(69,49), Vector2(93,91), Vector2(135,64), Vector2(167,52)
]
const LAST := 4
const GATE := Vector2(102,56.5)
const HOMEWARD: Array[Vector2] = [POINTS[0],POINTS[1],GATE,POINTS[3],POINTS[4]]
const NAMES := ["Haven", "West pass", "Broken bridge", "East pass", "Relay 07"]
const DIRECT_NAMES := ["Haven", "West pass", "Signal gate", "East pass", "Relay 07"]

static func point(p: Vector2) -> Vector3:
	return Vector3(p.x, clampf((p.x - 112.0) / 24.0, 0.0, 1.0) * 4.0, -p.y)

static func flat(p: Vector3) -> Vector2:
	return Vector2(p.x, -p.z)

static func heading(dir: Vector2) -> float:
	return atan2(-dir.x, dir.y)

static func closest_leg(p: Vector2, path: Array[Vector2]) -> int:
	var best := INF
	var leg := 0
	for i in LAST:
		var near := Geometry2D.get_closest_point_to_segment(p, path[i], path[i + 1])
		var d := p.distance_squared_to(near)
		if d < best:
			best = d
			leg = i
	return leg

static func distance_to_path(p: Vector2) -> float:
	var leg := closest_leg(p, POINTS)
	var road := Geometry2D.get_closest_point_to_segment(p, POINTS[leg], POINTS[leg + 1])
	var lane := Geometry2D.get_closest_point_to_segment(p, POINTS[1], POINTS[3])
	return minf(p.distance_to(road), p.distance_to(lane))

static func waypoint(p: Vector2, returning: bool) -> int:
	var path := HOMEWARD if returning else POINTS
	var leg := closest_leg(p, path)
	var index := leg if returning else leg + 1
	if p.distance_to(path[index]) < 6.5:
		index = clampi(index + (-1 if returning else 1), 0, LAST)
	return index
