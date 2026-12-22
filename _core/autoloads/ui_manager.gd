## Maneja HUD, popups y notificaciones.
extends Node

var hud: CanvasLayer
var _notification_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func show_notification(text: String, duration: float = 2.0) -> void:
	if _notification_label == null:
		_notification_label = Label.new()
		_notification_label.add_theme_font_size_override("font_size", 18)
		_notification_label.add_theme_color_override("font_color", Color.WHITE)
		_notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_notification_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_notification_label.anchors_preset = Control.PRESET_CENTER_TOP
		_notification_label.anchor_top = 0.05
	if not _notification_label.is_inside_tree():
		var root: Window = get_tree().root
		root.add_child(_notification_label)
	_notification_label.text = text
	_notification_label.visible = true
	var tween: Tween = create_tween()
	tween.tween_property(_notification_label, "modulate:a", 1.0, 0.2)
	tween.tween_interval(duration)
	tween.tween_property(_notification_label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): _notification_label.visible = false)

func set_hud(hud_instance: CanvasLayer) -> void:
	hud = hud_instance

func remove_hud() -> void:
	if hud:
		hud.queue_free()
		hud = null
