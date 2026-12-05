extends Control
class_name StreetDiorama
## Fixed world coordinates. The presentation fits the entire frame to its parent.

signal event_added(instance: Node)

@export var visual_theme: StreetDioramaTheme = preload("res://street/themes/mirador.tres")
@export var state: StreetDioramaState = StreetDioramaState.new()
@onready var _stage: Node2D = $Frame/CoreFrame/Stage
@onready var _actors: Node2D = $Frame/CoreFrame/Stage/Depth/Pedestrians
@onready var _events: Node2D = $Frame/Stage/Events


func _ready() -> void:
	$Frame/Stage/Core.texture = $Frame/CoreFrame.get_texture()
	$Picture.texture = $Frame.get_texture()
	apply_visual_theme(visual_theme)
	bind_state(state)


func apply_visual_theme(next_theme: StreetDioramaTheme) -> void:
	visual_theme = next_theme if next_theme != null else StreetDioramaTheme.new()
	if not is_node_ready():
		return
	_stage.get_node("Sky").set_visual_theme(visual_theme)
	_stage.get_node("Street").set_visual_theme(visual_theme)
	_stage.get_node("Buildings").set_visual_theme(visual_theme)
	for prop in _stage.get_node("Depth/Furniture").get_children():
		prop.set_visual_theme(visual_theme)
	for actor in _actors.get_children():
		actor.set_visual_theme(visual_theme)
	_stage.get_node("Overlay").texture = visual_theme.event_overlay
	_stage.get_node("Finish").material.set_shader_parameter(&"strength", visual_theme.print_finish)


func bind_state(next_state: StreetDioramaState) -> void:
	if state != null and state.changed.is_connected(_update_walkers):
		state.changed.disconnect(_update_walkers)
	state = next_state if next_state != null else StreetDioramaState.new()
	if is_node_ready():
		state.changed.connect(_update_walkers)
		_update_walkers()


func add_event(event_scene: PackedScene, at := Vector2.ZERO) -> Node:
	if event_scene == null or not is_node_ready():
		return null
	var instance := event_scene.instantiate()
	if instance is Node2D:
		instance.position = at
	_events.add_child(instance)
	event_added.emit(instance)
	return instance


func _update_walkers() -> void:
	for actor in _actors.get_children():
		actor.walking_rate = state.walking_rate
