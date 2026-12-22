## Enums globales usados en todo el juego.

# --- Regiones / Culturas ---
enum Region {
	NONE = 0,
	KAN = 1,
	VVIR = 2,
	CENTRO = 3,
}

# --- Linaje de magia ---
enum MagicLineage {
	KAN = 0,
	VVIR = 1,
}

# --- Estados de combate (FSM del jugador) ---
enum CombatState {
	IDLE = 0,
	ATTACK_LIGHT = 1,
	ATTACK_HEAVY = 2,
	CAST = 3,
	DODGE = 4,
	BLOCK = 5,
	HIT = 6,
	DEAD = 7,
}

# --- Tipo de daño ---
enum DamageType {
	PHYSICAL = 0,
	MAGICAL = 1,
	FIRE = 2,
	ICE = 3,
}

# --- Tier de loot ---
enum ItemTier {
	COMMON = 0,
	UNCOMMON = 1,
	RARE = 2,
	EPIC = 3,
	LEGENDARY = 4,
}

# --- Resultado de combate ---
enum CombatResult {
	VICTORY = 0,
	DEFEAT = 1,
	FLED = 2,
}

# --- Dificultad ---
enum Difficulty {
	NORMAL = 0,
	HARD = 1,
	CHALLENGER = 2,
}

# --- Estado de quest ---
enum QuestStatus {
	NOT_STARTED = 0,
	ACTIVE = 1,
	COMPLETED = 2,
	FAILED = 3,
}

# --- Comandos de compañero ---
enum CompanionCommand {
	ATTACK = 0,
	DEFEND = 1,
	ABILITY = 2,
}
