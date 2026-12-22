## Recurso que define los datos de una habilidad/hechizo.
class_name AbilityResource
extends Resource

enum EffectType {
	PROJECTILE = 0,
	DOT = 1,
	BUFF_DEFENSE = 2,
	BUFF_SPEED = 3,
	SHIELD = 4,
	FREEZE = 5,
	WALL = 6,
	AOE = 7,
}

@export var ability_name: String = ""
@export var description: String = ""
@export var lineage: int = 0
@export var cost_sa: float = 0.0
@export var cost_vol: float = 0.0
@export var cooldown: float = 0.0
@export var postura_cost: float = 5.0
@export var damage_multiplier: float = 1.0
@export var cast_time: float = 0.0
@export var ability_range: float = 20.0
@export var effect_type: int = 0
@export var effect_duration: float = 0.0
@export var effect_value: float = 0.0
