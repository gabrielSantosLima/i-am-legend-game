class_name Inventory
extends RefCounted
## Item counts independent of nodes, so it can be tested and serialized.

signal changed(item_id: StringName, amount: int)

var _items: Dictionary = {}


func add(item_id: StringName, amount: int = 1) -> void:
	if amount == 0:
		return
	var next := maxi(count(item_id) + amount, 0)
	if next == 0:
		_items.erase(str(item_id))
	else:
		_items[str(item_id)] = next
	changed.emit(item_id, next)


func remove(item_id: StringName, amount: int = 1) -> bool:
	if not has(item_id, amount):
		return false
	add(item_id, -amount)
	return true


func count(item_id: StringName) -> int:
	return int(_items.get(str(item_id), 0))


func has(item_id: StringName, amount: int = 1) -> bool:
	return count(item_id) >= amount


func clear() -> void:
	_items.clear()


func snapshot() -> Dictionary:
	return _items.duplicate(true)


func restore(data: Dictionary) -> void:
	_items.clear()
	for key: Variant in data:
		_items[str(key)] = int(data[key])
