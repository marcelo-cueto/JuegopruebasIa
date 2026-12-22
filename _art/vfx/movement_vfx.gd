## Efectos visuales de movimiento (polvo de pasos, salto y aterrizaje).
## Optimizado para móvil usando GPUParticles3D ligeros con mallas simples.
class_name MovementVFX
extends Node3D

@export var step_interval_walk: float = 0.38
@export var step_interval_run: float = 0.24

var _step_timer: float = 0.0
var _step_particles: GPUParticles3D
var _burst_particles: GPUParticles3D
var _dust_material: StandardMaterial3D
var _step_sfx: AudioStreamPlayer3D


func _ready() -> void:
	_dust_material = StandardMaterial3D.new()
	_dust_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dust_material.albedo_color = Color(0.75, 0.72, 0.68, 0.55)
	_dust_material.roughness = 1.0
	_dust_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_step_particles = _create_particle_node("StepDust", 24, 0.45, 0.8, 1.4, false)
	_burst_particles = _create_particle_node("JumpLandBurst", 20, 0.50, 1.8, 3.2, true)
	add_child(_step_particles)
	add_child(_burst_particles)

	if ResourceLoader.exists("res://_audio/sfx/step_soft.wav"):
		_step_sfx = AudioStreamPlayer3D.new()
		_step_sfx.stream = load("res://_audio/sfx/step_soft.wav")
		_step_sfx.volume_db = -8.0
		add_child(_step_sfx)


func _create_particle_node(p_name: String, amount: int, lifetime: float, min_vel: float, max_vel: float, one_shot: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = p_name
	p.emitting = false
	p.one_shot = one_shot
	p.explosiveness = 1.0 if one_shot else 0.75
	p.amount = amount
	p.lifetime = lifetime

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	mat.emission_ring_radius = 0.35 if one_shot else 0.18
	mat.emission_ring_inner_radius = 0.05
	mat.emission_ring_height = 0.05
	mat.emission_ring_axis = Vector3.UP
	mat.direction = Vector3(0.0, 0.45, 0.0)
	mat.spread = 80.0 if one_shot else 45.0
	mat.initial_velocity_min = min_vel
	mat.initial_velocity_max = max_vel
	mat.gravity = Vector3(0.0, -1.2, 0.0)
	mat.scale_min = 0.08
	mat.scale_max = 0.22
	mat.color = Color(0.8, 0.78, 0.74, 0.65)
	p.process_material = mat

	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 4
	mesh.material = _dust_material
	p.draw_pass_1 = mesh
	return p


func update_footsteps(delta: float, is_moving: bool, is_on_floor: bool, is_running: bool) -> void:
	if not is_moving or not is_on_floor:
		_step_timer = 0.0
		return
	_step_timer -= delta
	if _step_timer <= 0.0:
		_step_timer = step_interval_run if is_running else step_interval_walk
		emit_step()


func emit_step() -> void:
	if _step_particles:
		_step_particles.restart()
		_step_particles.emitting = true
	if _step_sfx:
		_step_sfx.pitch_scale = randf_range(0.90, 1.12)
		_step_sfx.play()


func emit_jump() -> void:
	if _burst_particles:
		_burst_particles.restart()
		_burst_particles.emitting = true


func emit_land() -> void:
	if _burst_particles:
		_burst_particles.restart()
		_burst_particles.emitting = true
