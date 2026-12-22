extends Node

func _ready() -> void:
	call_deferred("_start_game")

func _start_game() -> void:
	get_tree().change_scene_to_file("res://_world/zones/centro/paso_prohibido.tscn")
