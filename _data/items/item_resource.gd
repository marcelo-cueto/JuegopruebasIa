## Recurso base para todos los items del juego.
class_name ItemResource
extends Resource

enum ItemType {
	WEAPON = 0,
	ARMOR = 1,
	HELMET = 2,
	GLOVES = 3,
	ACCESSORY = 4,
	CONSUMABLE = 5,
}

@export var item_id: String = ""
@export var item_name: String = ""
@export var description: String = ""
@export var item_type: int = 0
@export var tier: int = 0
@export var icon_path: String = ""
@export var model_path: String = ""
@export var stackable: bool = false
@export var max_stack: int = 1

## Stats que otorga al equiparse (solo equipo, no consumibles).
## Formato: { "max_hp": 50.0, "fuerza": 5.0, ... }
@export var stat_bonuses: Dictionary = {}

## Para consumibles: cuanto cura / restaura.
@export var heal_amount: float = 0.0
@export var sa_restore: float = 0.0
@export var vol_restore: float = 0.0

func get_tier_name() -> String:
	match tier:
		0: return "Comun"
		1: return "Poco Comun"
		2: return "Raro"
		3: return "Epico"
		4: return "Legendario"
	return "Desconocido"

func get_type_name() -> String:
	match item_type:
		0: return "Arma"
		1: return "Armadura"
		2: return "Casco"
		3: return "Guantes"
		4: return "Accesorio"
		5: return "Consumible"
	return "Desconocido"

func get_color() -> Color:
	match tier:
		0: return Color.LIGHT_GRAY
		1: return Color.GREEN
		2: return Color.DODGER_BLUE
		3: return Color.PURPLE
		4: return Color.ORANGE
	return Color.WHITE
