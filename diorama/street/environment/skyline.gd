extends Node2D

var _theme: StreetDioramaTheme
const SIZE := Vector2(1440, 610)


func set_visual_theme(value: StreetDioramaTheme) -> void:
	_theme = value
	queue_redraw()


func _draw() -> void:
	if _theme == null:
		return
	if _theme.skyline != null:
		draw_texture_rect(_theme.skyline, Rect2(Vector2.ZERO, SIZE), false)
		return
	for band in range(110):
		var gradient := minf(band / 87.0, 1.0)
		draw_rect(Rect2(0, band * 6, SIZE.x, 6), _theme.sky_top.lerp(_theme.sky_horizon, gradient))
	draw_circle(Vector2(1083, 158), 67, Color("#e6c994"), true, -1, true)
	draw_circle(Vector2(1083, 158), 55, Color("#f2dcb0"), true, -1, true)
	_cloud(Vector2(115, 145), 1.2)
	_cloud(Vector2(565, 90), 0.68)
	_cloud(Vector2(1050, 199), 0.84)
	_cloud(Vector2(1233, 111), 0.46)

	var ridge := PackedVector2Array([
		Vector2(0, 281), Vector2(92, 245), Vector2(183, 255), Vector2(241, 230),
		Vector2(318, 256), Vector2(427, 291), Vector2(510, 295), Vector2(600, 319),
		Vector2(720, 331), Vector2(812, 308), Vector2(905, 261), Vector2(971, 279),
		Vector2(1102, 224), Vector2(1198, 262), Vector2(1300, 242), Vector2(1440, 276),
		Vector2(1440, 560), Vector2(0, 560)])
	draw_colored_polygon(ridge, Color("#9ca99b"))
	_draw_distant_blocks(31, 400, 322, Color("#859b92"))
	_draw_distant_blocks(72, 449, 356, Color("#6f8b83"))


func _cloud(at: Vector2, size: float) -> void:
	var ivory := Color(0.99, 0.91, 0.75, 0.31)
	var shapes := [Rect2(0, 3, 182, 5), Rect2(21, -4, 126, 7), Rect2(48, -10, 85, 6),
		Rect2(66, -14, 38, 4), Rect2(144, 12, 71, 2), Rect2(-18, 12, 113, 2)]
	for outline in shapes:
		draw_rect(Rect2(at + outline.position * size, outline.size * size), ivory)


func _draw_distant_blocks(seed_value: int, ground: float, roofline: float, wall: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := -18.0
	while x < SIZE.x:
		var width := rng.randf_range(19, 54)
		var y := roofline + rng.randf_range(-32, 35)
		draw_rect(Rect2(x, y, width, ground - y), wall)
		draw_rect(Rect2(x + 3, y - 3, width - 6, 3), wall.darkened(0.08))
		if rng.randf() < 0.18:
			draw_rect(Rect2(x + 7, y - 22, 3, 20), wall)
			draw_rect(Rect2(x + 3, y - 19, 12, 1), wall)
		for window_y in range(int(y) + 10, int(ground), 14):
			for window_x in range(int(x) + 6, int(x + width) - 4, 10):
				draw_rect(Rect2(window_x, window_y, 3, 5), wall.darkened(0.16))
		x += width + rng.randf_range(1, 5)
