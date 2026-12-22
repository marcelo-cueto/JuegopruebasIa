## Componente de combate. Maneja HP, recursos (SA/VOL), postura, cooldowns.
## Soporta bonificadores de equipamiento via referencia a Inventory.
class_name CombatComponent
extends Node

# --- Recursos base ---
@export var stats: CharacterStats
@export var abilities: Array[AbilityResource] = []

# --- Referencia opcional a inventario para equipo ---
var inventory: Inventory = null

# --- Arbol de habilidades ---
var skill_tree: SkillTree = null
var unlocked_skills: Array[String] = []
var skill_points: int = 0

# --- Estado actual ---
var current_hp: float
var current_sa: float
var current_vol: float
var current_postura: float = 0.0

# --- Cooldowns ---
var _cooldowns: Array[float] = []

# --- Afinidad ---
var affinity_kan: float = 1.0
var affinity_vvir: float = 1.0

# --- Efectos activos ---
var _active_effects: Array[Dictionary] = []
var _shield_hp: float = 0.0
var _defense_mult: float = 1.0
var _speed_mult: float = 1.0
var _frozen: bool = false
var _frozen_timer: float = 0.0

# --- Senales locales ---
signal health_changed(current: float, max_hp: float)
signal sa_changed(current: float, max_sa: float)
signal vol_changed(current: float, max_vol: float)
signal postura_changed(current: float, max_pos: float)
signal died()
signal ability_used(index: int)

func _ready() -> void:
	if stats:
		current_hp = stats.max_hp
		current_sa = stats.max_sa
		current_vol = stats.max_vol
	else:
		current_hp = 100.0
		current_sa = 100.0
		current_vol = 100.0
	_cooldowns.resize(abilities.size())
	for i in _cooldowns.size():
		_cooldowns[i] = 0.0

func _process(delta: float) -> void:
	_update_cooldowns(delta)
	_regenerate_resources(delta)
	_decay_postura(delta)
	_process_effects(delta)

func _update_cooldowns(delta: float) -> void:
	for i in _cooldowns.size():
		if _cooldowns[i] > 0.0:
			_cooldowns[i] -= delta

func _regenerate_resources(delta: float) -> void:
	var max_sa: float = _get_effective_max_sa()
	var max_vol: float = _get_effective_max_vol()
	current_sa = minf(current_sa + GameConstants.SA_REGEN_OUT_OF_COMBAT * delta * affinity_kan, max_sa)
	current_vol = minf(current_vol + GameConstants.VOL_REGEN_PASSIVE * delta * affinity_vvir, max_vol)
	sa_changed.emit(current_sa, max_sa)
	vol_changed.emit(current_vol, max_vol)

func _decay_postura(delta: float) -> void:
	if current_postura > 0.0:
		current_postura = maxf(current_postura - 3.0 * delta, 0.0)
		postura_changed.emit(current_postura, GameConstants.POSTURA_MAX)

# --- Stats efectivos (base + equipo) ---
func _get_equipment_bonus() -> Dictionary:
	if inventory:
		return inventory.get_equipment_stats()
	return {}

func _get_effective_fuerza() -> float:
	var base: float = stats.fuerza if stats else 0.0
	return base + _get_equipment_bonus().get("fuerza", 0.0)

func _get_effective_destreza() -> float:
	var base: float = stats.destreza if stats else 0.0
	return base + _get_equipment_bonus().get("destreza", 0.0)

func _get_effective_magia() -> float:
	var base: float = stats.magia if stats else 0.0
	return base + _get_equipment_bonus().get("magia", 0.0)

func _get_effective_defense() -> float:
	var base: float = stats.defense if stats else 0.0
	return base + _get_equipment_bonus().get("defense", 0.0)

func _get_effective_max_hp() -> float:
	var base: float = stats.max_hp if stats else 100.0
	return base + _get_equipment_bonus().get("max_hp", 0.0)

func _get_effective_max_sa() -> float:
	return stats.max_sa if stats else 100.0

func _get_effective_max_vol() -> float:
	return stats.max_vol if stats else 100.0

# --- Ataques fisicos ---
func attack_light() -> float:
	return MathUtils.calculate_damage_light(_get_effective_fuerza(), 0.0)

func attack_heavy() -> float:
	return MathUtils.calculate_damage_heavy(_get_effective_fuerza(), 0.0)

# --- Uso de habilidades ---
func can_use_ability(index: int) -> bool:
	if index < 0 or index >= abilities.size():
		return false
	if _cooldowns[index] > 0.0:
		return false
	var ability: AbilityResource = abilities[index]
	if current_sa < ability.cost_sa:
		return false
	if current_vol < ability.cost_vol:
		return false
	if current_postura >= GameConstants.POSTURA_MAX:
		return false
	return true

func use_ability(index: int) -> float:
	if not can_use_ability(index):
		return -1.0
	var ability: AbilityResource = abilities[index]
	current_sa -= ability.cost_sa
	current_vol -= ability.cost_vol
	current_postura += ability.postura_cost
	_cooldowns[index] = ability.cooldown
	var damage: float = MathUtils.calculate_spell_damage(_get_effective_magia(), ability.damage_multiplier)
	var lineage_mult: float = affinity_kan if ability.lineage == 0 else affinity_vvir
	damage *= lineage_mult
	_update_affinity(ability.lineage)
	ability_used.emit(index)
	sa_changed.emit(current_sa, _get_effective_max_sa())
	vol_changed.emit(current_vol, _get_effective_max_vol())
	postura_changed.emit(current_postura, GameConstants.POSTURA_MAX)
	return damage

func _update_affinity(lineage_used: int) -> void:
	if lineage_used == 0:
		affinity_kan = maxf(affinity_kan - 0.05, 0.5)
		affinity_vvir = minf(affinity_vvir + 0.03, 1.5)
	else:
		affinity_vvir = maxf(affinity_vvir - 0.05, 0.5)
		affinity_kan = minf(affinity_kan + 0.03, 1.5)

# --- Dano y curacion ---
func take_damage(amount: float) -> void:
	if current_hp <= 0.0:
		return
	var reduced: float = amount * (1.0 - MathUtils.calculate_defense_reduction(_get_effective_defense() * _defense_mult))
	if _shield_hp > 0.0:
		if reduced <= _shield_hp:
			_shield_hp -= reduced
			return
		else:
			reduced -= _shield_hp
			_shield_hp = 0.0
	current_hp = maxf(current_hp - reduced, 0.0)
	health_changed.emit(current_hp, _get_effective_max_hp())
	if current_hp <= 0.0:
		died.emit()

func heal(amount: float) -> void:
	var max_hp: float = _get_effective_max_hp()
	current_hp = minf(current_hp + amount, max_hp)
	health_changed.emit(current_hp, max_hp)

func heal_ratio(ratio: float) -> void:
	heal(_get_effective_max_hp() * ratio)

# --- Getters para UI ---
func get_cooldown_remaining(index: int) -> float:
	if index < 0 or index >= _cooldowns.size():
		return 0.0
	return _cooldowns[index]

func get_hp_ratio() -> float:
	var max_hp: float = _get_effective_max_hp()
	if max_hp <= 0.0:
		return 1.0
	return current_hp / max_hp

func is_dead() -> bool:
	return current_hp <= 0.0

func is_in_trance() -> bool:
	return current_postura >= GameConstants.POSTURA_MAX

func get_max_hp() -> float:
	return _get_effective_max_hp()

# --- Sistema de efectos ---
func _process_effects(delta: float) -> void:
	var i: int = _active_effects.size() - 1
	while i >= 0:
		var effect: Dictionary = _active_effects[i]
		effect["remaining"] -= delta
		if effect["remaining"] <= 0.0:
			_remove_effect(i)
		else:
			_tick_effect(effect, delta)
		i -= 1
	if _frozen:
		_frozen_timer -= delta
		if _frozen_timer <= 0.0:
			_frozen = false

func _tick_effect(effect: Dictionary, delta: float) -> void:
	match effect["type"]:
		"dot":
			var tick_damage: float = effect["damage_per_tick"] * delta
			current_hp = maxf(current_hp - tick_damage, 0.0)
			health_changed.emit(current_hp, _get_effective_max_hp())
			if current_hp <= 0.0:
				died.emit()

func _remove_effect(index: int) -> void:
	var effect: Dictionary = _active_effects[index]
	match effect["type"]:
		"defense_buff":
			_defense_mult = 1.0
		"speed_buff":
			_speed_mult = 1.0
	_active_effects.remove_at(index)

## Aplica un DoT (damage over time).
func apply_dot(damage_total: float, duration: float) -> void:
	_active_effects.append({
		"type": "dot",
		"remaining": duration,
		"damage_per_tick": damage_total / duration,
	})

## Aplica buff de defensa (+% extra).
func apply_defense_buff(multiplier: float, duration: float) -> void:
	_defense_mult = 1.0 + multiplier
	_active_effects.append({
		"type": "defense_buff",
		"remaining": duration,
	})

## Aplica buff de velocidad.
func apply_speed_buff(multiplier: float, duration: float) -> void:
	_speed_mult = 1.0 + multiplier
	_active_effects.append({
		"type": "speed_buff",
		"remaining": duration,
	})

## Escudo que absorbe dano.
func apply_shield(amount: float) -> void:
	_shield_hp = amount

## Congela / stunnea.
func apply_freeze(duration: float) -> void:
	_frozen = true
	_frozen_timer = duration

func has_shield() -> bool:
	return _shield_hp > 0.0

func is_frozen() -> bool:
	return _frozen
