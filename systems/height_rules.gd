class_name HeightRules
extends RefCounted


const PIXELS_PER_METER := 50.0
const DIFFICULTY_POINTS := [
	Vector2(0, 1.0), Vector2(50, 1.5), Vector2(100, 2.0),
	Vector2(200, 3.0), Vector2(300, 4.5), Vector2(400, 5.5),
	Vector2(500, 3.0), Vector2(600, 5.5), Vector2(700, 6.5),
	Vector2(800, 8.0), Vector2(900, 8.5), Vector2(1000, 5.0),
	Vector2(1100, 8.0), Vector2(1200, 9.0), Vector2(1300, 8.0),
	Vector2(1400, 9.0), Vector2(1500, 10.0),
]
const ENEMY_INTERVALS := [
	[0, 7, 10], [100, 6, 8], [200, 5, 7], [300, 5, 6],
	[400, 4, 6], [500, 5, 7], [600, 4, 5], [800, 3, 5],
]
const DROP_INTERVALS := [
	[0, 3, 4], [200, 2, 4], [400, 2, 3],
]


static func meters_from_y(start_y: float, current_y: float) -> float:
	return maxf(0.0, (start_y - current_y) / PIXELS_PER_METER)


static func difficulty(meters: float) -> float:
	for index in range(1, DIFFICULTY_POINTS.size()):
		var next: Vector2 = DIFFICULTY_POINTS[index]
		if meters <= next.x:
			var previous: Vector2 = DIFFICULTY_POINTS[index - 1]
			return lerpf(previous.y, next.y, (meters - previous.x) / (next.x - previous.x))
	return DIFFICULTY_POINTS[-1].y


static func enemy_interval(meters: float) -> Vector2i:
	return _interval_at(ENEMY_INTERVALS, meters)


static func drop_interval(meters: float) -> Vector2i:
	return _interval_at(DROP_INTERVALS, meters)


static func is_rest_zone(meters: float) -> bool:
	return (meters >= 500.0 and meters < 520.0) or (meters >= 1000.0 and meters < 1020.0)


static func _interval_at(rows: Array, meters: float) -> Vector2i:
	var result := Vector2i(rows[0][1], rows[0][2])
	for row in rows:
		if meters < row[0]:
			break
		result = Vector2i(row[1], row[2])
	return result
