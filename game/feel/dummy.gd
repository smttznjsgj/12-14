extends StaticBody2D

const RIM := Color("#262b30")
const WOOD := Color("#ac9072")
const FELT := Color("#d0b798")
const RED := Color("#9c5753")
const STEEL := Color("#a5b2ba")
const DARK_STEEL := Color("#486671")
const WOOD_HIT := preload("res://audio/player_feel/hit_wood.wav")
const METAL_HIT := preload("res://audio/player_feel/hit_metal.wav")

@export var hit_radius := 18.0
@export var metal_plate := false
@onready var impact_audio: AudioStreamPlayer2D = $Impact
var _reaction := 0.0
var _push := Vector2.ZERO
var _jolt := 0.0


func _ready() -> void:
	impact_audio.stream = METAL_HIT if metal_plate else WOOD_HIT


func receive_hit(direction: Vector2, stage: int) -> void:
	_reaction = 0.24
	_push = direction
	_jolt = 5.0 + stage * 2.0
	impact_audio.pitch_scale = 1.10 - stage * 0.085
	impact_audio.play()
	queue_redraw()


func _process(delta: float) -> void:
	if _reaction > 0.0:
		_reaction = maxf(_reaction - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 25.0, Color(0.07, 0.10, 0.12, 0.43), true, -1.0, true)
	var ring := PackedVector2Array()
	for index in range(25):
		ring.append(Vector2.RIGHT.rotated(float(index) * TAU / 24.0) * 23.0)
	draw_polyline(ring, Color("#96a8a2"), 1.1, true)
	var kick := sin(_reaction * 34.0) * (_reaction / 0.24) * _jolt
	var axle := Vector2(0, -36) + _push * kick
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(0, -2), axle, RIM, 10.0, true)
	draw_line(Vector2(0, -2), axle, WOOD, 5.0, true)
	draw_circle(axle, 24.0, RIM, true, -1.0, true)
	var surface := STEEL if metal_plate else FELT
	var rings := DARK_STEEL if metal_plate else RED
	draw_circle(axle, 21.0, surface if _reaction < 0.18 else surface.lightened(0.42), true, -1.0, true)
	draw_circle(axle, 15.0, rings, false, 3.0, true)
	draw_circle(axle, 7.0, rings, false, 2.0, true)
	draw_circle(axle, 2.0, RIM, true, -1.0, true)
	for nail in [Vector2(-14, -14), Vector2(14, 14)]:
		draw_circle(axle + nail, 1.6, RIM, true, -1.0, true)
