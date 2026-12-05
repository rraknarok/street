extends Node2D

@export var facades: Array[StreetFacadeSpec]
const FACADE := preload("res://street/environment/facade.tscn")


func _ready() -> void:
	for spec in facades:
		if spec == null:
			continue
		var facade := FACADE.instantiate()
		facade.name = spec.skin_key
		facade.spec = spec
		facade.position = spec.position
		add_child(facade)


func set_visual_theme(value: StreetDioramaTheme) -> void:
	for facade in get_children():
		facade.set_visual_theme(value)
