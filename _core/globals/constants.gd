## Constantes globales del juego.
class_name GameConstants

# --- Stats base de Itzáel (nivel 1) ---
const BASE_HP: float = 300.0
const BASE_SA: float = 100.0
const BASE_VOL: float = 100.0
const BASE_POSTURA: float = 0.0
const BASE_FUERZA: float = 20.0
const BASE_DESTREZA: float = 15.0
const BASE_MAGIA: float = 25.0

# --- Regeneracion ---
const SA_REGEN_OUT_OF_COMBAT: float = 2.0
const SA_REGEN_IN_COMBAT: float = 0.5
const VOL_REGEN_PASSIVE: float = 1.0
const VOL_REGEN_BLOCK: float = 5.0

# --- Postura ---
const POSTURA_MAX: float = 100.0
const POSTURA_TRANCE_DURATION: float = 4.0

# --- Afinidad ---
const AFINIDAD_KAN_BASE: float = 1.0
const AFINIDAD_VVIR_BASE: float = 1.0
const AFINIDAD_PENALTY_MULT: float = 1.2
const AFINIDAD_CD_PENALTY: float = 1.0

# --- Combate ---
const DODGE_IFRAMES: float = 0.3
const DODGE_COOLDOWN: float = 0.8
const BLOCK_DAMAGE_REDUCTION: float = 0.6
const ATTACK_LIGHT_MULT: float = 1.0
const ATTACK_HEAVY_MULT: float = 2.0
const ATTACK_HEAVY_WEAPON_MULT: float = 1.3
const CRIT_CHANCE_PER_DESTREZA: float = 0.005

# --- Nivel ---
const MAX_LEVEL: int = 50
const HP_PER_LEVEL: float = 5.0

# --- Inventario ---
const INVENTORY_BASE_SLOTS: int = 40
const INVENTORY_UPGRADED_SLOTS: int = 60

# --- Drop rates ---
const DROP_COMMON: float = 0.60
const DROP_UNCOMMON: float = 0.30
const DROP_RARE: float = 0.08
const DROP_EPIC: float = 0.015
const DROP_LEGENDARY: float = 0.005
