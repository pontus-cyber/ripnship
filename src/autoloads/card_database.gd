extends Node
## Holds all card data for the active content pack. Lookup by ID, filter by rarity, roll packs.

var _cards: Array[Dictionary] = []
var _cards_by_id: Dictionary = {}
var _cards_by_rarity: Dictionary = {}
var _manifest: Dictionary = {}


func initialize(cards_data: Array[Dictionary], manifest: Dictionary) -> void:
	_cards = cards_data
	_manifest = manifest
	_cards_by_id.clear()
	_cards_by_rarity.clear()

	for card in _cards:
		var card_id: String = card.get("id", "")
		_cards_by_id[card_id] = card

		var rarity: String = card.get("rarity", "common")
		if not _cards_by_rarity.has(rarity):
			_cards_by_rarity[rarity] = []
		_cards_by_rarity[rarity].append(card)


func get_card(card_id: String) -> Dictionary:
	return _cards_by_id.get(card_id, {})


func get_all_cards() -> Array[Dictionary]:
	return _cards


func get_cards_by_rarity(rarity: String) -> Array:
	return _cards_by_rarity.get(rarity, [])


func get_card_count() -> int:
	return _cards.size()


func roll_pack() -> Dictionary:
	## Rolls a pack of 5 cards: 4 commons + 1 hit (rare/fullart/manga).
	## Returns { "cards": Array[Dictionary], "hit_card": Dictionary, "hit_position": int, "total_value": float }
	var pack_config: Dictionary = _manifest.get("pack_config", {})
	var hit_probs: Dictionary = pack_config.get("hit_probabilities", {
		"rare": 0.70, "fullart": 0.25, "manga": 0.05
	})

	# Roll the hit card rarity
	var hit_rarity := _roll_hit_rarity(hit_probs)

	# Check for Lucky Streak perk (rare → fullart upgrade)
	if PerksManager and PerksManager.is_unlocked("lucky_streak"):
		if hit_rarity == "rare" and randf() < 0.10:
			hit_rarity = "fullart"
		elif hit_rarity == "fullart" and randf() < 0.10:
			hit_rarity = "manga"

	# Pick 4 random commons
	var commons: Array = get_cards_by_rarity("common")
	var pack_cards: Array[Dictionary] = []
	for i in range(4):
		pack_cards.append(commons[randi() % commons.size()])

	# Pick 1 hit card
	var hits: Array = get_cards_by_rarity(hit_rarity)
	var hit_card: Dictionary = hits[randi() % hits.size()]
	pack_cards.append(hit_card)

	# Shuffle so hit can appear at any position
	pack_cards.shuffle()
	var hit_position: int = pack_cards.find(hit_card)

	# Calculate total value
	var total_value: float = 0.0
	for card in pack_cards:
		total_value += card.get("value", 0.0)

	return {
		"cards": pack_cards,
		"hit_card": hit_card,
		"hit_position": hit_position,
		"total_value": total_value,
	}


func _roll_hit_rarity(probabilities: Dictionary) -> String:
	var roll := randf()
	var manga_chance: float = probabilities.get("manga", 0.05)
	var fullart_chance: float = probabilities.get("fullart", 0.25)

	if roll < manga_chance:
		return "manga"
	elif roll < manga_chance + fullart_chance:
		return "fullart"
	else:
		return "rare"
