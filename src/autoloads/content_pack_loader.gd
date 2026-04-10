extends Node
## Loads content packs from res://content_packs/. Reads manifest.json and all card JSONs.
## Provides the active pack's data to CardDatabase.

var _active_pack_id: String = ""
var _manifest: Dictionary = {}
var _cards_data: Array[Dictionary] = []


func _ready() -> void:
	# Load default content pack on startup
	load_pack("laundry_day_legends")


func load_pack(pack_id: String) -> bool:
	var base_path := "res://content_packs/%s/" % pack_id
	var manifest_path := base_path + "manifest.json"

	if not ResourceLoader.exists(manifest_path):
		push_error("Content pack manifest not found: %s" % manifest_path)
		return false

	# Load manifest
	var manifest_file := FileAccess.open(manifest_path, FileAccess.READ)
	if manifest_file == null:
		push_error("Failed to open manifest: %s" % manifest_path)
		return false

	var manifest_text := manifest_file.get_as_text()
	manifest_file.close()

	var json := JSON.new()
	var parse_result := json.parse(manifest_text)
	if parse_result != OK:
		push_error("Failed to parse manifest JSON: %s" % json.get_error_message())
		return false

	_manifest = json.data
	_active_pack_id = pack_id

	# Load all card data
	_cards_data.clear()
	var cards_path := base_path + "cards/"

	for card_id: String in _manifest.get("cards", []):
		var card_path := cards_path + card_id + ".json"
		var card_data := _load_json(card_path)
		if card_data.size() > 0:
			_cards_data.append(card_data)
		else:
			push_warning("Failed to load card: %s" % card_path)

	# Push to CardDatabase
	if CardDatabase:
		CardDatabase.initialize(_cards_data, _manifest)

	print("Content pack loaded: %s (%d cards)" % [_manifest.get("name", pack_id), _cards_data.size()])
	return true


func get_active_pack_id() -> String:
	return _active_pack_id


func get_manifest() -> Dictionary:
	return _manifest


func _load_json(path: String) -> Dictionary:
	if not ResourceLoader.exists(path):
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}

	var text := file.get_as_text()
	file.close()

	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("JSON parse error in %s: %s" % [path, json.get_error_message()])
		return {}

	return json.data
