## Tabla de loot con pesos para drops aleatorios.
class_name LootTable
extends Resource

@export var entries: Array[LootEntry] = []

## Devuelve un ItemResource basado en los pesos, o null si no dropea nada.
func roll() -> ItemResource:
	var total_weight: float = 0.0
	for entry in entries:
		total_weight += entry.weight
	if total_weight <= 0.0:
		return null
	var roll: float = randf() * total_weight
	var cumulative: float = 0.0
	for entry in entries:
		cumulative += entry.weight
		if roll <= cumulative:
			return entry.item
	return entries[-1].item if entries.size() > 0 else null

## Devuelve un array de N items (permite multiples drops).
func roll_multiple(count: int) -> Array[ItemResource]:
	var result: Array[ItemResource] = []
	for i in count:
		var item: ItemResource = roll()
		if item:
			result.append(item)
	return result
