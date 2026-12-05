extends Node2D

enum Kind { TREE, LAMP, BENCH, BICYCLE, NEWS, CHALKBOARD }
@export var kind := Kind.TREE
@export var variant := 0
@export var custom_texture: Texture2D
var _theme: StreetDioramaTheme
const INK := Color("#394642")
const CREAM := Color("#ddc8a1")


func set_visual_theme(value: StreetDioramaTheme) -> void:
	_theme = value
	queue_redraw()


func _draw() -> void:
	if _theme == null:
		return
	var textures := [_theme.tree, _theme.lamp, _theme.bench, _theme.bicycle, null, null]
	var bounds := [Rect2(-63, -148, 126, 151), Rect2(-9, -97, 39, 98),
		Rect2(-29, -24, 58, 25), Rect2(-21, -25, 42, 28),
		Rect2(-11, -31, 22, 33), Rect2(-11, -20, 22, 21)]
	var texture: Texture2D = custom_texture if custom_texture != null else textures[kind]
	if texture != null:
		draw_texture_rect(texture, bounds[kind], false)
		return
	match kind:
		Kind.TREE:
			_draw_tree()
		Kind.LAMP:
			_draw_lamp()
		Kind.BENCH:
			_draw_bench()
		Kind.BICYCLE:
			_draw_bicycle()
		Kind.NEWS:
			draw_rect(Rect2(-10, -27, 20, 27), Color("#864835"))
			draw_rect(Rect2(-12, -28, 24, 4), Color("#b4694a"))
			draw_rect(Rect2(-6, -20, 12, 11), INK)
			draw_rect(Rect2(-5, -19, 10, 8), CREAM)
			for y in [-17, -15, -13]:
				draw_line(Vector2(-4, y), Vector2(3, y), Color("#8d7c63"))
		Kind.CHALKBOARD:
			draw_colored_polygon(PackedVector2Array([Vector2(-10, 0), Vector2(-7, -23),
				Vector2(7, -23), Vector2(10, 0)]), Color("#775642"))
			draw_rect(Rect2(-6, -21, 12, 16), INK)
			for y in [-17, -14, -11]:
				draw_line(Vector2(-4, y), Vector2(4, y), CREAM.darkened(0.14))


func _draw_tree() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 185 + variant
	draw_set_transform(Vector2(9, -1), 0, Vector2(1, 0.23))
	draw_circle(Vector2.ZERO, 29, Color(0.2, 0.23, 0.18, 0.26), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-24, -4, 48, 8), Color("#827d62"))
	draw_rect(Rect2(-19, -3, 38, 6), Color("#5f614d"))
	draw_line(Vector2(0, 0), Vector2(4, -93), Color("#605044"), 7.0, true)
	draw_line(Vector2(2, -39), Vector2(-21, -89), Color("#605044"), 4.0, true)
	draw_line(Vector2(3, -53), Vector2(31, -96), Color("#605044"), 4.0, true)
	draw_line(Vector2(-2, -3), Vector2(2, -77), Color("#927456"), 2.0, true)
	var leaves := Color("#626f4d").lerp(Color("#a47e48"), (variant % 4) * 0.23)
	for cluster in range(24):
		var at := Vector2(rng.randf_range(-38, 40), rng.randf_range(-124, -68))
		var size := rng.randf_range(10, 22)
		draw_circle(at + Vector2(2, 3), size, leaves.darkened(0.24), true, -1, true)
		draw_circle(at, size - 1, leaves.lightened(rng.randf_range(-0.11, 0.19)), true, -1, true)
		for leaf in range(5):
			var glint := Vector2.from_angle(rng.randf_range(0, TAU)) * rng.randf_range(3, size - 3)
			draw_rect(Rect2(at + glint, Vector2(rng.randf_range(2, 5), 1.3)), leaves.lightened(0.27))


func _draw_lamp() -> void:
	draw_rect(Rect2(-4, -5, 8, 5), INK.darkened(0.17))
	draw_line(Vector2.ZERO, Vector2(0, -82), INK, 4.0)
	draw_line(Vector2(-1, -8), Vector2(-1, -81), Color("#718075"))
	draw_polyline(PackedVector2Array([Vector2(0, -79), Vector2(1, -87),
		Vector2(7, -91), Vector2(18, -91), Vector2(21, -86)]), INK, 2.6, true)
	draw_colored_polygon(PackedVector2Array([Vector2(15, -86), Vector2(25, -86),
		Vector2(23, -77), Vector2(17, -77)]), Color("#ead49c"))
	draw_line(Vector2(14, -86), Vector2(26, -86), INK, 2.0)
	draw_line(Vector2(16, -77), Vector2(24, -77), INK, 1.6)


func _draw_bench() -> void:
	for x in [-20, 20]:
		draw_line(Vector2(x, 0), Vector2(x, -15), INK, 3.0, true)
	for y in [-19, -15]:
		draw_rect(Rect2(-27, y, 54, 3), Color("#986848"))
	draw_rect(Rect2(-27, -9, 54, 4), Color("#ae7950"))
	draw_line(Vector2(-26, -5), Vector2(27, -5), INK, 1.7)


func _draw_bicycle() -> void:
	var rear := Vector2(-12, -8)
	var front := Vector2(12, -8)
	for hub in [rear, front]:
		draw_arc(hub, 8, 0, TAU, 20, INK, 1.5, true)
		draw_line(hub + Vector2(-7, 0), hub + Vector2(7, 0), Color("#888b76"))
		draw_line(hub + Vector2(0, -7), hub + Vector2(0, 7), Color("#888b76"))
	var seat := Vector2(-6, -20)
	var crank := Vector2(0, -8)
	var fork := Vector2(7, -18)
	draw_polyline(PackedVector2Array([rear, seat, fork, crank, seat, rear, crank]),
		Color("#a45b45"), 2.0, true)
	draw_line(front, Vector2(5, -24), INK, 1.6, true)
	draw_line(Vector2(3, -24), Vector2(9, -24), INK, 1.6, true)
	draw_line(seat + Vector2(-4, 0), seat + Vector2(3, 0), INK, 2.0, true)
