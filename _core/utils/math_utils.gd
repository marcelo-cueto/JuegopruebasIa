## Utilidades matematicas.
class_name MathUtils

static func calculate_damage_light(fuerza: float, weapon_damage: float) -> float:
	return fuerza * GameConstants.ATTACK_LIGHT_MULT + weapon_damage

static func calculate_damage_heavy(fuerza: float, weapon_damage: float) -> float:
	return fuerza * GameConstants.ATTACK_HEAVY_MULT + weapon_damage * GameConstants.ATTACK_HEAVY_WEAPON_MULT

static func calculate_spell_damage(magia: float, coefficient: float, bonus: float = 0.0) -> float:
	return magia * coefficient + bonus

static func calculate_crit_chance(destreza: float) -> float:
	return destreza * GameConstants.CRIT_CHANCE_PER_DESTREZA

static func is_crit(destreza: float) -> bool:
	return randf() < calculate_crit_chance(destreza)

static func calculate_defense_reduction(defense: float) -> float:
	return clampf(defense / 100.0, 0.0, 0.75)
