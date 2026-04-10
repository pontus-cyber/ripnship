extends Node
## Saves and loads game state to user:// (localStorage on web, AppData on desktop).
## Save key is versioned for future migration support.

const SAVE_KEY := "rip_ship_save_v1"
const SAVE_PATH := "user://rip_ship_save_v1.json"

var _save_data: Dictionary = {}


func _ready() -> void:
	load_all()


func save_all() -> void:
	_save_data = {
		"version": 1,
		"wallet": Economy.get_wallet() if Economy else 50.0,
		"orders_done": Economy.orders_done if Economy else 0,
		"total_rating": Economy.total_rating if Economy else 0,
		"pack_inventory": Inventory.get_count("packs") if Inventory else 5,
		"sleeve_inventory": Inventory.get_count("sleeves") if Inventory else 20,
		"toploader_inventory": Inventory.get_count("toploaders") if Inventory else 5,
		"collection": Binder.get_collection() if Binder else {},
		"unlocked_perks": PerksManager.get_unlocked_ids() if PerksManager else [],
		"tutorial_complete": GameStateManager.tutorial_complete if GameStateManager else false,
		"active_content_pack": ContentPackLoader.get_active_pack_id() if ContentPackLoader else "laundry_day_legends",
		"day_number": GameStateManager.day_number if GameStateManager else 1,
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to open save file for writing: %s" % SAVE_PATH)
		return

	var json_string := JSON.stringify(_save_data, "\t")
	file.store_string(json_string)
	file.close()
	print("Game saved.")


func load_all() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		print("No save file found. Starting fresh.")
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Failed to open save file for reading: %s" % SAVE_PATH)
		return

	var text := file.get_as_text()
	file.close()

	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("Failed to parse save file: %s" % json.get_error_message())
		return

	_save_data = json.data
	print("Save file loaded (version %s)." % str(_save_data.get("version", "unknown")))


func get_save_value(key: String, default_value: Variant = null) -> Variant:
	return _save_data.get(key, default_value)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
		_save_data.clear()
		print("Save file deleted.")
