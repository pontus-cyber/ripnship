extends Node
## Manages the 8 perks from GDD §5.10. Checks collection milestones and tracks unlocks.

var _unlocked: Array[String] = []

# Perk definitions (from GDD §5.10)
const PERKS := [
	{
		"id": "foil_sense",
		"name": "Foil Sense",
		"icon": "👁",
		"effect": "Tickets reveal the highest rarity inside before accepting",
		"unlock_desc": "Pull any 1 rare into your binder",
	},
	{
		"id": "quick_hands",
		"name": "Quick Hands",
		"icon": "⚡",
		"effect": "Pack rip animation 25% faster",
		"unlock_desc": "Collect all 5 commons",
	},
	{
		"id": "wholesale_buddy",
		"name": "Wholesale Buddy",
		"icon": "🤝",
		"effect": "Pack restock cost drops by $1",
		"unlock_desc": "Pull any 1 full art into your binder",
	},
	{
		"id": "pro_sleeves",
		"name": "Pro Sleeves",
		"icon": "🛡",
		"effect": "Sleeves snap to nearest valid card from anywhere",
		"unlock_desc": "Collect all 5 rares",
	},
	{
		"id": "reputation",
		"name": "Reputation",
		"icon": "⭐",
		"effect": "+5s on stream timer per perfect ship",
		"unlock_desc": "Reach 4.0 avg over 10+ orders",
	},
	{
		"id": "patient_friend",
		"name": "Patient Friend",
		"icon": "😌",
		"effect": "Friend mood resets 1 step per perfect ship",
		"unlock_desc": "Pull any 1 manga rare into your binder",
	},
	{
		"id": "lucky_streak",
		"name": "Lucky Streak",
		"icon": "🍀",
		"effect": "10% chance of rarity upgrade on rip",
		"unlock_desc": "Collect all 4 full arts",
	},
	{
		"id": "binder_master",
		"name": "Binder Master",
		"icon": "👑",
		"effect": "Stream day extended 3 to 4 minutes",
		"unlock_desc": "Collect every card in the set",
	},
]


func _ready() -> void:
	call_deferred("_load_from_save")


func _load_from_save() -> void:
	if SaveManager and SaveManager.has_save():
		var saved: Variant = SaveManager.get_save_value("unlocked_perks", [])
		if saved is Array:
			_unlocked.clear()
			for perk_id in saved:
				_unlocked.append(str(perk_id))


func is_unlocked(perk_id: String) -> bool:
	return perk_id in _unlocked


func get_unlocked_ids() -> Array[String]:
	return _unlocked.duplicate()


func get_all_perks() -> Array:
	return PERKS.duplicate()


func check_milestones() -> void:
	## Re-evaluates all perk unlock conditions. Call after personal rips or stat changes.
	for perk in PERKS:
		var perk_id: String = perk["id"]
		if is_unlocked(perk_id):
			continue

		if _check_condition(perk_id):
			_unlocked.append(perk_id)
			EventBus.perk_unlocked.emit(perk_id)
			print("Perk unlocked: %s" % perk["name"])


func get_progress(perk_id: String) -> float:
	## Returns 0.0 to 1.0 progress toward unlocking a perk.
	if is_unlocked(perk_id):
		return 1.0
	return _get_progress_value(perk_id)


func _check_condition(perk_id: String) -> bool:
	match perk_id:
		"foil_sense":
			return Binder.has_any_of_rarity("rare")
		"quick_hands":
			return Binder.has_all_of_rarity("common")
		"wholesale_buddy":
			return Binder.has_any_of_rarity("fullart")
		"pro_sleeves":
			return Binder.has_all_of_rarity("rare")
		"reputation":
			return Economy.orders_done >= 10 and Economy.get_average_rating() >= 4.0
		"patient_friend":
			return Binder.has_any_of_rarity("manga")
		"lucky_streak":
			return Binder.has_all_of_rarity("fullart")
		"binder_master":
			return Binder.get_set_completion() >= 1.0
		_:
			return false


func _get_progress_value(perk_id: String) -> float:
	match perk_id:
		"foil_sense":
			return 1.0 if Binder.has_any_of_rarity("rare") else 0.0
		"quick_hands":
			var owned := 0
			for card in CardDatabase.get_cards_by_rarity("common"):
				if Binder.has_card(card.get("id", "")):
					owned += 1
			return float(owned) / 5.0
		"wholesale_buddy":
			return 1.0 if Binder.has_any_of_rarity("fullart") else 0.0
		"pro_sleeves":
			var owned := 0
			for card in CardDatabase.get_cards_by_rarity("rare"):
				if Binder.has_card(card.get("id", "")):
					owned += 1
			return float(owned) / 5.0
		"reputation":
			if Economy.orders_done < 10:
				return float(Economy.orders_done) / 10.0
			return minf(1.0, Economy.get_average_rating() / 4.0)
		"patient_friend":
			return 1.0 if Binder.has_any_of_rarity("manga") else 0.0
		"lucky_streak":
			var owned := 0
			for card in CardDatabase.get_cards_by_rarity("fullart"):
				if Binder.has_card(card.get("id", "")):
					owned += 1
			return float(owned) / 4.0
		"binder_master":
			return Binder.get_set_completion()
		_:
			return 0.0


func reset() -> void:
	_unlocked.clear()
