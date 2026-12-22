## Sistema de guardado (serializacion a archivo).
extends Node

const SAVE_DIR: String = "user://saves/"
const MAX_SLOTS: int = 3

func _ready() -> void:
	DirAccess.make_dir_absolute(SAVE_DIR)

func save_game(slot: int, data: Dictionary) -> bool:
	if slot < 0 or slot >= MAX_SLOTS:
		return false
	var file: FileAccess = FileAccess.open(SAVE_DIR + "slot_%d.sav" % slot, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func save_game_resource(slot: int, save_data: SaveData) -> bool:
	if save_data == null:
		return false
	save_data.save_timestamp = Time.get_datetime_string_from_system()
	return save_game(slot, save_data.to_dict())

func load_game(slot: int) -> Dictionary:
	if slot < 0 or slot >= MAX_SLOTS:
		return {}
	var path: String = SAVE_DIR + "slot_%d.sav" % slot
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var json: JSON = JSON.new()
	var error: int = json.parse(file.get_as_text())
	file.close()
	if error != OK:
		return {}
	return json.data

func load_game_resource(slot: int) -> SaveData:
	var data: Dictionary = load_game(slot)
	if data.is_empty():
		return null
	return SaveData.from_dict(data)

func delete_save(slot: int) -> void:
	DirAccess.remove_absolute(SAVE_DIR + "slot_%d.sav" % slot)

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(SAVE_DIR + "slot_%d.sav" % slot)

## Crea un SaveData snapshot del estado actual del juego.
func capture_state(slot: int) -> SaveData:
	var save: SaveData = SaveData.new()
	var player: ItzaelController = Engine.get_main_loop().root.get_node_or_null("TestZone/Itzael") as ItzaelController
	if not player:
		player = Engine.get_main_loop().get_first_node_in_group("player") as ItzaelController
	if player:
		save.player_position = player.global_position
		save.player_rotation = player.rotation.y
		save.camera_yaw = player.get_camera_yaw()
		if player.combat:
			save.current_hp = player.combat.current_hp
			save.current_sa = player.combat.current_sa
			save.current_vol = player.combat.current_vol
			save.affinity_kan = player.combat.affinity_kan
			save.affinity_vvir = player.combat.affinity_vvir
			for ability in player.combat.abilities:
				if ability:
					save.equipped_abilities.append(ability.resource_path)
		var inventory: Inventory = player.get_node_or_null("Inventory")
		if inventory:
			save.coins = inventory.coins
			for item in inventory.items:
				if item:
					save.inventory_item_ids.append(item.resource_path)
			if inventory.quick_item:
				save.quick_item_id = inventory.quick_item.resource_path
			for i in inventory.equipment.size():
				var equip: ItemResource = inventory.equipment[i]
				if equip:
					var id: String = equip.resource_path
					match i:
						0: save.equipped_weapon = id
						1: save.equipped_armor = id
						2: save.equipped_helmet = id
						3: save.equipped_gloves = id
						4: save.equipped_acc1 = id
						5: save.equipped_acc2 = id
	save.current_scene = SceneManager.get_current_scene()
	save.player_level = GameManager.player_level
	save.player_xp = GameManager.player_xp
	save.difficulty = GameManager.difficulty
	save.play_time = GameManager.play_time
	save.active_quests = QuestSystem.active_quests
	save.completed_quests = QuestSystem.completed_quests
	save_game_resource(slot, save)
	return save
