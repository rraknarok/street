extends Node2D
class_name StreetPedestrian
## Route motion is independent of the visual child and its sprite format.

@export var route: Path2D
@export var role: StringName = &"civilian"
@export_range(0.0, 1.0, 0.001) var initial_progress := 0.0
@export_range(0.0, 150.0, 1.0) var speed := 43.0
@export var outfit := Color("#a36243")
@export var complexion := Color("#ad7356")
@export var trousers := Color("#374447")
@export_range(0, 3) var accessory := 0
@export var custom_look: SpriteFrames

var walking_rate := 1.0
var _distance := 0.0
var _facing := 1.0
var _route_length := 0.0
@onready var _visual := $Appearance


func _ready() -> void:
	if route != null and route.curve != null:
		_route_length = route.curve.get_baked_length()
	_distance = _route_length * initial_progress
	_visual.configure(outfit, complexion, trousers, accessory)
	_visual.set_look(custom_look)
	_place()


func set_visual_theme(visual_theme: StreetDioramaTheme) -> void:
	var frames := custom_look
	if frames == null:
		frames = visual_theme.actor_looks.get(role)
	_visual.set_look(frames)


func _physics_process(delta: float) -> void:
	var stride := speed * walking_rate if _route_length > 0.0 else 0.0
	if stride > 0.0:
		_distance = fposmod(_distance + stride * delta, _route_length)
		_place()
	_visual.animate_walk(stride, _facing, delta)


func _place() -> void:
	if _route_length <= 0.0:
		return
	var curve := route.curve
	var at := route.to_global(curve.sample_baked(_distance, true))
	var ahead := route.to_global(curve.sample_baked(fposmod(_distance + 3.0, _route_length), true))
	global_position = at
	var horizontal := ahead.x - at.x
	if absf(horizontal) > 0.3:
		_facing = signf(horizontal)
