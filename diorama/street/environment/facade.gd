extends Node2D

@export var spec: StreetFacadeSpec
var _theme: StreetDioramaTheme
var _rng := RandomNumberGenerator.new()
const INK := Color("#373b39")
const GLASS := Color("#3e5553")
const SHOP_FONT := preload("res://street/themes/shop_sign_font.tres")


func set_visual_theme(value: StreetDioramaTheme) -> void:
	_theme = value
	queue_redraw()


func _draw() -> void:
	if spec == null or _theme == null:
		return
	var width := spec.size.x
	var top := -spec.size.y
	var skin := spec.facade_texture
	if skin == null:
		skin = _theme.facade_skins.get(spec.skin_key)
	if skin != null:
		draw_texture_rect(skin, Rect2(0, top - 38, width, -top + 38), false)
		return

	_rng.seed = String(spec.skin_key).hash()
	draw_rect(Rect2(0, top, width, -top), spec.wall)
	draw_rect(Rect2(width - 7, top, 7, -top), spec.wall.darkened(0.22))
	draw_rect(Rect2(0, top, 2, -top), spec.trim.darkened(0.08))
	for i in range(95):
		var p := Vector2(_rng.randf_range(4, width - 8), _rng.randf_range(top + 6, -70))
		var glint := Color(1, 0.87, 0.66, 0.13) if i % 2 == 0 else Color(0.15, 0.2, 0.15, 0.15)
		draw_rect(Rect2(p, Vector2(_rng.randf_range(2, 11), 1)), glint)

	_draw_roof(width, top)
	var floor_height := (-66.0 - top) / spec.floors
	for floor_index in range(spec.floors):
		var window_height := clampf(floor_height - 19.0, 23.0, 43.0)
		var window_width := minf(24.0, (width - 16.0) / spec.bays - 6.0)
		var y := top + floor_height * floor_index + (floor_height - window_height) * 0.5
		for bay in range(spec.bays):
			var center := width * (bay + 0.5) / spec.bays
			_draw_window(Rect2(center - window_width / 2.0, y, window_width, window_height), bay)
		if floor_index < spec.floors - 1:
			var band_y := top + (floor_index + 1) * floor_height
			draw_rect(Rect2(2, band_y, width - 5, 2), spec.trim.darkened(0.08))
	_draw_shop(width)


func _draw_roof(width: float, y: float) -> void:
	var roof_color := spec.wall.darkened(0.39)
	match spec.roof:
		StreetFacadeSpec.Roof.GABLE:
			var points := PackedVector2Array([Vector2(-2, y), Vector2(width / 2, y - 37), Vector2(width + 2, y)])
			draw_colored_polygon(points, roof_color)
			draw_polyline(points, INK, 3.0, true)
			draw_circle(Vector2(width / 2, y - 12), 6, spec.trim, true, -1, true)
			draw_circle(Vector2(width / 2, y - 12), 4, GLASS, true, -1, true)
		StreetFacadeSpec.Roof.STEPPED:
			draw_rect(Rect2(6, y - 9, width - 12, 10), spec.wall)
			draw_rect(Rect2(15, y - 18, width - 30, 9), spec.wall)
			draw_rect(Rect2(24, y - 28, width - 48, 10), spec.wall)
			draw_rect(Rect2(23, y - 28, width - 46, 3), spec.trim)
			draw_rect(Rect2(width / 2 - 5, y - 19, 10, 9), roof_color)
		StreetFacadeSpec.Roof.MANSARD:
			draw_colored_polygon(PackedVector2Array([Vector2(-2, y), Vector2(9, y - 26),
				Vector2(width - 9, y - 26), Vector2(width + 2, y)]), roof_color)
			for fraction in [0.28, 0.71]:
				var x: float = width * fraction
				draw_rect(Rect2(x - 6, y - 18, 12, 15), spec.trim)
				draw_rect(Rect2(x - 4, y - 15, 8, 11), GLASS)
		StreetFacadeSpec.Roof.TERRACE:
			draw_rect(Rect2(8, y - 15, width - 16, 2), INK)
			for x in range(8, int(width) - 7, 8):
				draw_rect(Rect2(x, y - 15, 1, 15), INK)
			draw_rect(Rect2(width - 29, y - 31, 16, 16), roof_color)
			draw_rect(Rect2(width - 33, y - 33, 23, 3), INK)
		_:
			draw_rect(Rect2(width - 26, y - 19, 12, 19), roof_color)
			draw_rect(Rect2(width - 28, y - 20, 16, 4), INK)
	draw_rect(Rect2(0, y, width, 5), roof_color)
	draw_rect(Rect2(-1, y + 5, width + 2, 3), spec.trim)


func _draw_window(box: Rect2, bay: int) -> void:
	if _theme.window != null:
		draw_texture_rect(_theme.window, box, false)
		return
	draw_rect(box.grow(2), spec.trim.lightened(0.12))
	draw_rect(box, INK)
	var inside := box.grow(-2)
	draw_rect(inside, GLASS.lightened(_rng.randf_range(-0.07, 0.15)))
	if _rng.randf() < 0.23:
		draw_rect(Rect2(inside.position, Vector2(inside.size.x, 8)), Color("#c9af81"))
	draw_line(inside.position + Vector2(inside.size.x - 2, 2),
		inside.position + Vector2(2, inside.size.y * 0.66), Color("#83938a"), 1.0, true)
	var x := box.get_center().x
	draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y), spec.trim.darkened(0.28))
	draw_rect(Rect2(box.position.x, box.position.y + box.size.y * 0.42, box.size.x, 1), INK)
	draw_rect(Rect2(box.position.x - 4, box.end.y, box.size.x + 8, 3), spec.trim)
	if spec.balconies:
		draw_rect(Rect2(box.position.x - 5, box.end.y - 11, box.size.x + 10, 2), INK)
		for bar in range(5):
			var bar_x := box.position.x - 4 + bar * (box.size.x + 8) / 4
			draw_rect(Rect2(bar_x, box.end.y - 10, 1, 11), INK)
	elif bay == 0 and _rng.randf() < 0.35:
		draw_rect(Rect2(box.position.x + 2, box.end.y - 3, box.size.x - 4, 4), Color("#935a42"))
		for leaf in range(5):
			draw_circle(Vector2(box.position.x + 3 + leaf * (box.size.x - 6) / 4, box.end.y - 4),
				2.5, Color("#687456"), true, -1, true)


func _draw_shop(width: float) -> void:
	var paint := spec.wall.darkened(0.42)
	draw_rect(Rect2(2, -65, width - 8, 64), spec.trim.darkened(0.15))
	draw_rect(Rect2(4, -62, width - 12, 55), paint)
	draw_rect(Rect2(0, -7, width, 7), INK)
	draw_rect(Rect2(0, -66, width, 3), spec.trim.lightened(0.1))

	var door := Rect2(width - 28, -43, 19, 38)
	if _theme.door != null:
		draw_texture_rect(_theme.door, door, false)
	else:
		draw_rect(door, INK)
		draw_rect(Rect2(door.position + Vector2(3, 3), Vector2(13, 22)), GLASS)
		draw_rect(Rect2(door.position + Vector2(3, 28), Vector2(13, 7)), paint.lightened(0.14))
		draw_circle(door.position + Vector2(15, 25), 1.2, Color("#e8c98c"))

	var display := Rect2(8, -42, width - 40, 31)
	_draw_display(display)
	if spec.awning:
		_draw_awning(width, paint)

	var sign_box := Rect2(6, -61, width - 17, 14)
	if _theme.sign != null:
		draw_texture_rect(_theme.sign, sign_box, false)
	else:
		draw_rect(sign_box, paint.darkened(0.27))
		draw_rect(sign_box.grow(-1), spec.trim.darkened(0.24), false, 1)
		draw_string(SHOP_FONT, sign_box.position + Vector2(0, 10), spec.storefront,
			HORIZONTAL_ALIGNMENT_CENTER, sign_box.size.x, 9, Color("#f4ddae"))


func _draw_display(display: Rect2) -> void:
	if _theme.display_window != null:
		draw_texture_rect(_theme.display_window, display, false)
		return
	draw_rect(display.grow(2), spec.trim.darkened(0.28))
	draw_rect(display, GLASS.darkened(0.13))
	draw_rect(Rect2(display.position + Vector2(2, 15), Vector2(display.size.x - 4, 14)), GLASS)
	for item in range(5):
		var shelf_x := display.position.x + 4 + item * (display.size.x - 10) / 5
		var height := _rng.randf_range(3, 12)
		draw_rect(Rect2(shelf_x, display.end.y - 4 - height, 4, height), spec.trim.darkened(_rng.randf_range(0.2, 0.48)))
	draw_line(Vector2(display.get_center().x, -42), Vector2(display.get_center().x, -11), INK, 2.0)
	draw_line(Vector2(display.position.x + 3, -38), Vector2(display.end.x - 3, -38), Color("#6c837b"))


func _draw_awning(width: float, paint: Color) -> void:
	var span := width - 36
	for stripe in range(8):
		var x := 6 + span * stripe / 8
		var step := span / 8
		var fabric := spec.trim.lightened(0.18) if stripe % 2 == 0 else paint.lightened(0.22)
		draw_colored_polygon(PackedVector2Array([Vector2(x, -46), Vector2(x + step, -46),
			Vector2(x + step - 3, -37), Vector2(x - 3, -37)]), fabric)
		draw_rect(Rect2(x - 3, -37, step, 3), fabric.darkened(0.22))
