## Arbol de habilidades completo.
class_name SkillTree
extends Resource

@export var nodes: Array[SkillNode] = []

## Devuelve el bonus acumulado para una key dada (ej: "dot_damage_mult").
func get_total_bonus(unlocked_ids: Array[String], bonus_key: String) -> float:
	var total: float = 0.0
	for node in nodes:
		if node.skill_id in unlocked_ids:
			total += node.bonuses.get(bonus_key, 0.0)
	return total

## Verifica si un nodo esta disponible para desbloquear.
func can_unlock(node_id: String, unlocked_ids: Array[String], available_points: int) -> bool:
	var node: SkillNode = _find_node(node_id)
	if node == null:
		return false
	if node.skill_id in unlocked_ids:
		return false
	if available_points < node.cost:
		return false
	for req in node.requires:
		if not req in unlocked_ids:
			return false
	return true

func _find_node(skill_id: String) -> SkillNode:
	for node in nodes:
		if node.skill_id == skill_id:
			return node
	return null
