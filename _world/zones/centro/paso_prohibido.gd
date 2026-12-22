## Escena 1: La Gran Muralla y El Paso Prohibido.
## Maneja colisiones del mapa, micro-intro de cámara, diálogos, mini-puzzle y progreso.
extends Node3D

@onready var map_model: Node3D = $MapModel
@onready var itzael: ItzaelController = $Itzael
@onready var player_cam: Camera3D = $Itzael/SpringArm3D/Camera3D
@onready var intro_cam: Camera3D = $IntroCamera
@onready var dialogue_hud: DialogueHUD = $DialogueHUD

@onready var brazier_kan_w: OmniLight3D = $BrazierKanW
@onready var brazier_vrir_w: OmniLight3D = $BrazierVrirW
@onready var third_symbol_light: OmniLight3D = $ThirdSymbolLight

var _kan_seal_timer: float = 0.0
var _vrir_seal_timer: float = 0.0
var _puzzle_solved: bool = false
var _guard_resolved: bool = false
var _north_entered: bool = false
var _sfx_player: AudioStreamPlayer = null
var _ambience_player: AudioStreamPlayer = null


func _ready() -> void:
	if map_model:
		_generate_map_collisions(map_model)

	dialogue_hud.dialogue_started.connect(func() -> void:
		if itzael: itzael.controls_locked = true
	)
	dialogue_hud.dialogue_finished.connect(func() -> void:
		if itzael: itzael.controls_locked = false
	)
	dialogue_hud.choice_selected.connect(_on_dialogue_choice)

	_connect_interactables()
	_setup_audio()
	_play_guard_idle($GuardiaKan)
	_play_guard_idle($GuardiaVrir)
	_play_intro_pan()


func _process(delta: float) -> void:
	if _puzzle_solved:
		return
	if _kan_seal_timer > 0.0:
		_kan_seal_timer -= delta
		if _kan_seal_timer <= 0.0:
			brazier_kan_w.light_energy = 2.5
	if _vrir_seal_timer > 0.0:
		_vrir_seal_timer -= delta
		if _vrir_seal_timer <= 0.0:
			brazier_vrir_w.light_energy = 2.5


func _generate_map_collisions(node: Node) -> void:
	if node is MeshInstance3D:
		var n: String = node.name
		if not (n.begins_with("Path_Slab_") or n.begins_with("Kan_Tree_Canopy_") or n.begins_with("Kan_Tree_PalmFrond_") or n.begins_with("Kan_Cenote_Water") or n.begins_with("ThirdSymbol_")):
			node.create_trimesh_collision()
	for child in node.get_children():
		_generate_map_collisions(child)


func _play_guard_idle(guard_node: Node) -> void:
	if not guard_node:
		return
	var ap := _find_animation_player(guard_node)
	if not ap:
		return
	for anim_name in ap.get_animation_list():
		if anim_name.ends_with("Idle"):
			ap.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
			ap.play(anim_name)
			return


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null


func _setup_audio() -> void:
	_sfx_player = AudioStreamPlayer.new()
	add_child(_sfx_player)
	if ResourceLoader.exists("res://_audio/ambience/wind_franja.wav"):
		_ambience_player = AudioStreamPlayer.new()
		var stream: AudioStreamWAV = load("res://_audio/ambience/wind_franja.wav")
		if stream:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_ambience_player.stream = stream
		_ambience_player.volume_db = -14.0
		add_child(_ambience_player)
		_ambience_player.play()


func _play_sfx(path: String) -> void:
	if _sfx_player and ResourceLoader.exists(path):
		_sfx_player.stream = load(path)
		_sfx_player.play()


func _connect_interactables() -> void:
	$Interactable_AltarKan.interacted.connect(func(_p: Node3D) -> void:
		dialogue_hud.start_dialogue([
			{"speaker": "Itzael", "text": "Piedra de sacrificio Kan. El rojo esta fresco... alguien estuvo rezando por guerra."}
		])
	)
	$Interactable_EstelaVrir.interacted.connect(func(_p: Node3D) -> void:
		dialogue_hud.start_dialogue([
			{"speaker": "Itzael", "text": "Runas de advertencia viricas: 'Prohibido el paso a sangre mezclada'."}
		])
	)
	$Interactable_SelloKan.interacted.connect(_on_sello_kan)
	$Interactable_SelloVrir.interacted.connect(_on_sello_vrir)
	$Interactable_GuardiaKan.interacted.connect(_on_guard_interact)
	$NorthExitZone.body_entered.connect(_on_north_exit_entered)


func _play_intro_pan() -> void:
	if not intro_cam or not player_cam:
		_start_veit_reunion()
		return
	if itzael:
		itzael.controls_locked = true
	intro_cam.current = true
	intro_cam.global_position = Vector3(0.0, 11.5, 11.5)
	intro_cam.look_at(Vector3(0.0, 8.0, 0.0), Vector3.UP)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(intro_cam, "global_position", player_cam.global_position, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(intro_cam, "global_rotation", player_cam.global_rotation, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

	player_cam.current = true
	_start_veit_reunion()


func _start_veit_reunion() -> void:
	dialogue_hud.start_dialogue([
		{"speaker": "Veit", "text": "Llegaste. El cielo se cierra mas rapido de lo que creia."},
		{"speaker": "Itzael", "text": "Siete anos sin una palabra, Veit. Y ahora me buscas aca?"},
		{"speaker": "Veit", "text": "No vine a pedirte perdon. Kan y Vrir estan movilizando tropas. Tenemos que cruzar el arco antes de que lo sellen."},
		{"speaker": "Itzael", "text": "...Veamos que pasa en la puerta."}
	])


func _on_sello_kan(_p: Node3D) -> void:
	if _puzzle_solved:
		return
	_kan_seal_timer = 20.0
	brazier_kan_w.light_energy = 7.5
	_play_sfx("res://_audio/sfx/brazier_ignite.wav")
	_check_puzzle()


func _on_sello_vrir(_p: Node3D) -> void:
	if _puzzle_solved:
		return
	_vrir_seal_timer = 20.0
	brazier_vrir_w.light_energy = 7.5
	_play_sfx("res://_audio/sfx/brazier_ignite.wav")
	_check_puzzle()


func _check_puzzle() -> void:
	if _kan_seal_timer > 0.0 and _vrir_seal_timer > 0.0:
		_puzzle_solved = true
		third_symbol_light.light_energy = 8.0
		_play_sfx("res://_audio/sfx/third_symbol_pulse.wav")
		dialogue_hud.start_dialogue([
			{"speaker": "Veit", "text": "Las dos magias encendieron el Tercer Simbolo... Ningun puro de Kan o Vrir pudo hacer eso jamas."}
		])
	elif _kan_seal_timer > 0.0:
		dialogue_hud.start_dialogue([
			{"speaker": "Itzael", "text": "El brasero Kan respondio al calor de mi sangre. Falta activar el sello frio del lado norte antes de que se apague."}
		])
	elif _vrir_seal_timer > 0.0:
		dialogue_hud.start_dialogue([
			{"speaker": "Itzael", "text": "La runa Vrir brillo con escarcha. Falta encender el brasero Kan del lado sur antes de que se enfrie."}
		])


func _on_guard_interact(_p: Node3D) -> void:
	if _guard_resolved:
		dialogue_hud.start_dialogue([
			{"speaker": "Guardia de Kan", "text": "Cruza de una vez, mestizo. No te quiero ver rondando el templo."}
		])
		return
	dialogue_hud.start_dialogue([
		{
			"speaker": "Guardia de Kan",
			"text": "Alto, mestizo. Ningun hijo sin linaje cruza el Paso Prohibido hoy.",
			"choices": [
				{"id": "kan", "label": "[Kan] La sangre que llevo tambien camina bajo la Luna Roja."},
				{"id": "vrir", "label": "[Vrir] Mi padre es runemaster. Dejanos pasar."},
				{"id": "combat", "label": "[Desenvainar] No vine a pedir permiso."}
			]
		}
	])


func _on_dialogue_choice(choice_id: String) -> void:
	_guard_resolved = true
	match choice_id:
		"kan":
			dialogue_hud.start_dialogue([
				{"speaker": "Guardia de Kan", "text": "Hablas como un hijo de Na'Kaan... pero tu rostro te delata. Pasa, antes de que cambie de opinion."}
			])
		"vrir":
			dialogue_hud.start_dialogue([
				{"speaker": "Veit", "text": "(Muestra su mano con runas) El paso es libre por ley antigua. Apartate."},
				{"speaker": "Guardia de Kan", "text": "Tsk... los viricos siempre con sus leyes. Crucen."}
			])
		"combat":
			dialogue_hud.start_dialogue([
				{"speaker": "Guardia de Kan", "text": "Atrevete a alzar esa hoja aqui y seras ofrenda! ...Aunque con la conjuncion cerca, no desperdiciare sangre en la puerta. Pasa."}
			])


func _on_north_exit_entered(body: Node3D) -> void:
	if _north_entered or not body.is_in_group("player"):
		return
	_north_entered = true
	dialogue_hud.start_dialogue([
		{"speaker": "Veit", "text": "Bienvenido al norte, hijo. Aca las runas no perdonan. No bajes la guardia."}
	])
