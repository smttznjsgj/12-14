extends CharacterBody2D

signal swung(origin: Vector2, direction: Vector2, reach: float, half_angle: float, stage: int, rushing: bool)
signal connected(point: Vector2, direction: Vector2, damage: int, stage: int)
signal struck_wall(point: Vector2, direction: Vector2, stage: int)

enum Gait { IDLE, WALK, RUSH }

const GAIT_NAMES := ["idle", "walk", "rush"]
const DIRECTIONS := ["left", "right"]
const SWISHES := [preload("res://audio/player_feel/axe_swing_1.wav"),
	preload("res://audio/player_feel/axe_swing_2.wav"), preload("res://audio/player_feel/axe_swing_heavy.wav")]
const WALK_STEPS := [preload("res://audio/player_feel/snow_walk_1.wav"), preload("res://audio/player_feel/snow_walk_2.wav")]
const RUSH_STEPS := [preload("res://audio/player_feel/snow_run_1.wav"), preload("res://audio/player_feel/snow_run_2.wav")]
const HURT_SOUND := preload("res://audio/player_feel/snd_hurt1.wav")
const STONE_IMPACT := preload("res://audio/player_feel/hit_stone.wav")
const HURT_TICKS := 18
# Columns are wind-up, active, total, reach, half-angle, damage, and lunge speed.
const COMBOS := [
	[[8, 5, 34, 83.0, 51.0, 10, 58.0], [10, 5, 38, 88.0, 59.0, 13, 72.0], [13, 6, 50, 97.0, 37.0, 22, 74.0]],
	[[8, 5, 33, 84.0, 51.0, 10, 97.0], [9, 5, 37, 88.0, 59.0, 13, 105.0], [12, 6, 48, 97.0, 37.0, 22, 100.0]],
	[[8, 6, 33, 91.0, 56.0, 15, 175.0], [10, 6, 39, 96.0, 65.0, 17, 153.0], [12, 6, 50, 105.0, 43.0, 26, 128.0]],
]

@export_range(10.0, 600.0) var walk_speed := 90.0
@export_range(10.0, 800.0) var rush_speed := 152.0
@export_range(200.0, 30000.0) var acceleration := 2000.0
@export_range(200.0, 30000.0) var braking := 5700.0

@onready var art: AnimatedSprite2D = $Art
@onready var sound: AudioStreamPlayer2D = $Swing
@onready var wall_sound: AudioStreamPlayer2D = $WallImpact
@onready var hurt_sound: AudioStreamPlayer2D = $Hurt
@onready var step_sound: AudioStreamPlayer2D = $Footstep

var gait: Gait = Gait.IDLE
var variant: Gait = Gait.IDLE
var look := Vector2.RIGHT
var facing := 1
var stage := -1
var age := 0
var phase := ""
var hurt_ticks := 0
var _pressed := false
var _buffer := false
var _freeze := 0
var _wall_hit := false
var _targets_hit := {}
var _speed := 0.0
var _coast := Vector2.ZERO
var _gait_time := 0.0
var _gait_frame := 0
var _hurt_direction := Vector2.ZERO


func _ready() -> void:
	_show_gait()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 22.0, Color(0.07, 0.12, 0.15, 0.38), true, -1.0, true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pressed = false
		_buffer = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("winter_attack"):
		_pressed = true


func _physics_process(delta: float) -> void:
	var direction := read_move()
	if hurt_ticks > 0:
		_hurt_step()
		return
	var desired := Gait.IDLE
	if direction != Vector2.ZERO:
		desired = Gait.RUSH if Input.is_action_pressed("winter_rush") else Gait.WALK
	if _freeze > 0:
		# Attack input remains latched while the contact frame is held.
		_freeze -= 1
		return
	if stage >= 0 and _pressed:
		_buffer = true
	if stage >= 0 and age >= _timing()[2]:
		var next := stage + 1
		stage = -1
		phase = ""
		if _buffer:
			_begin_attack(variant if next < 3 else desired, next % 3, direction)
	if stage < 0 and _pressed:
		_begin_attack(desired, 0, direction)
	_pressed = false
	if stage >= 0:
		_attack_step(direction)
		return
	_move_step(direction, desired, delta)


func read_move() -> Vector2:
	var input := Input.get_vector("winter_left", "winter_right", "winter_up", "winter_down")
	if input == Vector2.ZERO:
		return input
	return Vector2.RIGHT.rotated(snappedf(input.angle(), PI / 4.0)).snappedf(0.0001).normalized()


func _face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	look = direction
	# Pure vertical input changes aim while keeping the last horizontal profile.
	if not is_zero_approx(direction.x):
		facing = 0 if direction.x < 0.0 else 1


func _move_step(direction: Vector2, desired: Gait, delta: float) -> void:
	_face(direction)
	var starting := gait == Gait.IDLE
	gait = desired
	if direction == Vector2.ZERO:
		_speed = move_toward(_speed, 0.0, braking * delta)
	else:
		_coast = direction
		_speed = move_toward(_speed, rush_speed if gait == Gait.RUSH else walk_speed, acceleration * delta)
	velocity = _coast * _speed
	move_and_slide()
	if get_position_delta().length_squared() < 0.001:
		gait = Gait.IDLE
	_show_gait()
	if gait == Gait.IDLE:
		_gait_time = 0.0
		_gait_frame = 0
		return
	var previous := _gait_frame
	_gait_time += delta * art.sprite_frames.get_animation_speed(art.animation)
	_gait_frame = int(_gait_time + 0.0001) % art.sprite_frames.get_frame_count(art.animation)
	art.frame = _gait_frame
	if _gait_frame % 2 == 0 and (starting or _gait_frame != previous):
		var steps := RUSH_STEPS if gait == Gait.RUSH else WALK_STEPS
		step_sound.volume_db = -11.0 if gait == Gait.RUSH else -13.0
		_play_sound(step_sound, steps[_gait_frame >> 1], 1.0)


func _show_gait() -> void:
	var clip := "%s_%s" % [GAIT_NAMES[gait], DIRECTIONS[facing]]
	if art.animation != clip:
		art.animation = clip
		art.frame = 0 if gait == Gait.IDLE else _gait_frame


func _timing() -> Array:
	return COMBOS[variant][stage]


func _begin_attack(style: Gait, step: int, direction: Vector2) -> void:
	variant = style
	stage = step
	age = 0
	_buffer = false
	_wall_hit = false
	gait = Gait.IDLE
	_gait_time = 0.0
	_gait_frame = 0
	_targets_hit.clear()
	_face(direction)
	var clip := "%s_hit%d_%s" % [GAIT_NAMES[variant], stage + 1, DIRECTIONS[facing]]
	art.pause()
	art.animation = clip
	art.frame = 0


func _attack_step(direction: Vector2) -> void:
	var data := _timing()
	var windup: int = data[0]
	var active: int = data[1]
	var total: int = data[2]
	var reach: float = data[3]
	var half_angle: float = deg_to_rad(data[4])
	var drive: float = data[6]
	var contact := age >= windup and age < windup + active
	var drive_scale := 0.0
	if age < windup:
		phase = "前摇"
		drive_scale = (0.61 if variant == Gait.RUSH else 0.34) * (1.0 - float(age) / windup)
		art.frame = 0
	elif contact:
		phase = "命中"
		drive_scale = lerpf(1.0, 0.38, float(age - windup) / active)
		art.frame = 1
	else:
		var follow_through := roundi((total - windup - active) * 0.58)
		phase = "后摇"
		art.frame = 2 if age < windup + active + follow_through else 3
	velocity = look * drive * drive_scale
	if age >= total - 6:
		velocity += direction * walk_speed * 0.40
	_speed = velocity.length()
	if velocity != Vector2.ZERO:
		_coast = velocity.normalized()
	move_and_slide()
	if age == windup - 2:
		_play_sound(sound, SWISHES[stage], 1.0)
	if age == windup:
		swung.emit(global_position, look, reach, half_angle, stage + 1, variant == Gait.RUSH)
	if contact:
		_find_hits(reach, half_angle, data[5])
		if _targets_hit.is_empty() and not _wall_hit:
			_find_wall_impact(reach, half_angle)
	age += 1


func _find_hits(reach: float, half_angle: float, damage: int) -> void:
	var hit_any := false
	for target in get_tree().get_nodes_in_group("feel_targets"):
		if _targets_hit.has(target):
			continue
		var offset: Vector2 = target.global_position - global_position
		var distance := offset.length()
		if distance > reach + target.hit_radius:
			continue
		var angle := absf(look.angle_to(offset))
		if angle > half_angle + asin(minf(1.0, target.hit_radius / maxf(distance, 1.0))):
			continue
		if _blocked_by_wall(target.global_position):
			continue
		_targets_hit[target] = true
		hit_any = true
		target.receive_hit(look, stage + 1)
		connected.emit(target.global_position - Vector2(0, 30), look, damage, stage + 1)
	if hit_any:
		_freeze = 6 if stage == 2 else (4 if variant == Gait.RUSH else 3)


func _blocked_by_wall(point: Vector2) -> bool:
	return not _wall_at(point).is_empty()


func _wall_at(point: Vector2) -> Dictionary:
	var query := PhysicsRayQueryParameters2D.create(global_position, point, 1)
	return get_world_2d().direct_space_state.intersect_ray(query)


func _find_wall_impact(reach: float, half_angle: float) -> void:
	for fraction in [0.0, -0.4, 0.4, -0.8, 0.8]:
		var ray := look.rotated(half_angle * float(fraction))
		var hit := _wall_at(global_position + ray * reach)
		if hit.is_empty():
			continue
		_wall_hit = true
		_freeze = 4 if stage == 2 else 2
		wall_sound.global_position = hit.position
		_play_sound(wall_sound, STONE_IMPACT, 1.03 - 0.10 * stage)
		struck_wall.emit(hit.position - Vector2(0, 21), ray, stage + 1)
		return


func take_hit(from: Vector2) -> void:
	if hurt_ticks > 0:
		return
	_hurt_direction = (global_position - from).normalized()
	_face(-_hurt_direction)
	stage = -1
	phase = "受击"
	_pressed = false
	_buffer = false
	_freeze = 0
	_speed = 0.0
	gait = Gait.IDLE
	_gait_frame = 0
	_gait_time = 0.0
	hurt_ticks = HURT_TICKS
	sound.stop()
	step_sound.stop()
	art.animation = "hurt_%s" % DIRECTIONS[facing]
	art.frame = 0
	art.modulate = Color("#f0a09a")
	_play_sound(hurt_sound, HURT_SOUND, 1.0)


func _hurt_step() -> void:
	_pressed = false
	hurt_ticks -= 1
	art.frame = mini(2, floori((HURT_TICKS - hurt_ticks) / 6.0))
	velocity = _hurt_direction * (170.0 * maxf(float(hurt_ticks - 10) / 7.0, 0.0))
	move_and_slide()
	if hurt_ticks == 12:
		art.modulate = Color.WHITE
	if hurt_ticks == 0:
		phase = ""
		_show_gait()


func _play_sound(channel: AudioStreamPlayer2D, stream: AudioStreamWAV, pitch: float) -> void:
	channel.stream = stream
	channel.pitch_scale = pitch
	channel.play()
