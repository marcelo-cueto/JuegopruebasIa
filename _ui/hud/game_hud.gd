## HUD in-game. Muestra HP, SA, VOL, Postura y cooldowns.
class_name GameHUD
extends CanvasLayer

# --- Barras de recursos ---
@onready var hp_bar: ProgressBar = $MarginContainer/VBoxContainer/ResourceBars/HPBar
@onready var hp_label: Label = $MarginContainer/VBoxContainer/ResourceBars/HPBar/Label
@onready var sa_bar: ProgressBar = $MarginContainer/VBoxContainer/ResourceBars/SABar
@onready var vol_bar: ProgressBar = $MarginContainer/VBoxContainer/ResourceBars/VOLBar
@onready var postura_bar: ProgressBar = $MarginContainer/VBoxContainer/PosturaBar

# --- Skills ---
@onready var skill1_cd: TextureProgressBar = $MarginContainer/VBoxContainer/SkillBar/Skill1/CDBar
@onready var skill2_cd: TextureProgressBar = $MarginContainer/VBoxContainer/SkillBar/Skill2/CDBar
@onready var skill1_label: Label = $MarginContainer/VBoxContainer/SkillBar/Skill1/Label
@onready var skill2_label: Label = $MarginContainer/VBoxContainer/SkillBar/Skill2/Label

func _ready() -> void:
	SignalBus.player_health_changed.connect(_on_hp_changed)
	SignalBus.player_sa_changed.connect(_on_sa_changed)
	SignalBus.player_vol_changed.connect(_on_vol_changed)
	SignalBus.player_postura_changed.connect(_on_postura_changed)
	SignalBus.loot_picked_up.connect(_on_loot_picked)

func _on_loot_picked(item: ItemResource) -> void:
	UIManager.show_notification("[%s] %s obtenido" % [item.get_tier_name(), item.item_name], 3.0)

func _on_hp_changed(current: float, max_hp: float) -> void:
	hp_bar.max_value = max_hp
	hp_bar.value = current
	hp_label.text = "%d / %d" % [int(current), int(max_hp)]

func _on_sa_changed(current: float, max_sa: float) -> void:
	sa_bar.max_value = max_sa
	sa_bar.value = current

func _on_vol_changed(current: float, max_vol: float) -> void:
	vol_bar.max_value = max_vol
	vol_bar.value = current

func _on_postura_changed(current: float, max_pos: float) -> void:
	postura_bar.max_value = max_pos
	postura_bar.value = current

func _process(_delta: float) -> void:
	_update_skill_cooldowns()

func _update_skill_cooldowns() -> void:
	var player: ItzaelController = get_tree().get_first_node_in_group("player") as ItzaelController
	if not player or not player.combat:
		return
	var combat: CombatComponent = player.combat
	if combat.abilities.size() > 0:
		var cd: float = combat.get_cooldown_remaining(0)
		var max_cd: float = combat.abilities[0].cooldown
		skill1_cd.max_value = max_cd
		skill1_cd.value = max_cd - cd
		skill1_label.text = combat.abilities[0].ability_name
	if combat.abilities.size() > 1:
		var cd: float = combat.get_cooldown_remaining(1)
		var max_cd: float = combat.abilities[1].cooldown
		skill2_cd.max_value = max_cd
		skill2_cd.value = max_cd - cd
		skill2_label.text = combat.abilities[1].ability_name
