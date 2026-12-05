extends Node2D

var _phase := 0.0
var _facing := 1.0
var _moving := false
var _outfit := Color.WHITE
var _skin := Color.WHITE
var _trousers := Color.WHITE
var _accessory := 0
const HAIR := Color("#3d332c")
@onready var _sprite: AnimatedSprite2D = $Sprites


func configure(outfit: Color, complexion: Color, trousers: Color, accessory: int) -> void:
	_outfit = outfit
	_skin = complexion
	_trousers = trousers
	_accessory = accessory
	queue_redraw()


func set_look(frames: SpriteFrames) -> void:
	_sprite.visible = (frames != null and frames.has_animation(&"walk")
		and frames.get_frame_count(&"walk") > 0)
	_sprite.sprite_frames = frames
	if _sprite.visible:
		var frame := frames.get_frame_texture(&"walk", 0)
		var native_height := float(frame.get_height()) if frame != null else 37.0
		_sprite.scale = Vector2.ONE * (37.0 / maxf(native_height, 1.0))
		_sprite.position.y = -18.5
		_sprite.play(&"walk")
	queue_redraw()


func animate_walk(stride: float, facing: float, delta: float) -> void:
	var was_moving := _moving
	_moving = stride > 0.0
	_facing = facing
	if _sprite.visible:
		_sprite.flip_h = facing < 0.0
		if _moving:
			_sprite.play(&"walk")
			_sprite.speed_scale = stride / 43.0
		elif _sprite.sprite_frames.has_animation(&"idle") and _sprite.sprite_frames.get_frame_count(&"idle") > 0:
			_sprite.play(&"idle")
			_sprite.speed_scale = 1.0
		else:
			_sprite.pause()
		return
	if _moving:
		_phase = fposmod(_phase + stride * TAU * delta / 24.0, TAU)
	if _moving or was_moving:
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(1, 0), 0, Vector2(1, 0.31))
	draw_circle(Vector2.ZERO, 9, Color(0.17, 0.19, 0.17, 0.34), true, -1, true)
	if _sprite.visible:
		return

	var stride := sin(_phase) if _moving else 0.0
	var bounce := absf(stride) * 1.7
	draw_set_transform(Vector2.ZERO, 0, Vector2(_facing, 1))

	var hip := Vector2(0, -15 - bounce)
	for leg in [-1.0, 1.0]:
		var swing: float = leg * stride
		var knee := Vector2(swing * 3.8, -8 - bounce)
		var foot := Vector2(swing * 7.0 + (leg * 1.5), -1 - maxf(0, -swing) * 3.5)
		var cloth := _trousers.darkened(0.17) if leg < 0 else _trousers
		draw_polyline(PackedVector2Array([hip, knee, foot]), cloth, 3.6, true)
		draw_line(foot - Vector2(1, 0), foot + Vector2(2.6, 0), HAIR, 2.6, true)

	var shoulder := Vector2(1, -26 - bounce)
	var back_hand := Vector2(stride * 4, -16 - bounce)
	draw_line(shoulder, back_hand, _outfit.darkened(0.26), 3.7, true)
	draw_colored_polygon(PackedVector2Array([shoulder + Vector2(-4, -1), shoulder + Vector2(3.9, -1),
		hip + Vector2(4.0, 0), hip + Vector2(-4.9, 0)]), _outfit)
	draw_line(shoulder + Vector2(1, 0), hip + Vector2(2, -1), _outfit.lightened(0.21), 1.4, true)

	var head := Vector2(1, -32 - bounce)
	draw_circle(head, 4.6, _skin, true, -1, true)
	draw_circle(head + Vector2(3.5, 0.5), 1.15, _skin, true, -1, true)
	draw_arc(head + Vector2(-0.5, -0.25), 4, PI * 0.8, TAU - 0.1, 12, HAIR, 2.3, true)
	if _accessory == 1:
		draw_line(head + Vector2(-5.5, -2), head + Vector2(6.5, -2), _trousers, 2.2, true)
		draw_rect(Rect2(head + Vector2(-4, -6), Vector2(7, 4)), _trousers)
	elif _accessory == 2:
		draw_line(shoulder + Vector2(-2, 0), hip + Vector2(-5, -1), HAIR, 1.6, true)
		draw_rect(Rect2(hip + Vector2(-8, -7), Vector2(6, 8)), Color("#d0a174"))

	var hand := Vector2(2 - stride * 4.8, -16 + absf(stride) - bounce)
	draw_line(shoulder + Vector2(-1.4, 1.8), hand, _outfit.darkened(0.14), 3.3, true)
	draw_circle(hand, 1.45, _skin, true, -1, true)
	if _accessory == 3:
		draw_rect(Rect2(hand + Vector2(-1, 1), Vector2(5.3, 6.6)), Color("#ddd3b6"))
