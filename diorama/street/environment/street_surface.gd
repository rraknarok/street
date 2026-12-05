extends Node2D

const WIDTH := 1440
const FAR_CURB := 624
const NEAR_CURB := 756
const CROSSING := 879
var _theme: StreetDioramaTheme


func set_visual_theme(value: StreetDioramaTheme) -> void:
	_theme = value
	queue_redraw()


func _draw() -> void:
	if _theme == null:
		return
	_pave(Rect2(0, 568, WIDTH, FAR_CURB - 568), 39, 13)
	_pave(Rect2(0, NEAR_CURB, WIDTH, 900 - NEAR_CURB), 70, 22)
	_road()
	_curb(FAR_CURB, false)
	_curb(NEAR_CURB, true)


func _pave(area: Rect2, block_width: int, row_height: int) -> void:
	if _theme.sidewalk != null:
		draw_texture_rect(_theme.sidewalk, area, true)
		return
	draw_rect(area, _theme.sidewalk_color.darkened(0.13))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(area.position.y)
	var y := int(area.position.y)
	var row := 0
	while y < area.end.y:
		var x := -block_width / 2 if row % 2 == 0 else 0
		while x < WIDTH:
			var paver := _theme.sidewalk_color.lightened(rng.randf_range(-0.07, 0.10))
			draw_rect(Rect2(x + 1, y + 1, block_width - 1, minf(row_height - 1, area.end.y - y - 1)), paver)
			draw_line(Vector2(x + 2, y + 2), Vector2(x + block_width - 2, y + 2), paver.lightened(0.15))
			x += block_width
		y += row_height
		row += 1


func _road() -> void:
	var bed := Rect2(0, FAR_CURB, WIDTH, NEAR_CURB - FAR_CURB)
	if _theme.asphalt != null:
		draw_texture_rect(_theme.asphalt, bed, true)
	else:
		draw_rect(bed, _theme.asphalt_color)
		var rng := RandomNumberGenerator.new()
		rng.seed = 193
		for speckle in range(1100):
			var point := Vector2(rng.randf_range(0, WIDTH), rng.randf_range(FAR_CURB + 7, NEAR_CURB - 3))
			var dust := Color(0.91, 0.77, 0.59, rng.randf_range(0.04, 0.22))
			draw_rect(Rect2(point, Vector2(rng.randf_range(1, 4), 1)), dust)
	draw_rect(Rect2(0, FAR_CURB, WIDTH, 12), Color(0.17, 0.20, 0.18, 0.22))
	draw_rect(Rect2(0, NEAR_CURB - 3, WIDTH, 3), Color("#454b47"))

	var paint := Color("#bbb393")
	for x in range(22, WIDTH, 87):
		if absf(x - CROSSING) > 88:
			draw_rect(Rect2(x, 688, 34, 3), paint.darkened(0.13))
	for stripe in range(7):
		var x := CROSSING - 43 + stripe * 14
		draw_colored_polygon(PackedVector2Array([Vector2(x, FAR_CURB + 10), Vector2(x + 7, FAR_CURB + 10),
			Vector2(x + 12, NEAR_CURB - 7), Vector2(x + 2, NEAR_CURB - 7)]), paint)

	for x in [333, 1175]:
		draw_set_transform(Vector2(x, 707), 0, Vector2(1, 0.48))
		draw_circle(Vector2.ZERO, 14, Color("#4a504d"), true, -1, true)
		draw_arc(Vector2.ZERO, 11, 0, TAU, 28, Color("#818274"), 1.5, true)
		for offset in [-5, 0, 5]:
			draw_line(Vector2(-7, offset), Vector2(7, offset), Color("#6a7167"))
	draw_set_transform(Vector2.ZERO)


func _curb(y: float, near: bool) -> void:
	var face := Color("#d1bd9b") if near else Color("#ad997e")
	draw_rect(Rect2(0, y - 3, WIDTH, 8), face.darkened(0.34))
	for x in range(0, WIDTH, 36):
		draw_rect(Rect2(x, y - 3, 35, 4), face)
		draw_rect(Rect2(x + 1, y - 3, 34, 1), face.lightened(0.18))
	for x in [254, 655, 1106, 1346]:
		draw_rect(Rect2(x, y + 5, 23, 4), Color("#4c5149"))
		for slot in range(5):
			draw_rect(Rect2(x + slot * 4 + 2, y + 5, 1, 4), Color("#9d9a83"))
