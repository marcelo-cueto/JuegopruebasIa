## Proyectil generico para hechizos.
class_name Projectile
extends Area3D

var speed: float = 15.0
var damage: float = 0.0
var lifetime: float = 3.0
var direction: Vector3 = Vector3.FORWARD
var caster: Node = null

func _ready() -> void:
	body_entered.connect(_on_hit)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_hit(body: Node3D) -> void:
	if body == caster:
		return
	var combat: CombatComponent = body.get_node_or_null("CombatComponent") if body else null
	if combat:
		combat.take_damage(damage)
	queue_free()
