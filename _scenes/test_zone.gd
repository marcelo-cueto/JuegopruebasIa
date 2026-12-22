## Zona de prueba - configura todo el estado inicial.
extends Node3D

func _ready() -> void:
	_setup_itzael()
	_setup_veit()
	_setup_enemies()
	_setup_hud()
	_setup_input_connections()
	UIManager.show_notification("WASD: mover | Shift: correr | Space: saltar | Shift izq: esquivar | Click: atq ligero | Q: atq pesado | E/R: hechizos | Click der: bloquear | Z: pocion | 1/2/3: comandos Veit", 10.0)

func _setup_itzael() -> void:
	var itzael: ItzaelController = $Itzael
	if not itzael:
		return
	var combat: CombatComponent = itzael.combat
	var inventory: Inventory = itzael.get_node_or_null("Inventory")
	if combat:
		combat.stats = load("res://_data/characters/itzael_stats.tres")
		combat.current_hp = combat.stats.max_hp
		combat.current_sa = combat.stats.max_sa
		combat.current_vol = combat.stats.max_vol
		combat.abilities = [
			load("res://_data/skills/kan_fire_arrow.tres"),
			load("res://_data/skills/vvir_frost_bolt.tres"),
		]
		combat.inventory = inventory
	if inventory:
		var starter_potion: ItemResource = load("res://_data/items/consumable_hp_small.tres")
		inventory.add_item(starter_potion)
		inventory.add_item(starter_potion)
		inventory.coins = 50

func _setup_veit() -> void:
	var veit_scene: PackedScene = load("res://_characters/veit/veit.tscn")
	var veit: VeitController = veit_scene.instantiate()
	veit.name = "Veit"
	veit.position = Vector3(-2, 2, -1)
	add_child(veit)
	if veit.combat:
		veit.combat.stats = load("res://_data/characters/veit_stats.tres")
		veit.combat.current_hp = veit.combat.stats.max_hp

func _setup_enemies() -> void:
	var loot: LootTable = load("res://_data/items/loot_table_basic.tres")
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		var e: EnemyBase = enemy as EnemyBase
		if e:
			e.loot_table = loot
			if e.combat:
				e.combat.current_hp = e.combat.stats.max_hp if e.combat.stats else 100.0

func _setup_hud() -> void:
	var hud: PackedScene = load("res://_ui/hud/game_hud.tscn")
	var hud_instance: CanvasLayer = hud.instantiate()
	add_child(hud_instance)
	UIManager.set_hud(hud_instance)

func _setup_input_connections() -> void:
	pass

func _restore_save(save: SaveData) -> void:
	if save == null:
		return
	var itzael: ItzaelController = $Itzael
	if itzael:
		itzael.global_position = save.player_position
		itzael.rotation.y = save.player_rotation
		if itzael.combat:
			itzael.combat.current_hp = save.current_hp
			itzael.combat.current_sa = save.current_sa
			itzael.combat.current_vol = save.current_vol
			itzael.combat.affinity_kan = save.affinity_kan
			itzael.combat.affinity_vvir = save.affinity_vvir

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("companion_attack"):
		var veit: VeitController = get_node_or_null("Veit") as VeitController
		if veit:
			veit.command_attack()
	if event.is_action_pressed("companion_defend"):
		var veit: VeitController = get_node_or_null("Veit") as VeitController
		if veit:
			veit.command_defend()
	if event.is_action_pressed("companion_ability"):
		var veit: VeitController = get_node_or_null("Veit") as VeitController
		if veit:
			veit.command_ability()
	if event.is_action_pressed("quicksave"):
		SaveSystem.capture_state(0)
		UIManager.show_notification("Partida guardada (slot 1)", 2.0)
	if event.is_action_pressed("quickload"):
		if SaveSystem.has_save(0):
			UIManager.show_notification("Cargando partida...", 1.0)
			_restore_save(SaveSystem.load_game_resource(0))
