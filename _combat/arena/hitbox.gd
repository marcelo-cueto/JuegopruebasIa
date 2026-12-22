## Hitbox para ataques melee. Detecta colisiones con hurtboxes enemigas.
class_name Hitbox
extends Area3D

var damage: float = 0.0
var knockback: float = 5.0
var attacker: Node = null

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func set_damage(value: float, kb: float = 5.0) -> void:
	damage = value
	knockback = kb

func _on_area_entered(area: Area3D) -> void:
	_deal_damage(area.get_parent())

func _on_body_entered(body: Node3D) -> void:
	_deal_damage(body)

func _deal_damage(target: Node) -> void:
	if target == attacker:
		return
	var combat: CombatComponent = target.get_node_or_null("CombatComponent") if target else null
	if combat:
		if attacker and attacker == target:
			return
		combat.take_damage(damage)
		var dir: Vector3 = (target.global_position - global_position).normalized()
		if target is CharacterBody3D:
			target.velocity += dir * knockback
