## Bus de senales globales para comunicacion desacoplada entre sistemas.
extends Node

# --- Combate ---
signal combat_started(enemies: Array)
signal combat_ended(result: int)
signal player_died()
signal enemy_died(enemy_id: String, position: Vector3)

# --- Stats y progresion ---
signal player_leveled_up(new_level: int)
signal skill_unlocked(skill_id: String)
signal item_equipped(slot: int, item_id: String)
signal player_health_changed(current_hp: float, max_hp: float)
signal player_sa_changed(current_sa: float, max_sa: float)
signal player_vol_changed(current_vol: float, max_vol: float)
signal player_postura_changed(current_pos: float, max_pos: float)

# --- Mundo ---
signal zone_entered(zone_id: String)
signal checkpoint_activated(checkpoint_id: String)
signal dialog_started(npc_id: String)
signal dialog_ended(npc_id: String)

# --- Loot e inventario ---
signal loot_picked_up(item: ItemResource)

# --- Quests ---
signal quest_started(quest_id: String)
signal quest_advanced(quest_id: String, stage: int)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)
