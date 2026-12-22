## Estado global del juego.
extends Node

var current_save: int = -1
var difficulty: int = 0
var play_time: float = 0.0

var player_level: int = 1
var player_xp: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	play_time += delta
