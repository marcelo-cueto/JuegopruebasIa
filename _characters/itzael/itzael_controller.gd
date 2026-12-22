## Controlador del personaje Itzael.
## Maneja movimiento, camara, salto, esquiva y combate.
class_name ItzaelController
extends CharacterBody3D

# --- Movimiento ---
@export var walk_speed: float = 4.0
@export var run_speed: float = 7.0
@export var jump_velocity: float = 6.0
@export var acceleration: float = 12.0
@export var friction: float = 10.0
@export var rotation_speed: float = 12.0

# --- Esquiva ---
@export var dodge_velocity: float = 14.0
@export var dodge_time: float = 0.3
@export var dodge_cooldown: float = 0.8

# --- Camara ---
@export var mouse_sensitivity: float = 0.002
@export var camera_min_pitch: float = -60.0
@export var camera_max_pitch: float = -10.0

# --- Combate ---
@export var attack_combo_window: float = 0.6
@export var heavy_charge_time: float = 0.5

# --- Referencias ---
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var combat: CombatComponent = $CombatComponent
@onready var hitbox: Hitbox = $Hitbox
@onready var model: Node3D = get_node_or_null("Model")
@onready var movement_vfx: MovementVFX = get_node_or_null("MovementVFX")

# --- Estado interno ---
var _is_dodging: bool = false
var _dodge_remaining: float = 0.0
var _dodge_cooldown_remaining: float = 0.0
var _dodge_direction: Vector3 = Vector3.ZERO
var _is_running: bool = false
var _camera_yaw: float = 0.0
var _camera_pitch: float = -30.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var _input_direction: Vector2 = Vector2.ZERO
var _last_strong_direction: Vector3 = Vector3.BACK
var _was_on_floor: bool = true
var _walk_cycle: float = 0.0
var _squash_scale: Vector3 = Vector3.ONE
var _anim_player: AnimationPlayer = null
var _current_anim: String = ""
var controls_locked: bool = false

# --- Estado de combate ---
enum CombatStateEnum { IDLE, ATTACKING, CASTING, BLOCKING, HIT, DEAD }
var _combat_state: int = CombatStateEnum.IDLE
var _combo_step: int = 0
var _combo_timer: float = 0.0
var _heavy_charging: bool = false
var _heavy_charge_timer: float = 0.0
var _blocking: bool = false

func _ready() -> void:
	add_to_group("player")
	if spring_arm:
		spring_arm.rotation = Vector3(deg_to_rad(_camera_pitch), _camera_yaw, 0.0)
	if combat:
		combat.health_changed.connect(_on_health_changed)
		combat.died.connect(_on_player_died)
	if hitbox:
		hitbox.monitoring = false
	if model:
		_anim_player = _find_animation_player(model)
		_setup_anim_loops(_anim_player)

func _input(event: InputEvent) -> void:
	if _combat_state == CombatStateEnum.DEAD or controls_locked:
		return
	if event is InputEventMouseMotion:
		_camera_yaw -= event.relative.x * mouse_sensitivity
		_camera_pitch -= event.relative.y * mouse_sensitivity
		_camera_pitch = clampf(_camera_pitch, camera_min_pitch, camera_max_pitch)
		if spring_arm:
			spring_arm.rotation = Vector3(deg_to_rad(_camera_pitch), _camera_yaw, 0.0)
	if Input.is_action_just_pressed("dodge") and not _is_dodging and _dodge_cooldown_remaining <= 0.0:
		_start_dodge()

func _physics_process(delta: float) -> void:
	if combat and combat.is_dead():
		return
	if controls_locked:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.z = move_toward(velocity.z, 0.0, friction * delta)
		_apply_gravity(delta)
		move_and_slide()
		_update_movement_effects(delta)
		return
	_update_cooldowns(delta)
	_update_combo(delta)
	if _is_dodging:
		_process_dodge(delta)
		return
	if _combat_state == CombatStateEnum.BLOCKING:
		_process_block(delta)
		return
	_apply_gravity(delta)
	_handle_jump()
	_handle_input_actions()
	_handle_movement(delta)
	_update_movement_effects(delta)
	_was_on_floor = is_on_floor()

func _handle_input_actions() -> void:
	if _combat_state != CombatStateEnum.IDLE:
		return
	if Input.is_action_just_pressed("attack_light"):
		_do_light_attack()
		return
	if Input.is_action_just_pressed("attack_heavy"):
		_start_heavy_charge()
		return
	if Input.is_action_just_pressed("spell_1"):
		_cast_ability(0)
		return
	if Input.is_action_just_pressed("spell_2"):
		_cast_ability(1)
		return
	if Input.is_action_just_pressed("block"):
		_start_block()
		return
	if Input.is_action_just_pressed("quick_item"):
		_use_quick_item()
		return
	if Input.is_action_just_released("block") and _blocking:
		_stop_block()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		_squash_scale = Vector3(0.88, 1.18, 0.88)
		if movement_vfx:
			movement_vfx.emit_jump()

func _handle_movement(delta: float) -> void:
	_input_direction = InputManager.get_move_direction()
	_is_running = Input.is_key_pressed(KEY_SHIFT)
	var speed: float = run_speed if _is_running else walk_speed
	if _blocking:
		speed *= 0.4
	var wish_dir: Vector3 = Vector3(_input_direction.x, 0.0, _input_direction.y)
	var camera_basis: Basis = camera.global_transform.basis
	wish_dir = camera_basis * wish_dir
	wish_dir.y = 0.0
	if wish_dir.length() > 0.0:
		wish_dir = wish_dir.normalized()
		_last_strong_direction = wish_dir
		velocity.x = move_toward(velocity.x, wish_dir.x * speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, wish_dir.z * speed, acceleration * delta)
		_rotate_toward_direction(delta, wish_dir)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.z = move_toward(velocity.z, 0.0, friction * delta)
	move_and_slide()


func _update_movement_effects(delta: float) -> void:
	var on_floor: bool = is_on_floor()
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	var is_moving: bool = horiz_speed > 0.35

	if not _was_on_floor and on_floor:
		_squash_scale = Vector3(1.14, 0.82, 1.14)
		if movement_vfx:
			movement_vfx.emit_land()

	if movement_vfx:
		movement_vfx.update_footsteps(delta, is_moving, on_floor, _is_running)

	if _anim_player:
		var target_key: String = "Idle"
		if not on_floor:
			target_key = "Jump"
		elif is_moving:
			target_key = "Run" if _is_running else "Walk"
		var target_anim: String = _resolve_anim_name(target_key)
		if target_anim != "" and _current_anim != target_anim:
			_current_anim = target_anim
			_anim_player.play(target_anim, 0.15)

	if model:
		if _anim_player:
			model.position.y = 0.0
			model.rotation.x = 0.0
			model.rotation.z = 0.0
			model.scale = Vector3.ONE
		else:
			_squash_scale = _squash_scale.lerp(Vector3.ONE, minf(12.0 * delta, 1.0))
			model.scale = _squash_scale
			if is_moving and on_floor:
				var freq: float = 14.0 if _is_running else 9.5
				var amp: float = 0.065 if _is_running else 0.04
				_walk_cycle += delta * freq
				model.position.y = absf(sin(_walk_cycle)) * amp
				model.rotation.x = lerpf(model.rotation.x, 0.09 if _is_running else 0.05, 10.0 * delta)
				model.rotation.z = lerpf(model.rotation.z, cos(_walk_cycle) * 0.04, 10.0 * delta)
			elif not on_floor:
				model.position.y = lerpf(model.position.y, 0.0, 10.0 * delta)
				var air_tilt: float = clampf(-velocity.y * 0.02, -0.15, 0.15)
				model.rotation.x = lerpf(model.rotation.x, air_tilt, 8.0 * delta)
				model.rotation.z = lerpf(model.rotation.z, 0.0, 8.0 * delta)
			else:
				_walk_cycle = 0.0
				model.position.y = lerpf(model.position.y, 0.0, 12.0 * delta)
				model.rotation.x = lerpf(model.rotation.x, 0.0, 12.0 * delta)
				model.rotation.z = lerpf(model.rotation.z, 0.0, 12.0 * delta)


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null


func _resolve_anim_name(suffix: String) -> String:
	if not _anim_player:
		return ""
	if _anim_player.has_animation(suffix):
		return suffix
	for anim_name in _anim_player.get_animation_list():
		if anim_name.ends_with("_" + suffix):
			return anim_name
	return ""


func _setup_anim_loops(ap: AnimationPlayer) -> void:
	if not ap:
		return
	for anim_name in ap.get_animation_list():
		if anim_name.ends_with("Idle") or anim_name.ends_with("Walk") or anim_name.ends_with("Run"):
			ap.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR

func _rotate_toward_direction(delta: float, wish_dir: Vector3) -> void:
	if model and wish_dir.length() > 0.05 and _combat_state == CombatStateEnum.IDLE:
		var target_y: float = atan2(wish_dir.x, wish_dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_y, rotation_speed * delta)

# --- Ataques ---
func _do_light_attack() -> void:
	_combat_state = CombatStateEnum.ATTACKING
	_combo_step = (_combo_step % 3) + 1
	_combo_timer = attack_combo_window
	var base_damage: float = combat.attack_light() * (1.0 + 0.2 * (_combo_step - 1))
	hitbox.damage = base_damage
	hitbox.attacker = self
	hitbox.monitoring = true
	await get_tree().create_timer(0.15).timeout
	hitbox.monitoring = false
	_combat_state = CombatStateEnum.IDLE

func _start_heavy_charge() -> void:
	_combat_state = CombatStateEnum.ATTACKING
	_heavy_charging = true
	_heavy_charge_timer = 0.0

func _release_heavy_attack() -> void:
	var charge_ratio: float = minf(_heavy_charge_timer / heavy_charge_time, 1.0)
	var damage: float = combat.attack_heavy() * (1.0 + charge_ratio)
	hitbox.damage = damage
	hitbox.attacker = self
	hitbox.monitoring = true
	await get_tree().create_timer(0.2).timeout
	hitbox.monitoring = false
	_heavy_charging = false
	_combat_state = CombatStateEnum.IDLE

func _update_combo(delta: float) -> void:
	if _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_combo_step = 0
	if _heavy_charging:
		_heavy_charge_timer += delta
		if not Input.is_action_pressed("attack_heavy"):
			_release_heavy_attack()

# --- Habilidades ---
func _cast_ability(index: int) -> void:
	if not combat:
		return
	if not combat.can_use_ability(index):
		return
	_combat_state = CombatStateEnum.CASTING
	var ability: AbilityResource = combat.abilities[index]
	var damage: float = combat.use_ability(index)
	_apply_ability_effect(ability, damage)
	var cast_time: float = maxf(ability.cast_time, 0.2)
	await get_tree().create_timer(cast_time).timeout
	_combat_state = CombatStateEnum.IDLE

func _apply_ability_effect(ability: AbilityResource, damage: float) -> void:
	if damage < 0.0:
		return
	match ability.effect_type:
		AbilityResource.EffectType.PROJECTILE:
			_spawn_projectile(ability, damage)
		AbilityResource.EffectType.DOT:
			_apply_dot_to_target(ability, damage)
		AbilityResource.EffectType.BUFF_DEFENSE:
			combat.apply_defense_buff(ability.effect_value, ability.effect_duration)
		AbilityResource.EffectType.BUFF_SPEED:
			combat.apply_speed_buff(ability.effect_value, ability.effect_duration)
		AbilityResource.EffectType.SHIELD:
			combat.apply_shield(ability.effect_value)
		AbilityResource.EffectType.FREEZE:
			_apply_freeze_to_targets(ability, damage)
		AbilityResource.EffectType.AOE:
			_apply_aoe_damage(ability, damage)
		AbilityResource.EffectType.WALL:
			_spawn_wall(ability, damage)
		_:
			_spawn_projectile(ability, damage)

func _apply_dot_to_target(ability: AbilityResource, damage: float) -> void:
	var target: Node3D = _find_closest_enemy()
	if target == null:
		return
	var enemy_combat: CombatComponent = target.get_node_or_null("CombatComponent") if target else null
	if enemy_combat:
		enemy_combat.apply_dot(damage, ability.effect_duration)

func _apply_freeze_to_targets(ability: AbilityResource, damage: float) -> void:
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		var dist: float = global_position.distance_to(enemy.global_position)
		if dist <= ability.ability_range:
			var ec: CombatComponent = enemy.get_node_or_null("CombatComponent") if enemy else null
			if ec:
				ec.take_damage(damage)
				ec.apply_freeze(ability.effect_duration)

func _apply_aoe_damage(ability: AbilityResource, damage: float) -> void:
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		var dist: float = global_position.distance_to(enemy.global_position)
		if dist <= ability.ability_range:
			var ec: CombatComponent = enemy.get_node_or_null("CombatComponent") if enemy else null
			if ec:
				ec.take_damage(damage)
	_spawn_aoe_visual(ability)

func _find_closest_enemy() -> Node3D:
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemy")
	var closest: Node3D = null
	var closest_dist: float = INF
	for enemy in enemies:
		var dist: float = global_position.distance_to(enemy.global_position)
		if dist < closest_dist:
			closest_dist = dist
			closest = enemy
	return closest

func _spawn_projectile(ability: AbilityResource, damage: float) -> void:
	var proj_scene: PackedScene = load("res://_combat/abilities/projectile.tscn")
	var proj: Projectile = proj_scene.instantiate()
	get_tree().root.get_child(0).add_child(proj)
	proj.global_position = global_position + Vector3(0, 1.5, 0)
	var cam_forward: Vector3 = -camera.global_transform.basis.z
	cam_forward.y = 0.0
	proj.direction = cam_forward.normalized()
	proj.damage = damage
	proj.caster = self
	proj.lifetime = ability.ability_range / 15.0
	var color: Color = Color.RED if ability.lineage == 0 else Color.CYAN
	var mesh: MeshInstance3D = proj.get_node_or_null("MeshInstance3D")
	if mesh:
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = color
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2.0
		mesh.material_override = mat

func _spawn_aoe_visual(ability: AbilityResource) -> void:
	var color: Color = Color.RED if ability.lineage == 0 else Color.CYAN
	UIManager.show_notification("[%s] Dano en area!" % ability.ability_name, 2.0)

func _spawn_wall(ability: AbilityResource, damage: float) -> void:
	var cam_forward: Vector3 = -camera.global_transform.basis.z
	cam_forward.y = 0.0
	var wall_pos: Vector3 = global_position + cam_forward.normalized() * 3.0
	UIManager.show_notification("[%s] Muro invocado!" % ability.ability_name, 2.0)

# --- Consumible rapido ---
func _use_quick_item() -> void:
	var inventory: Inventory = get_node_or_null("Inventory")
	if inventory == null or inventory.quick_item == null:
		return
	var item: ItemResource = inventory.quick_item
	if combat:
		if item.heal_amount > 0.0:
			combat.heal_ratio(item.heal_amount)
		if item.sa_restore > 0.0:
			combat.current_sa = minf(combat.current_sa + item.sa_restore, combat.stats.max_sa)
		if item.vol_restore > 0.0:
			combat.current_vol = minf(combat.current_vol + item.vol_restore, combat.stats.max_vol)
	inventory.quick_item = null

# --- Bloqueo ---
func _start_block() -> void:
	_blocking = true
	_combat_state = CombatStateEnum.BLOCKING

func _stop_block() -> void:
	_blocking = false
	_combat_state = CombatStateEnum.IDLE

func _process_block(delta: float) -> void:
	_input_direction = InputManager.get_move_direction()
	var speed: float = walk_speed * 0.4
	var wish_dir: Vector3 = Vector3(_input_direction.x, 0.0, _input_direction.y)
	var camera_basis: Basis = camera.global_transform.basis
	wish_dir = camera_basis * wish_dir
	wish_dir.y = 0.0
	if wish_dir.length() > 0.0:
		wish_dir = wish_dir.normalized()
		velocity.x = move_toward(velocity.x, wish_dir.x * speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, wish_dir.z * speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.z = move_toward(velocity.z, 0.0, friction * delta)
	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()
	if not Input.is_action_pressed("block"):
		_stop_block()

func take_damage(amount: float) -> void:
	if _is_dodging:
		return
	var adjusted: float = amount
	if _blocking:
		adjusted *= (1.0 - GameConstants.BLOCK_DAMAGE_REDUCTION)
	if combat:
		combat.take_damage(adjusted)

# --- Esquiva ---
func _start_dodge() -> void:
	var dir: Vector3 = _last_strong_direction
	if _input_direction.length() > 0.1:
		var camera_basis: Basis = camera.global_transform.basis
		dir = camera_basis * Vector3(_input_direction.x, 0.0, _input_direction.y)
		dir.y = 0.0
		dir = dir.normalized()
	_dodge_direction = dir
	_is_dodging = true
	_dodge_remaining = dodge_time
	_dodge_cooldown_remaining = dodge_cooldown
	_blocking = false
	_combat_state = CombatStateEnum.IDLE

func _process_dodge(delta: float) -> void:
	velocity.x = _dodge_direction.x * dodge_velocity
	velocity.z = _dodge_direction.z * dodge_velocity
	velocity.y = 0.0
	_dodge_remaining -= delta
	if _dodge_remaining <= 0.0:
		_is_dodging = false
		_dodge_remaining = 0.0
		velocity = Vector3.ZERO
	move_and_slide()

func _update_cooldowns(delta: float) -> void:
	if _dodge_cooldown_remaining > 0.0:
		_dodge_cooldown_remaining -= delta

# --- Callbacks ---
func _on_health_changed(current: float, max_hp: float) -> void:
	SignalBus.player_health_changed.emit(current, max_hp)

func _on_player_died() -> void:
	_combat_state = CombatStateEnum.DEAD
	SignalBus.player_died.emit()

func is_dodging() -> bool:
	return _is_dodging

func get_camera_yaw() -> float:
	return _camera_yaw
