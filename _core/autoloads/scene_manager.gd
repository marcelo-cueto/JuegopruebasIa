## Maneja la carga de escenas con transiciones.
extends Node

var _loading_screen_path: String = "res://_scenes/loading_screen.tscn"
var _current_scene: String = ""

func change_scene(path: String) -> void:
	_current_scene = path
	get_tree().change_scene_to_file(path)

func change_scene_with_loading(path: String) -> void:
	_current_scene = path
	if ResourceLoader.exists(_loading_screen_path):
		var loader: Node = load(_loading_screen_path).instantiate()
		loader.next_scene = path
		get_tree().root.add_child(loader)
	else:
		change_scene(path)

func get_current_scene() -> String:
	return _current_scene
