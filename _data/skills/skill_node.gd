## Un nodo en el arbol de habilidades.
class_name SkillNode
extends Resource

enum Branch {
	KAN = 0,
	VVIR = 1,
	MESTIZO = 2,
}

@export var skill_id: String = ""
@export var skill_name: String = ""
@export var description: String = ""
@export var branch: int = 0
@export var cost: int = 1
@export var requires: Array[String] = []
@export var level: int = 0

## Bonificadores que otorga: { "sa_regen": 0.5, "dot_damage_mult": 0.2, ... }
@export var bonuses: Dictionary = {}
