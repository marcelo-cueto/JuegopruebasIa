extends Node

var next_scene: String = ""

func _ready() -> void:
	if next_scene != "":
		get_tree().change_scene_to_file(next_scene)
