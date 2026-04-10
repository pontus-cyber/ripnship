extends Node
## Personal card collection. Only tracks cards from personal rips (not customer orders).
## Survives across sessions via SaveManager.

# { card_id: count }
var _collection: Dictionary = {}


func _ready() -> void:
	call_deferred("_load_from_save")


func _load_from_save() -> void:
	if SaveManager and SaveManager.has_save():
		var saved: Variant = SaveManager.get_save_value("collection", {})
		if saved is Dictionary:
			_collection = saved


func add_card(card: Dictionary) -> void:
	var card_id: String = card.get("id", "")
	if card_id.is_empty():
		return
	if not _collection.has(card_id):
		_collection[card_id] = 0
	_collection[card_id] += 1
	EventBus.card_collected.emit(card)


func get_count(card_id: String) -> int:
	return _collection.get(card_id, 0)


func has_card(card_id: String) -> bool:
	return _collection.get(card_id, 0) > 0


func get_collection() -> Dictionary:
	return _collection.duplicate()


func get_unique_count() -> int:
	var count := 0
	for card_id in _collection:
		if _collection[card_id] > 0:
			count += 1
	return count


func get_set_completion() -> float:
	## Returns 0.0 to 1.0 based on unique cards owned vs total cards in set.
	var total: int = CardDatabase.get_card_count()
	if total == 0:
		return 0.0
	return float(get_unique_count()) / float(total)


func has_all_of_rarity(rarity: String) -> bool:
	var cards_of_rarity: Array = CardDatabase.get_cards_by_rarity(rarity)
	for card in cards_of_rarity:
		if not has_card(card.get("id", "")):
			return false
	return true


func has_any_of_rarity(rarity: String) -> bool:
	var cards_of_rarity: Array = CardDatabase.get_cards_by_rarity(rarity)
	for card in cards_of_rarity:
		if has_card(card.get("id", "")):
			return true
	return false


func reset() -> void:
	_collection.clear()
