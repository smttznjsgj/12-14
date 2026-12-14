extends Node2D

const FONT := preload("res://fonts/NotoSansSC.otf")
const INK := Color("#2c3336")
const CREAM := Color("#fff0c9")
const GOLD := Color("#f1bc79")
const DIM_SPARK := Color("#b5c8d2")
var _swings: Array[Dictionary] = []
var _hits: Array[Dictionary] = []
var _sector := {}
var show_sector := false


func add_swing(origin: Vector2, direction: Vector2, reach: float, half_angle: float, stage: int, rushing: bool) -> void:
	var trail := {"origin": origin, "angle": direction.angle(), "reach": reach, "half": half_angle,
		"stage": stage, "rush": rushing, "age": 0.0}
	_swings.append(trail)
	_sector = trail


func add_hit(point: Vector2, direction: Vector2, damage: int, stage: int) -> void:
	_hits.append({"point": point, "angle": direction.angle(), "damage": damage, "stage": stage, "age": 0.0})


func add_wall_hit(point: Vector2, direction: Vector2, stage: int) -> void:
	add_hit(point, direction, 0, stage)


func _process(delta: float) -> void:
	var needs_redraw := not _swings.is_empty() or not _hits.is_empty() or not _sector.is_empty()
	for swing in _swings:
		swing.age += delta
	for hit in _hits:
		hit.age += delta
	_swings = _swings.filter(func(s: Dictionary) -> bool: return s.age < 0.24)
	_hits = _hits.filter(func(h: Dictionary) -> bool: return h.age < 0.62)
	if not _sector.is_empty() and _sector.age > 0.6:
		_sector = {}
	if _swings.is_empty() and not _sector.is_empty():
		_sector.age += delta
	if needs_redraw:
		queue_redraw()


func _draw() -> void:
	if show_sector and not _sector.is_empty():
		var zone := _blade_arc(_sector.origin, _sector.reach, _sector.angle, _sector.half, 0.0, 1.0, 1.0)
		zone.insert(0, _sector.origin)
		draw_colored_polygon(zone, Color(0.95, 0.67, 0.37, 0.21))
		zone.append(_sector.origin)
		draw_polyline(zone, GOLD, 1.0, true)
	for swing in _swings:
		var fade := 1.0 - float(swing.age) / 0.24
		var sweep := minf(float(swing.age) / 0.101 + 0.28, 1.0)
		var offset := Vector2(0, -29 if swing.stage < 3 else -12)
		var center: Vector2 = swing.origin + offset
		var first := 0.0 if swing.stage != 2 else 1.0 - sweep
		var last := sweep if swing.stage != 2 else 1.0
		var tip := _blade_arc(center, swing.reach, swing.angle, swing.half, first, last, 0.69)
		var trail := _blade_arc(center, swing.reach - (11.0 if swing.stage == 3 else 7.0), swing.angle,
			swing.half, first, last, 0.69)
		trail.reverse()
		var ribbon := tip.duplicate()
		ribbon.append_array(trail)
		var tint := GOLD if swing.rush else CREAM
		draw_colored_polygon(ribbon, Color(tint, fade * 0.44))
		draw_polyline(tip, Color(CREAM, fade * 0.92), 2.0, true)
	for hit in _hits:
		_draw_hit(hit)


func _blade_arc(center: Vector2, radius: float, angle: float, half: float, first: float, last: float,
		flatten: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for index in range(21):
		var t := lerpf(first, last, float(index) / 20.0)
		var ray := Vector2.RIGHT.rotated(angle + lerpf(-half, half, t))
		result.append(center + ray * Vector2(radius, radius * flatten))
	return result


func _draw_hit(hit: Dictionary) -> void:
	var point: Vector2 = hit.point
	var t: float = hit.age
	var particles := 9 if hit.stage == 3 else 6
	if t < 0.25:
		var spark := DIM_SPARK if hit.damage == 0 else GOLD
		for index in range(particles):
			var angle: float = hit.angle + float(index) * TAU / particles
			var ray := Vector2.RIGHT.rotated(angle)
			var length := (38.0 + index * 5.0) * t * 2.1
			draw_line(point + ray * length, point + ray * (length + 11.0) * 1.05,
				Color(spark, 1.0 - t / 0.25), 2.0, true)
	if hit.damage == 0:
		return
	var label := str(hit.damage)
	var size := 22 if hit.stage == 3 else 17
	var text_origin := point + Vector2(-FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2, -16.0 - 50.0 * t)
	var opacity := minf((0.62 - t) * 5.0, 1.0)
	draw_string_outline(FONT, text_origin, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(INK, opacity))
	draw_string(FONT, text_origin, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(CREAM, opacity))
