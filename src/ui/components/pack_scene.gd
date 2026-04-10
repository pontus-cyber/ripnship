extends Control
class_name PackScene
## Visual representation of a sealed booster pack. Click to rip.
## Handles idle float animation, tear animation, and burst reveal.

signal pack_clicked(pack_scene: PackScene)
signal rip_complete(pack_result: Dictionary)

enum PackState { SEALED, TEARING, BURST, DONE }

var _state: PackState = PackState.SEALED
var _pack_art: TextureRect
var _idle_tween: Tween

@export var pack_width: float = 180.0
@export var pack_height: float = 280.0


func _ready() -> void:
	custom_minimum_size = Vector2(pack_width, pack_height)
	size = Vector2(pack_width, pack_height)
	pivot_offset = size / 2.0

	_pack_art = TextureRect.new()
	_pack_art.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_pack_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pack_art.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	add_child(_pack_art)

	var sealed_path := "res://assets/art/ui/pack_sealed.png"
	if ResourceLoader.exists(sealed_path):
		_pack_art.texture = load(sealed_path)

	_start_idle_animation()


func _start_idle_animation() -> void:
	# Gentle float/pulse like the HTML prototype
	if _idle_tween and _idle_tween.is_valid():
		_idle_tween.kill()
	_idle_tween = create_tween().set_loops()
	_idle_tween.tween_property(self, "position:y", position.y - 6.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_idle_tween.tween_property(self, "position:y", position.y, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func rip() -> void:
	## Starts the rip animation sequence. Emits rip_complete when done.
	if _state != PackState.SEALED:
		return
	_state = PackState.TEARING

	# Stop idle animation
	if _idle_tween and _idle_tween.is_valid():
		_idle_tween.kill()

	# Phase 1: Tear/shake (~1.2s per GDD)
	var tear_tween := create_tween()
	# Shake effect
	for i in range(12):
		var offset := Vector2(randf_range(-4, 4), randf_range(-2, 2))
		tear_tween.tween_property(self, "position", position + offset, 0.1)
	tear_tween.tween_callback(_on_tear_complete)

	await tear_tween.finished


func _on_tear_complete() -> void:
	_state = PackState.BURST

	# Show torn pack art
	var torn_path := "res://assets/art/ui/pack_torn.png"
	if ResourceLoader.exists(torn_path):
		_pack_art.texture = load(torn_path)

	# Phase 2: Burst scale + fade (~0.7s per GDD)
	var burst_tween := create_tween()
	burst_tween.set_parallel(true)
	burst_tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	burst_tween.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.2)
	burst_tween.chain().tween_callback(_on_burst_complete)


func _on_burst_complete() -> void:
	_state = PackState.DONE
	# Roll the pack contents
	var pack_result: Dictionary = CardDatabase.roll_pack()
	rip_complete.emit(pack_result)
	visible = false


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if _state == PackState.SEALED:
				pack_clicked.emit(self)
