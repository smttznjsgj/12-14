extends SceneTree

const OUT := "res://art/player_feel/"
const CELL := Vector2i(360, 208)
const ANCHOR := Vector2i(180, 160)
const DIRECTIONS := ["left", "right"]
const SHEETS := ["side_motion", "side_action"]
const COLUMNS := 4
const ROWS := 3
# The x coordinate follows the pelvis, independent of the lifted foot.
# A baseline below the sole gives the running stride a short flight phase.
const MOTION_ROOTS := [
	Vector2i(147, 336), Vector2i(510, 336), Vector2i(870, 336), Vector2i(1232, 336),
	Vector2i(147, 700), Vector2i(509, 700), Vector2i(871, 700), Vector2i(1233, 700),
	Vector2i(165, 1065), Vector2i(527, 1054), Vector2i(889, 1065), Vector2i(1251, 1059),
]
const ACTION_ROOTS := [
	Vector2i(159, 338), Vector2i(581, 337), Vector2i(967, 337), Vector2i(1297, 338),
	Vector2i(159, 677), Vector2i(595, 674), Vector2i(970, 679), Vector2i(1297, 681),
	Vector2i(168, 1051), Vector2i(601, 1046), Vector2i(956, 1050), Vector2i(1295, 1047),
]


func _initialize() -> void:
	var source := ProjectSettings.globalize_path("res://../source/player_feel/side/")
	if not _cut_sheet(source + "motion.png", SHEETS[0], MOTION_ROOTS, 0.37):
		quit(1)
		return
	if not _cut_sheet(source + "action.png", SHEETS[1], ACTION_ROOTS, 0.39):
		quit(1)
		return
	_write_resource()
	quit()


func _cut_sheet(path: String, name: String, roots: Array, scale: float) -> bool:
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		return false
	image.convert(Image.FORMAT_RGBA8)
	var size := image.get_size()
	var rgba := image.get_data()
	var components := _components(rgba, size)
	if components.size() != roots.size():
		push_error("%s: found %d poses, expected %d" % [name, components.size(), roots.size()])
		return false
	components.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.box.get_center().y < b.box.get_center().y)
	var atlas := Image.create_empty(CELL.x * COLUMNS, CELL.y * ROWS * 2, false, Image.FORMAT_RGBA8)
	for row in range(ROWS):
		var line := components.slice(row * COLUMNS, (row + 1) * COLUMNS)
		line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.box.get_center().x < b.box.get_center().x)
		for column in range(COLUMNS):
			var part: Dictionary = line[column]
			var pose := _pose(rgba, size, part, scale)
			var local_root: Vector2i = roots[row * COLUMNS + column] - part.box.position
			var offset := ANCHOR - Vector2i((Vector2(local_root) * scale).round())
			if not Rect2i(Vector2i.ONE, CELL - 2 * Vector2i.ONE).encloses(Rect2i(offset, pose.get_size())):
				push_error("Frame exceeds cell: %s row %d column %d" % [name, row, column])
				return false
			var cell_origin := Vector2i(column, row) * CELL
			var rect := Rect2i(Vector2i.ZERO, pose.get_size())
			atlas.blit_rect(pose, rect, cell_origin + offset)
			# Reflect the entire pose around the same root so hand and axe stay together.
			pose.flip_x()
			offset.x = CELL.x - offset.x - pose.get_width()
			atlas.blit_rect(pose, rect, cell_origin + Vector2i(0, ROWS * CELL.y) + offset)
	return atlas.save_png(OUT + name + ".png") == OK


func _components(rgba: PackedByteArray, size: Vector2i) -> Array[Dictionary]:
	var visited := PackedByteArray()
	visited.resize(size.x * size.y)
	var result: Array[Dictionary] = []
	for pixel in range(visited.size()):
		if visited[pixel] or rgba[4 * pixel + 3] < 83:
			continue
		var queue := PackedInt32Array([pixel])
		visited[pixel] = 1
		var cursor := 0
		var low := Vector2i(size)
		var high := Vector2i.ZERO
		while cursor < queue.size():
			var here := queue[cursor]
			cursor += 1
			@warning_ignore("integer_division")
			var point := Vector2i(here % size.x, here / size.x)
			low = low.min(point)
			high = high.max(point)
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor: Vector2i = point + step
				if neighbor.x < 0 or neighbor.y < 0 or neighbor.x >= size.x or neighbor.y >= size.y:
					continue
				var index := neighbor.y * size.x + neighbor.x
				if not visited[index] and rgba[4 * index + 3] >= 83:
					visited[index] = 1
					queue.append(index)
		if queue.size() > 7000:
			result.append({"box": Rect2i(low, high - low + Vector2i.ONE).grow(1), "pixels": queue})
	return result


func _pose(rgba: PackedByteArray, size: Vector2i, part: Dictionary, scale: float) -> Image:
	var box: Rect2i = part.box
	var pixels := PackedByteArray()
	pixels.resize(box.size.x * box.size.y * 4)
	for index in part.pixels:
		@warning_ignore("integer_division")
		var point := Vector2i(index % size.x, index / size.x)
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var edge := point + Vector2i(dx, dy)
				if edge.x < 0 or edge.y < 0 or edge.x >= size.x or edge.y >= size.y:
					continue
				var src := 4 * (edge.y * size.x + edge.x)
				if rgba[src + 3] < 18:
					continue
				var local := edge - box.position
				var dst := 4 * (local.y * box.size.x + local.x)
				pixels[dst] = rgba[src]
				pixels[dst + 1] = rgba[src + 1]
				pixels[dst + 2] = rgba[src + 2]
				pixels[dst + 3] = rgba[src + 3]
	var image := Image.create_from_data(box.size.x, box.size.y, false, Image.FORMAT_RGBA8, pixels)
	var resized := Vector2i((Vector2(box.size) * scale).round())
	image.resize(resized.x, resized.y, Image.INTERPOLATE_LANCZOS)
	return image


func _write_resource() -> void:
	var lines := PackedStringArray(["[gd_resource type=\"SpriteFrames\" format=3]", ""])
	for sheet in SHEETS.size():
		lines.append('[ext_resource type="Texture2D" path="%s%s.png" id="%d"]' % [OUT, SHEETS[sheet], sheet + 1])
	var clips := PackedStringArray()
	for side in DIRECTIONS.size():
		var direction: String = DIRECTIONS[side]
		var rest := _row_frames(lines, 0, side * ROWS)
		var walk := _row_frames(lines, 0, side * ROWS + 1)
		var rush := _row_frames(lines, 0, side * ROWS + 2)
		var sweep := _row_frames(lines, 1, side * ROWS)
		var lunge := _row_frames(lines, 1, side * ROWS + 1)
		var chop := _row_frames(lines, 1, side * ROWS + 2)
		clips.append(_clip("idle_" + direction, [rest[0]], 1, true))
		clips.append(_clip("walk_" + direction, walk, 4.0, true))
		clips.append(_clip("rush_" + direction, rush, 4.0, true))
		clips.append(_clip("hurt_" + direction, [rest[2], rest[1], rest[3]], 10))
		for style in ["idle", "walk", "rush"]:
			var first := lunge if style == "rush" else sweep
			var second := [first[3], sweep[2], sweep[1], sweep[3]]
			clips.append(_clip(style + "_hit1_" + direction, first))
			clips.append(_clip(style + "_hit2_" + direction, second))
			clips.append(_clip(style + "_hit3_" + direction, chop))
	lines.append("\n[resource]\nanimations = [\n" + ",\n".join(clips) + "\n]")
	var output := FileAccess.open(OUT + "player_frames.tres", FileAccess.WRITE)
	output.store_string("\n".join(lines) + "\n")


func _row_frames(lines: PackedStringArray, sheet: int, row: int) -> Array[String]:
	var frames: Array[String] = []
	for col in range(COLUMNS):
		var id := "%s_%d_%d" % [SHEETS[sheet], row, col]
		frames.append(id)
		lines.append('\n[sub_resource type="AtlasTexture" id="%s"]' % id)
		lines.append('atlas = ExtResource("%d")' % (sheet + 1))
		lines.append("region = Rect2(%d, %d, %d, %d)" % [col * CELL.x, row * CELL.y, CELL.x, CELL.y])
		lines.append("filter_clip = true")
	return frames


func _clip(name: String, frames: Array, speed: float = 12.0, loop: bool = false) -> String:
	var refs := PackedStringArray()
	for frame in frames:
		refs.append('{"duration": 1.0, "texture": SubResource("%s")}' % frame)
	return '{"frames": [%s], "loop": %s, "name": &"%s", "speed": %s}' % [
		", ".join(refs), "true" if loop else "false", name, str(speed)]
