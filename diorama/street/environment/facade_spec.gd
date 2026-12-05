extends Resource
class_name StreetFacadeSpec
## Position is the facade's lower left corner in stage coordinates.

enum Roof { CORNICE, GABLE, STEPPED, MANSARD, TERRACE }

@export var skin_key: StringName
@export var position := Vector2.ZERO
@export var size := Vector2(90, 170)
@export var wall := Color("#b97954")
@export var trim := Color("#e6bf8b")
@export var roof := Roof.CORNICE
@export_range(1, 5) var floors := 2
@export_range(1, 5) var bays := 3
@export var storefront: String
@export var awning := false
@export var balconies := false
@export var facade_texture: Texture2D
