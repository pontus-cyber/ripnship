extends Control
## Root scene — holds CRT overlay and screen container.
## GameStateManager swaps scenes inside ScreenContainer.


func _ready() -> void:
	# Tell GameStateManager where to put screens
	GameStateManager.set_screen_container(%ScreenContainer)

	# Load initial screen
	if SaveManager.has_save() and GameStateManager.tutorial_complete:
		GameStateManager.transition_to(GameStateManager.GameState.MENU)
	else:
		GameStateManager.transition_to(GameStateManager.GameState.MENU)
