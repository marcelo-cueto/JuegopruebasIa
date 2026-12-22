## Estado de quests, tracking y recompensas.
extends Node

var active_quests: Dictionary = {}
var completed_quests: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func start_quest(quest_id: String) -> void:
	if completed_quests.has(quest_id):
		return
	active_quests[quest_id] = {"stage": 0}
	SignalBus.quest_started.emit(quest_id)

func advance_quest(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	active_quests[quest_id]["stage"] += 1
	SignalBus.quest_advanced.emit(quest_id, active_quests[quest_id]["stage"])

func complete_quest(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	completed_quests[quest_id] = true
	active_quests.erase(quest_id)
	SignalBus.quest_completed.emit(quest_id)

func fail_quest(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	active_quests.erase(quest_id)
	SignalBus.quest_failed.emit(quest_id)

func is_quest_active(quest_id: String) -> bool:
	return active_quests.has(quest_id)

func is_quest_completed(quest_id: String) -> bool:
	return completed_quests.has(quest_id)

func get_quest_stage(quest_id: String) -> int:
	if active_quests.has(quest_id):
		return active_quests[quest_id]["stage"]
	return -1
