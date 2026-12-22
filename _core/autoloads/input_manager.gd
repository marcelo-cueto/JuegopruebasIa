## Mapeo unificado de input (touch, teclado, gamepad).
extends Node

var _touch_active: bool = false
var _touch_position: Vector2 = Vector2.ZERO
var _touch_start: Vector2 = Vector2.ZERO
var _swipe_threshold: float = 50.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_touch_active = event.pressed
		_touch_position = event.position
		if event.pressed:
			_touch_start = event.position
	if event is InputEventScreenDrag:
		_touch_position = event.position

func get_move_direction() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")

func is_action_just_pressed(action: String) -> bool:
	return Input.is_action_just_pressed(action)

func is_action_pressed(action: String) -> bool:
	return Input.is_action_pressed(action)

func get_touch_position() -> Vector2:
	return _touch_position

func is_touch_active() -> bool:
	return _touch_active

func get_swipe_direction() -> Vector2:
	if not _touch_active:
		return Vector2.ZERO
	return _touch_position - _touch_start

func was_swipe() -> bool:
	return get_swipe_direction().length() > _swipe_threshold
