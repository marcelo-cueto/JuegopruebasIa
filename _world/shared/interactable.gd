## Componente reutilizable para objetos/NPCs interactivos con tecla F o toque.
class_name Interactable
extends Area3D

signal interacted(player: Node3D)

@export var prompt_text: String = "[F] Interactuar"
@export var one_shot: bool = false

var _player_inside: Node3D = null
var _used: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if _used and one_shot:
		return
	if _player_inside == null:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		trigger_interaction()
		get_viewport().set_input_as_handled()


func trigger_interaction() -> void:
	if _used and one_shot:
		return
	if one_shot:
		_used = true
	interacted.emit(_player_inside)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if _used and one_shot:
			return
		_player_inside = body
		SignalBus.show_notification.emit(prompt_text) if SignalBus.has_signal("show_notification") else null
		get_tree().call_group("dialogue_hud", "show_prompt", prompt_text, self)


func _on_body_exited(body: Node3D) -> void:
	if body == _player_inside:
		_player_inside = null
		get_tree().call_group("dialogue_hud", "hide_prompt", self)
