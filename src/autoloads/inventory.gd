extends Node
## Tracks pack, sleeve, and toploader counts. Buy and consume operations.

var _counts: Dictionary = {
	"packs": 5,
	"sleeves": 20,
	"toploaders": 5,
}


func _ready() -> void:
	call_deferred("_load_from_save")


func _load_from_save() -> void:
	if SaveManager and SaveManager.has_save():
		_counts["packs"] = int(SaveManager.get_save_value("pack_inventory", 5))
		_counts["sleeves"] = int(SaveManager.get_save_value("sleeve_inventory", 20))
		_counts["toploaders"] = int(SaveManager.get_save_value("toploader_inventory", 5))


func get_count(item: String) -> int:
	return _counts.get(item, 0)


func has_enough(item: String, count: int) -> bool:
	return get_count(item) >= count


func consume(item: String, count: int = 1) -> bool:
	if not has_enough(item, count):
		EventBus.inventory_empty.emit(item)
		return false
	_counts[item] -= count
	EventBus.inventory_changed.emit(item, _counts[item])
	if _counts[item] <= 0:
		EventBus.inventory_empty.emit(item)
	return true


func add(item: String, count: int = 1) -> void:
	if not _counts.has(item):
		_counts[item] = 0
	_counts[item] += count
	EventBus.inventory_changed.emit(item, _counts[item])


func reset_to_starter_kit(manifest: Dictionary) -> void:
	var starter: Dictionary = manifest.get("starter_kit", {})
	_counts["packs"] = starter.get("packs", 5)
	_counts["sleeves"] = starter.get("sleeves", 20)
	_counts["toploaders"] = starter.get("toploaders", 5)
