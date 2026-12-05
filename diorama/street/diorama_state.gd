extends Resource
class_name StreetDioramaState
## Minimal shared state. Future scenes can subscribe to Resource.changed.

@export_range(0.0, 2.0, 0.05) var walking_rate := 1.0:
	set(value):
		walking_rate = clampf(value, 0.0, 2.0)
		emit_changed()
