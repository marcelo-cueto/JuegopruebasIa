## Enemigo base con loot y drops.
class_name EnemyBase
extends CharacterBody3D

@export var enemy_stats: CharacterStats
@export var loot_table: LootTable
@export var patrol_speed: float = 1.5
@export var chase_speed: float = 3.0
@export var aggro_range: float = 8.0
@export var attack_range: float = 2.0
@export var attack_damage: float = 15.0
@export var attack_cooldown: float = 1.5

var combat: CombatComponent
var target: Node3D = null
var _attack_timer: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

func _ready() -> void:
	combat = $CombatComponent
	if combat and enemy_stats:
		combat.stats = enemy_stats
		combat.current_hp = enemy_stats.max_hp
	combat.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	if combat and combat.is_dead():
		return
	if not is_on_floor():
		velocity.y -= _gravity * delta
	_attack_timer -= delta
	if target:
		var dist: float = global_position.distance_to(target.global_position)
		if dist <= attack_range and _attack_timer <= 0.0:
			_attack_target()
		elif dist <= aggro_range:
			_chase_target(delta)
		else:
			target = null
	else:
		_find_target()
		velocity.x = move_toward(velocity.x, 0.0, 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 4.0 * delta)
	move_and_slide()

func _find_target() -> void:
	var player: Node3D = get_tree().get_first_node_in_group("player")
	if player:
		var dist: float = global_position.distance_to(player.global_position)
		if dist <= aggro_range:
			target = player

func _chase_target(delta: float) -> void:
	var dir: Vector3 = (target.global_position - global_position).normalized()
	dir.y = 0.0
	velocity.x = dir.x * chase_speed
	velocity.z = dir.z * chase_speed
	look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)

func _attack_target() -> void:
	_attack_timer = attack_cooldown
	var player_combat: CombatComponent = target.get_node_or_null("CombatComponent") if target else null
	if player_combat:
		player_combat.take_damage(attack_damage)

func _on_died() -> void:
	SignalBus.enemy_died.emit(name, global_position)
	_drop_loot()
	queue_free()

func _drop_loot() -> void:
	if loot_table == null:
		return
	var item: ItemResource = loot_table.roll()
	if item == null:
		return
	var player: Node3D = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var inventory: Inventory = player.get_node_or_null("Inventory")
	if inventory == null:
		return
	if inventory.add_item(item):
		SignalBus.emit_signal("loot_picked_up", item)
