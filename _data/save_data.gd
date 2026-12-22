## Datos serializables de una partida guardada.
class_name SaveData
extends Resource

# --- Progresion ---
@export var player_level: int = 1
@export var player_xp: float = 0.0
@export var difficulty: int = 0
@export var play_time: float = 0.0

# --- Posicion y escena ---
@export var current_scene: String = ""
@export var player_position: Vector3 = Vector3.ZERO
@export var player_rotation: float = 0.0
@export var camera_yaw: float = 0.0
@export var camera_pitch: float = -30.0

# --- Stats ---
@export var current_hp: float = 300.0
@export var current_sa: float = 100.0
@export var current_vol: float = 100.0
@export var affinity_kan: float = 1.0
@export var affinity_vvir: float = 1.0

# --- Equipamiento (item IDs) ---
@export var equipped_weapon: String = ""
@export var equipped_armor: String = ""
@export var equipped_helmet: String = ""
@export var equipped_gloves: String = ""
@export var equipped_acc1: String = ""
@export var equipped_acc2: String = ""

# --- Inventario (item IDs guardados) ---
@export var inventory_item_ids: Array[String] = []
@export var quick_item_id: String = ""
@export var coins: int = 0

# --- Habilidades equipadas ---
@export var equipped_abilities: Array[String] = []

# --- Quests ---
@export var active_quests: Dictionary = {}
@export var completed_quests: Dictionary = {}

# --- Habilidades desbloqueadas ---
@export var unlocked_skills: Array[String] = []

# --- Timestamp ---
@export var save_timestamp: String = ""

func to_dict() -> Dictionary:
	return {
		"player_level": player_level,
		"player_xp": player_xp,
		"difficulty": difficulty,
		"play_time": play_time,
		"current_scene": current_scene,
		"player_position": {"x": player_position.x, "y": player_position.y, "z": player_position.z},
		"player_rotation": player_rotation,
		"camera_yaw": camera_yaw,
		"camera_pitch": camera_pitch,
		"current_hp": current_hp,
		"current_sa": current_sa,
		"current_vol": current_vol,
		"affinity_kan": affinity_kan,
		"affinity_vvir": affinity_vvir,
		"equipped_weapon": equipped_weapon,
		"equipped_armor": equipped_armor,
		"equipped_helmet": equipped_helmet,
		"equipped_gloves": equipped_gloves,
		"equipped_acc1": equipped_acc1,
		"equipped_acc2": equipped_acc2,
		"inventory_item_ids": inventory_item_ids,
		"quick_item_id": quick_item_id,
		"coins": coins,
		"equipped_abilities": equipped_abilities,
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"unlocked_skills": unlocked_skills,
		"save_timestamp": save_timestamp,
	}

static func from_dict(data: Dictionary) -> SaveData:
	var save: SaveData = SaveData.new()
	save.player_level = data.get("player_level", 1)
	save.player_xp = data.get("player_xp", 0.0)
	save.difficulty = data.get("difficulty", 0)
	save.play_time = data.get("play_time", 0.0)
	save.current_scene = data.get("current_scene", "")
	var pos: Dictionary = data.get("player_position", {})
	save.player_position = Vector3(pos.get("x", 0.0), pos.get("y", 0.0), pos.get("z", 0.0))
	save.player_rotation = data.get("player_rotation", 0.0)
	save.camera_yaw = data.get("camera_yaw", 0.0)
	save.camera_pitch = data.get("camera_pitch", -30.0)
	save.current_hp = data.get("current_hp", 300.0)
	save.current_sa = data.get("current_sa", 100.0)
	save.current_vol = data.get("current_vol", 100.0)
	save.affinity_kan = data.get("affinity_kan", 1.0)
	save.affinity_vvir = data.get("affinity_vvir", 1.0)
	save.equipped_weapon = data.get("equipped_weapon", "")
	save.equipped_armor = data.get("equipped_armor", "")
	save.equipped_helmet = data.get("equipped_helmet", "")
	save.equipped_gloves = data.get("equipped_gloves", "")
	save.equipped_acc1 = data.get("equipped_acc1", "")
	save.equipped_acc2 = data.get("equipped_acc2", "")
	save.inventory_item_ids.assign(data.get("inventory_item_ids", []))
	save.quick_item_id = data.get("quick_item_id", "")
	save.coins = data.get("coins", 0)
	save.equipped_abilities.assign(data.get("equipped_abilities", []))
	save.active_quests = data.get("active_quests", {})
	save.completed_quests = data.get("completed_quests", {})
	save.unlocked_skills.assign(data.get("unlocked_skills", []))
	save.save_timestamp = data.get("save_timestamp", "")
	return save
