## HUD de interacción y diálogo corto in-game (mobile-first + teclado/mouse).
class_name DialogueHUD
extends CanvasLayer

signal dialogue_started
signal dialogue_finished
signal choice_selected(choice_id: String)

@onready var prompt_panel: PanelContainer = $PromptPanel
@onready var prompt_label: Label = $PromptPanel/PromptLabel
@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/VBox/SpeakerLabel
@onready var text_label: RichTextLabel = $DialoguePanel/VBox/TextLabel
@onready var choices_box: VBoxContainer = $DialoguePanel/VBox/ChoicesBox
@onready var continue_hint: Label = $DialoguePanel/VBox/ContinueHint

var _active_interactable: Node = null
var _lines: Array[Dictionary] = []
var _line_index: int = 0
var _is_open: bool = false
var _waiting_choice: bool = false


func _ready() -> void:
	add_to_group("dialogue_hud")
	prompt_panel.visible = false
	dialogue_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open or _waiting_choice:
		return
	if (event.is_action_pressed("interact") and not event.is_echo()) or (event.is_action_pressed("jump") and not event.is_echo()) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		_advance_line()
		get_viewport().set_input_as_handled()


func show_prompt(text: String, source: Node) -> void:
	if _is_open:
		return
	_active_interactable = source
	prompt_label.text = text
	prompt_panel.visible = true


func hide_prompt(source: Node) -> void:
	if _active_interactable == source:
		_active_interactable = null
		prompt_panel.visible = false


func start_dialogue(lines: Array[Dictionary]) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_line_index = 0
	_is_open = true
	_waiting_choice = false
	prompt_panel.visible = false
	dialogue_panel.visible = true
	dialogue_started.emit()
	_show_current_line()


func _show_current_line() -> void:
	for child in choices_box.get_children():
		child.queue_free()

	var entry: Dictionary = _lines[_line_index]
	speaker_label.text = entry.get("speaker", "")
	text_label.text = entry.get("text", "")

	var choices: Array = entry.get("choices", [])
	if choices.size() > 0:
		_waiting_choice = true
		continue_hint.visible = false
		for ch in choices:
			var btn := Button.new()
			btn.text = ch.get("label", "...")
			var cid: String = ch.get("id", "")
			btn.pressed.connect(func() -> void: _on_choice_pressed(cid))
			choices_box.add_child(btn)
	else:
		_waiting_choice = false
		continue_hint.visible = true


func _on_choice_pressed(choice_id: String) -> void:
	_waiting_choice = false
	choice_selected.emit(choice_id)
	_advance_line()


func _advance_line() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		_close_dialogue()
	else:
		_show_current_line()


func _close_dialogue() -> void:
	_is_open = false
	_waiting_choice = false
	dialogue_panel.visible = false
	dialogue_finished.emit()
	if _active_interactable:
		prompt_panel.visible = true
