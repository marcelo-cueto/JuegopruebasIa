## Datos del item Flecha de K'aak' (Kan - Fuego).
## Habilidad basica de la magia de Kan.
class_name AbilityKanFireArrow
extends Resource

func create_resource() -> AbilityResource:
	var res: AbilityResource = AbilityResource.new()
	res.ability_name = "Flecha de K'aak'"
	res.description = "Disparo de fuego rapido. Dano bajo."
	res.lineage = 0
	res.cost_sa = 15.0
	res.cost_vol = 0.0
	res.cooldown = 4.0
	res.postura_cost = 5.0
	res.damage_multiplier = 0.8
	res.cast_time = 0.3
	res.ability_range = 25.0
	return res
