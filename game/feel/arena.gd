extends Node2D

const FONT := preload("res://fonts/NotoSansSC.otf")
const HEADING := preload("res://fonts/NotoSerifSC.otf")
const Player := preload("res://feel/player.gd")
const Dummy := preload("res://feel/dummy.gd")
const DUMMY := preload("res://feel/dummy.tscn")
const FIELD := Rect2(47, 132, 1186, 494)
const STONES: Array[Rect2] = [Rect2(926, 217, 37, 148), Rect2(1004, 416, 115, 47)]
const DUMMIES: Array[Vector2] = [Vector2(650, 402), Vector2(821, 294), Vector2(821, 506), Vector2(986, 306)]
const BG := Color("#242e34")
const GRASS := Color("#515e60")
const INK := Color("#1e292e")
const CREAM := Color("#efe7d5")
const DIM := Color("#b7c6c5")
const GOLD := Color("#edc18a")

@onready var player: Player = $Actors/Player
@onready var actors: Node2D = $Actors
@onready var fx: Node2D = $Effects
@onready var wind: AudioStreamPlayer = $Wind
var _hits := 0
var _last_damage := 0


func _ready() -> void:
	var horizontal := Vector2(FIELD.size.x, 26)
	var vertical := Vector2(26, FIELD.size.y)
	_add_wall(Rect2(Vector2(FIELD.position.x, FIELD.position.y - 26), horizontal))
	_add_wall(Rect2(Vector2(FIELD.position.x, FIELD.end.y), horizontal))
	_add_wall(Rect2(Vector2(FIELD.position.x - 26, FIELD.position.y), vertical))
	_add_wall(Rect2(Vector2(FIELD.end.x, FIELD.position.y), vertical))
	for stone in STONES:
		_add_wall(stone)
	for index in DUMMIES.size():
		var dummy := DUMMY.instantiate() as Dummy
		dummy.position = DUMMIES[index]
		dummy.metal_plate = index == 1 or index == 3
		actors.add_child(dummy)
	player.swung.connect(fx.add_swing)
	player.connected.connect(_record_hit)
	player.struck_wall.connect(fx.add_wall_hit)
	wind.play()


func _exit_tree() -> void:
	wind.stop()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			get_viewport().set_input_as_handled()
			get_tree().reload_current_scene()
		elif event.physical_keycode == KEY_F1:
			fx.show_sector = not fx.show_sector
			fx.queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_H:
			player.take_hit(player.global_position + player.look * 36.0)
			get_viewport().set_input_as_handled()


func _add_wall(rect: Rect2) -> void:
	var wall := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	wall.position = rect.get_center()
	wall.collision_mask = 0
	wall.add_child(collider)
	add_child(wall)


func _record_hit(point: Vector2, direction: Vector2, damage: int, stage: int) -> void:
	_hits += 1
	_last_damage = damage
	fx.add_hit(point, direction, damage, stage)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), BG)
	_draw_field()
	draw_line(Vector2(48, 107), Vector2(1232, 107), Color("#697b7c"), 1.0, true)
	draw_string(HEADING, Vector2(48, 54), "长冬 · 角色试斧场", HORIZONTAL_ALIGNMENT_LEFT, -1, 31, CREAM)
	draw_string(FONT, Vector2(49, 88), "WASD / 方向键 移动     Shift 奔跑     J / 左键 挥斧   连按三段",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, DIM)
	draw_string(FONT, Vector2(870, 53), "左摇杆 / 十字键 · RB · X", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, DIM)
	var overlay := "开" if fx.show_sector else "关"
	draw_string(FONT, Vector2(870, 86), "H 试受击    R 重置    F1 判定（%s）" % overlay,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 17, DIM)
	var mode := ["待机", "行走", "奔跑"]
	var directions := ["左", "右"]
	var aim := ["右", "右下", "下", "左下", "左", "左上", "上", "右上"]
	var aim_index := posmod(roundi(player.look.angle() / (PI / 4.0)), 8)
	var movement: String = mode[player.variant if player.stage >= 0 else player.gait]
	var action := "%s · 第 %d 斧 · %s" % [movement, player.stage + 1, player.phase] if player.stage >= 0 else movement
	if player.hurt_ticks > 0:
		action = "受击"
	draw_string(FONT, Vector2(48, 670), "%s     面向 %s    出斧 %s" % [action, directions[player.facing], aim[aim_index]],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GOLD)
	draw_string(FONT, Vector2(560, 670), "%3.0f px/s" % player.get_real_velocity().length(),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 19, CREAM)
	draw_string(FONT, Vector2(895, 670), "命中 %02d     上次伤害 %02d" % [_hits, _last_damage],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 19, CREAM)


func _draw_field() -> void:
	draw_rect(FIELD, GRASS)
	for index in range(1, 18):
		var x := FIELD.position.x + index * 66.0
		draw_line(Vector2(x, FIELD.position.y), Vector2(x, FIELD.end.y), Color("#606d6e"), 1.0)
	for index in range(1, 8):
		var y := FIELD.position.y + index * 61.75
		draw_line(Vector2(FIELD.position.x, y), Vector2(FIELD.end.x, y), Color("#606d6e"), 1.0)
	draw_rect(FIELD, Color("#9da8a1"), false, 2.0)
	for index in range(8):
		var x := 148.0 + index * 64
		draw_line(Vector2(x, 234), Vector2(x, 245), DIM, 1.0)
		if index % 2 == 0:
			draw_string(FONT, Vector2(x + 3, 223), str(index * 64), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, DIM)
	draw_line(Vector2(148, 244), Vector2(596, 244), DIM, 1.0)
	_field_label(Vector2(149, 195), "起步 / 急停")
	_field_label(Vector2(714, 195), "绕靶 / 连招")
	_field_label(Vector2(996, 195), "贴边 / 隔挡")
	_field_label(Vector2(624, 430), "木靶")
	_field_label(Vector2(796, 321), "铁靶")
	for stone in STONES:
		draw_rect(Rect2(stone.position + Vector2(4, 6), stone.size), Color(0.10, 0.14, 0.16, 0.35))
		draw_rect(stone, INK)
		draw_rect(stone.grow(-3.0), Color("#697873"))
		draw_rect(Rect2(stone.position + Vector2(3, 3), Vector2(stone.size.x - 6, 5)), Color("#8c9891"))
		for index in range(1, int(stone.size.y / 24)):
			var y := stone.position.y + index * 24.0
			draw_line(Vector2(stone.position.x + 4, y), Vector2(stone.end.x - 4, y), Color("#525f5e"), 1.0)
	var start := Vector2(393, 403)
	draw_arc(start, 31, 0, TAU, 48, Color("#a1aaa2"), 1.0, true)
	for index in range(4):
		var radial := Vector2.RIGHT.rotated(index * PI / 2.0)
		draw_line(start + radial * 32, start + radial * 40, DIM, 1.0, true)


func _field_label(point: Vector2, label: String) -> void:
	draw_string(FONT, point, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, CREAM)
