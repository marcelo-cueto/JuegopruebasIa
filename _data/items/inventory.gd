## Sistema de inventario del jugador.
## Maneja items, equipamiento y consumibles.
class_name Inventory
extends Node

signal item_added(item: ItemResource, slot: int)
signal item_removed(item: ItemResource, slot: int)
signal equipment_changed(slot: int, item: ItemResource)
signal inventory_changed()

const BASE_SLOTS: int = 40
const UPGRADED_SLOTS: int = 60

# --- Slots de items ---
var items: Array[ItemResource] = []
var _max_slots: int = BASE_SLOTS
var _upgraded: bool = false

# --- Equipamiento (6 slots) ---
enum EquipSlot {
	WEAPON = 0,
	ARMOR = 1,
	HELMET = 2,
	GLOVES = 3,
	ACCESSORY_1 = 4,
	ACCESSORY_2 = 5,
}
var equipment: Array[ItemResource] = [null, null, null, null, null, null]

# --- Consumible rapido ---
var quick_item: ItemResource = null

# --- Monedas ---
var coins: int = 0

func _ready() -> void:
	items.resize(_max_slots)
	for i in items.size():
		items[i] = null

func upgrade_slots() -> void:
	if _upgraded:
		return
	_max_slots = UPGRADED_SLOTS
	items.resize(_max_slots)
	_upgraded = true
	inventory_changed.emit()

## Agrega un item al primer slot vacio. Retorna true si pudo.
func add_item(item: ItemResource) -> bool:
	if item == null:
		return false
	if item.stackable:
		for i in items.size():
			if items[i] and items[i].item_id == item.item_id:
				return true
	for i in items.size():
		if items[i] == null:
			items[i] = item
			item_added.emit(item, i)
			inventory_changed.emit()
			return true
	return false

## Remueve un item del slot indicado.
func remove_item(slot: int) -> ItemResource:
	if slot < 0 or slot >= items.size():
		return null
	var item: ItemResource = items[slot]
	items[slot] = null
	if item:
		item_removed.emit(item, slot)
		inventory_changed.emit()
	return item

## Equipa un item desde el inventario al slot correspondiente.
func equip(inventory_slot: int) -> bool:
	var item: ItemResource = items[inventory_slot]
	if item == null:
		return false
	var target_slot: int = _get_equip_slot_for_type(item.item_type)
	if target_slot < 0:
		return false
	var old_item: ItemResource = equipment[target_slot]
	equipment[target_slot] = item
	items[inventory_slot] = old_item
	equipment_changed.emit(target_slot, item)
	inventory_changed.emit()
	return true

## Desequipa un slot de equipamiento y lo manda al inventario.
func unequip(equip_slot: int) -> bool:
	if equip_slot < 0 or equip_slot >= equipment.size():
		return false
	var item: ItemResource = equipment[equip_slot]
	if item == null:
		return false
	if not add_item(item):
		return false
	equipment[equip_slot] = null
	equipment_changed.emit(equip_slot, null)
	return true

## Usa un consumible (pocion, elixir).
func use_item(slot: int) -> bool:
	var item: ItemResource = items[slot]
	if item == null or item.item_type != ItemResource.ItemType.CONSUMABLE:
		return false
	items[slot] = null
	inventory_changed.emit()
	return true

## Calcula los stats totales del equipamiento.
func get_equipment_stats() -> Dictionary:
	var stats: Dictionary = {}
	for equip in equipment:
		if equip == null:
			continue
		for key in equip.stat_bonuses:
			stats[key] = stats.get(key, 0.0) + equip.stat_bonuses[key]
	return stats

func _get_equip_slot_for_type(item_type: int) -> int:
	match item_type:
		ItemResource.ItemType.WEAPON: return EquipSlot.WEAPON
		ItemResource.ItemType.ARMOR: return EquipSlot.ARMOR
		ItemResource.ItemType.HELMET: return EquipSlot.HELMET
		ItemResource.ItemType.GLOVES: return EquipSlot.GLOVES
		ItemResource.ItemType.ACCESSORY: return EquipSlot.ACCESSORY_1 if equipment[EquipSlot.ACCESSORY_1] == null else EquipSlot.ACCESSORY_2
	return -1

func has_free_slot() -> bool:
	for item in items:
		if item == null:
			return true
	return false

func get_item_count() -> int:
	var count: int = 0
	for item in items:
		if item != null:
			count += 1
	return count
