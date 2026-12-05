extends Resource
class_name StreetDioramaTheme
## Null texture slots use the illustrated fallback. Assets use straight alpha.

@export_group("City")
@export var skyline: Texture2D
@export var asphalt: Texture2D
@export var sidewalk: Texture2D
@export var sky_top := Color("#7faba7")
@export var sky_horizon := Color("#f3d9ad")
@export var asphalt_color := Color("#5c6260")
@export var sidewalk_color := Color("#bda88c")

@export_group("Architecture")
## Keys match StreetFacadeSpec.skin_key, for example &"books".
@export var facade_skins: Dictionary[StringName, Texture2D]
@export var window: Texture2D
@export var display_window: Texture2D
@export var door: Texture2D
@export var sign: Texture2D

@export_group("Street Furniture")
@export var tree: Texture2D
@export var lamp: Texture2D
@export var bench: Texture2D
@export var bicycle: Texture2D

@export_group("Actors")
## Keys match StreetPedestrian.role. SpriteFrames should contain a looping walk animation.
@export var actor_looks: Dictionary[StringName, SpriteFrames]

@export_group("Events")
@export var event_overlay: Texture2D

@export_group("Finish")
@export_range(0.0, 1.0, 0.05) var print_finish := 0.8
