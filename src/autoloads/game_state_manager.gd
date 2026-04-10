extends Node
## Controls game state transitions and screen loading.
## Owns: current state, day number, tutorial completion flag.

enum GameState {
	MENU,
	DAY,
	NIGHT,
	SUMMARY,
	TUTORIAL,
}

var current_state: GameState = GameState.MENU
var day_number: int = 1
var tutorial_complete: bool = false

var _screen_container: Control = null

# Screen scene paths
const SCREENS := {
	GameState.MENU: "res://screens/main_menu/main_menu.tscn",
	GameState.DAY: "res://screens/day_phase/day_phase.tscn",
	GameState.NIGHT: "res://screens/night_phase/night_phase.tscn",
}


func _ready() -> void:
	call_deferred("_load_from_save")


func _load_from_save() -> void:
	if SaveManager and SaveManager.has_save():
		tutorial_complete = SaveManager.get_save_value("tutorial_complete", false)
		day_number = int(SaveManager.get_save_value("day_number", 1))


func set_screen_container(container: Control) -> void:
	_screen_container = container


func transition_to(state: GameState) -> void:
	current_state = state
	EventBus.screen_transition_requested.emit(GameState.keys()[state])

	if _screen_container == null:
		push_warning("No screen container set. Call set_screen_container() first.")
		return

	# Free current screen
	for child in _screen_container.get_children():
		child.queue_free()

	# Load new screen
	var scene_path: String = SCREENS.get(state, "")
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_warning("No scene found for state: %s" % GameState.keys()[state])
		return

	var scene: PackedScene = load(scene_path)
	var instance: Node = scene.instantiate()
	_screen_container.add_child(instance)


func start_new_day() -> void:
	day_number += 1
	transition_to(GameState.DAY)


func complete_tutorial() -> void:
	tutorial_complete = true
	if SaveManager:
		SaveManager.save_all()


func reset() -> void:
	current_state = GameState.MENU
	day_number = 1
	tutorial_complete = false
