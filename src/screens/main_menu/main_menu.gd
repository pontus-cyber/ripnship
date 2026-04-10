extends Control
## Main menu — start screen with CRT intro feel.
## Routes to DayPhase (or Tutorial if first run).

@onready var _title_label: Label = %TitleLabel
@onready var _play_button: Button = %PlayButton
@onready var _subtitle_label: Label = %SubtitleLabel


func _ready() -> void:
	# Set up GameStateManager screen container
	var screen_container := get_parent()
	if screen_container:
		GameStateManager.set_screen_container(screen_container)

	_play_button.pressed.connect(_on_play_pressed)

	# Animate title in
	_title_label.modulate.a = 0.0
	_subtitle_label.modulate.a = 0.0
	_play_button.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(_title_label, "modulate:a", 1.0, 0.8).set_delay(0.3)
	tween.tween_property(_subtitle_label, "modulate:a", 1.0, 0.6)
	tween.tween_property(_play_button, "modulate:a", 1.0, 0.4)


func _on_play_pressed() -> void:
	if GameStateManager.tutorial_complete:
		GameStateManager.transition_to(GameStateManager.GameState.DAY)
	else:
		# For now, skip tutorial and go straight to day phase
		# Tutorial system will be implemented later
		GameStateManager.transition_to(GameStateManager.GameState.DAY)
