## Datos del item Runa de Escarcha (Vvir - Hielo).
## Habilidad basica de la magia de Vvir.
class_name AbilityVvirFrostBolt
extends Resource

func create_resource() -> AbilityResource:
	var res: AbilityResource = AbilityResource.new()
	res.ability_name = "Runa de Escarcha"
	res.description = "Disparo de hielo rapido. Dano medio."
	res.lineage = 1
	res.cost_sa = 0.0
	res.cost_vol = 8.0
	res.cooldown = 2.0
	res.postura_cost = 5.0
	res.damage_multiplier = 1.0
	res.cast_time = 0.1
	res.ability_range = 20.0
	return res
