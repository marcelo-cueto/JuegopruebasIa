## Controlador del companion Veit.
## IA que sigue a Itzael, combate con runas de Vvir, y responde a 3 comandos.
class_name VeitController
extends CharacterBody3D

# --- Movimiento ---
@export var follow_distance: float = 3.0
@export var move_speed: float = 4.5
@export var acceleration: float = 10.0

# --- Combate ---
@export var attack_range: float = 15.0
@export var preferred_distance: float = 8.0

# --- Referencias ---
@onready var combat: CombatComponent = $CombatComponent
@onready var model: Node3D = get_node_or_null("Model")

# --- Estado ---
enum AIState { IDLE, FOLLOW, COMBAT, DEFEND, DEAD }
var current_state: int = AIState.FOLLOW
var leader: Node3D = null
var current_target: Node3D = null

# --- Comandos del jugador ---
var player_command: int = -1
var command_target: Node3D = null

# --- Habilidades ---
var _ability_cooldowns: Array[float] = [0.0, 0.0, 0.0]
var _ability_cds: Array[float] = [3.0, 12.0, 90.0]

# --- Internals ---
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var _revive_penalty: float = 0.0
var _anim_player: AnimationPlayer = null
var _current_anim: String = ""

func _ready() -> void:
	add_to_group("companion")
	leader = get_tree().get_first_node_in_group("player")
	if combat:
		combat.died.connect(_on_died)
		combat.health_changed.connect(_on_health_changed)
	if model:
		_anim_player = _find_animation_player(model)
		if _anim_player:
			for anim_name in _anim_player.get_animation_list():
				if anim_name.ends_with("Idle") or anim_name.ends_with("Walk") or anim_name.ends_with("Run"):
					_anim_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR

func _physics_process(delta: float) -> void:
	if combat and combat.is_dead():
		return
	_update_cooldowns(delta)
	_apply_gravity(delta)
	match current_state:
		AIState.IDLE:
			_do_idle(delta)
		AIState.FOLLOW:
			_do_follow(delta)
		AIState.COMBAT:
			_do_combat(delta)
		AIState.DEFEND:
			_do_defend(delta)
	move_and_slide()
	if _anim_player:
		var spd: float = Vector2(velocity.x, velocity.z).length()
		var key: String = "Walk" if spd > 0.35 else "Idle"
		var target_anim: String = _resolve_anim_name(key)
		if target_anim != "" and _current_anim != target_anim:
			_current_anim = target_anim
			_anim_player.play(target_anim, 0.15)

func _update_cooldowns(delta: float) -> void:
	for i in _ability_cooldowns.size():
		if _ability_cooldowns[i] > 0.0:
			_ability_cooldowns[i] -= delta

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

func _do_idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
	velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
	if leader:
		var dist: float = global_position.distance_to(leader.global_position)
		if dist > follow_distance * 2.0:
			current_state = AIState.FOLLOW

func _do_follow(delta: float) -> void:
	if leader == null:
		current_state = AIState.IDLE
		return
	_find_enemy_target()
	if current_target:
		current_state = AIState.COMBAT
		return
	var to_leader: Vector3 = leader.global_position - global_position
	var dist: float = to_leader.length()
	if dist > follow_distance:
		var dir: Vector3 = to_leader.normalized()
		velocity.x = move_toward(velocity.x, dir.x * move_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, dir.z * move_speed, acceleration * delta)
		_look_toward(leader.global_position)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * 0.5 * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * 0.5 * delta)

func _do_combat(delta: float) -> void:
	if current_target == null:
		current_state = AIState.FOLLOW
		return
	var dist: float = global_position.distance_to(current_target.global_position)
	_look_toward(current_target.global_position)
	if dist > attack_range:
		current_target = null
		current_state = AIState.FOLLOW
		return
	if dist > preferred_distance:
		var dir: Vector3 = (current_target.global_position - global_position).normalized()
		velocity.x = move_toward(velocity.x, dir.x * move_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, dir.z * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
	_try_use_abilities()

func _do_defend(delta: float) -> void:
	if leader == null:
		current_state = AIState.FOLLOW
		return
	var to_leader: Vector3 = leader.global_position - global_position
	if to_leader.length() > follow_distance * 0.5:
		var dir: Vector3 = to_leader.normalized()
		velocity.x = move_toward(velocity.x, dir.x * move_speed * 1.5, acceleration * delta)
		velocity.z = move_toward(velocity.z, dir.z * move_speed * 1.5, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
	_look_toward(leader.global_position)

func _find_enemy_target() -> void:
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemy")
	var closest: Node3D = null
	var closest_dist: float = attack_range
	for enemy in enemies:
		var dist: float = global_position.distance_to(enemy.global_position)
		if dist < closest_dist:
			closest_dist = dist
			closest = enemy
	current_target = closest

func _try_use_abilities() -> void:
	if current_target == null:
		return
	var ec: CombatComponent = current_target.get_node_or_null("CombatComponent") if current_target else null
	if ec == null:
		return
	if _ability_cooldowns[0] <= 0.0:
		ec.take_damage(20.0)
		ec.apply_freeze(1.0)
		_ability_cooldowns[0] = _ability_cds[0]
		return
	if _ability_cooldowns[1] <= 0.0:
		ec.take_damage(35.0)
		_ability_cooldowns[1] = _ability_cds[1]
		return
	if _ability_cooldowns[2] <= 0.0:
		ec.take_damage(80.0)
		_ability_cooldowns[2] = _ability_cds[2]
		return

func _look_toward(target_pos: Vector3) -> void:
	var look_target: Vector3 = Vector3(target_pos.x, global_position.y, target_pos.z)
	look_at(look_target, Vector3.UP)

# --- Comandos del jugador ---
func command_attack() -> void:
	current_state = AIState.COMBAT
	_find_enemy_target()

func command_defend() -> void:
	current_state = AIState.DEFEND

func command_ability() -> void:
	if current_target and _ability_cooldowns[2] <= 0.0:
		_try_use_abilities()

func _on_died() -> void:
	current_state = AIState.DEAD
	_revive_penalty = 0.5
	await get_tree().create_timer(3.0).timeout
	_revive()
	SignalBus.enemy_died.emit(name, global_position)

func _revive() -> void:
	if combat and combat.stats:
		combat.current_hp = combat.stats.max_hp * (1.0 - _revive_penalty)
		combat.health_changed.emit(combat.current_hp, combat.stats.max_hp)
	current_state = AIState.FOLLOW
	current_target = null

func _on_health_changed(current: float, max_hp: float) -> void:
	pass

func take_damage(amount: float) -> void:
	if combat:
		combat.take_damage(amount)


func _resolve_anim_name(suffix: String) -> String:
	if not _anim_player:
		return ""
	if _anim_player.has_animation(suffix):
		return suffix
	for anim_name in _anim_player.get_animation_list():
		if anim_name.ends_with("_" + suffix):
			return anim_name
	return ""


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null
