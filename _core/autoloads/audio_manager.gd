## Maneja la musica adaptativa y SFX con pooling.
extends Node

var sfx_pool: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 16
var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player = AudioStreamPlayer.new()
	music_player.bus = &"Music"
	add_child(music_player)
	ambience_player = AudioStreamPlayer.new()
	ambience_player.bus = &"Ambience"
	add_child(ambience_player)
	for i in SFX_POOL_SIZE:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = &"SFX"
		add_child(player)
		sfx_pool.append(player)

func play_sfx(stream: AudioStream, position_3d: Vector3 = Vector3.ZERO) -> void:
	for player in sfx_pool:
		if not player.playing:
			player.stream = stream
			player.play()
			return

func play_music(stream: AudioStream, crossfade: float = 0.5) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	var tween: Tween = create_tween()
	tween.tween_property(music_player, "volume_db", -80.0, crossfade * 0.5)
	tween.tween_callback(_change_music.bind(stream))
	tween.tween_property(music_player, "volume_db", 0.0, crossfade * 0.5)

func _change_music(stream: AudioStream) -> void:
	music_player.stream = stream
	music_player.play()

func play_ambience(stream: AudioStream) -> void:
	ambience_player.stream = stream
	ambience_player.play()

func stop_ambience() -> void:
	ambience_player.stop()
