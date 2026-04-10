extends Control
class_name CardScene
## Renders a single trading card from CardData dictionary.
## Handles card frame, art, name, type badge, ATK/DEF, flavor text, and rarity glow.

signal card_clicked(card_data: Dictionary)

@export var card_width: float = 260.0
@export var card_height: float = 380.0

var _card_data: Dictionary = {}
var _is_face_up: bool = false
var _protection_state: String = "none"  # "none", "sleeved", "toploaded"

# Child node references (created in _ready)
var _bg: ColorRect
var _art: TextureRect
var _name_label: Label
var _type_label: Label
var _atk_label: Label
var _def_label: Label
var _flavor_label: RichTextLabel
var _frame_panel: PanelContainer
var _glow_rect: ColorRect
var _value_label: Label
var _rarity_badge: Label


func _ready() -> void:
	custom_minimum_size = Vector2(card_width, card_height)
	size = Vector2(card_width, card_height)
	_build_card_ui()
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func setup(card_data: Dictionary) -> void:
	_card_data = card_data
	_is_face_up = true
	_update_display()


func show_back() -> void:
	_is_face_up = false
	_hide_all_elements()
	# Show card back
	var back_path := "res://assets/art/ui/card_back.png"
	if ResourceLoader.exists(back_path):
		_art.texture = load(back_path)
		_art.visible = true
	_bg.color = ThemeManager.INK


func get_card_data() -> Dictionary:
	return _card_data


func get_rarity() -> String:
	return _card_data.get("rarity", "common")


func set_protection(protection_type: String) -> void:
	_protection_state = protection_type
	# Visual feedback for protection state could be added here


func get_protection() -> String:
	return _protection_state


func needs_sleeve() -> bool:
	var rarity := get_rarity()
	return rarity in ["rare", "fullart", "manga"]


func needs_toploader() -> bool:
	var rarity := get_rarity()
	return rarity in ["fullart", "manga"]


func is_properly_protected() -> bool:
	var rarity := get_rarity()
	match rarity:
		"common":
			return true
		"rare":
			return _protection_state in ["sleeved", "toploaded"]
		"fullart", "manga":
			return _protection_state == "toploaded"
		_:
			return true


func _build_card_ui() -> void:
	# Glow background (behind everything)
	_glow_rect = ColorRect.new()
	_glow_rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_glow_rect.color = Color.TRANSPARENT
	add_child(_glow_rect)

	# Card background
	_bg = ColorRect.new()
	_bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg.color = ThemeManager.PAPER
	add_child(_bg)

	# Card art area (top portion)
	_art = TextureRect.new()
	_art.position = Vector2(14, 52)
	_art.size = Vector2(card_width - 28, 180)
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	add_child(_art)

	# Name header bar
	var name_bar := ColorRect.new()
	name_bar.position = Vector2(0, 0)
	name_bar.size = Vector2(card_width, 40)
	name_bar.color = ThemeManager.INK
	add_child(name_bar)

	_name_label = Label.new()
	_name_label.position = Vector2(10, 6)
	_name_label.size = Vector2(card_width - 80, 28)
	_name_label.add_theme_font_size_override("font_size", 14)
	_name_label.add_theme_color_override("font_color", Color.WHITE)
	_name_label.clip_text = true
	add_child(_name_label)

	# Type badge
	_type_label = Label.new()
	_type_label.position = Vector2(card_width - 70, 6)
	_type_label.size = Vector2(60, 28)
	_type_label.add_theme_font_size_override("font_size", 11)
	_type_label.add_theme_color_override("font_color", ThemeManager.FULLART_GLOW)
	_type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_type_label)

	# Stats bar
	var stats_bar := ColorRect.new()
	stats_bar.position = Vector2(14, 240)
	stats_bar.size = Vector2(card_width - 28, 28)
	stats_bar.color = ThemeManager.GOLD.lerp(ThemeManager.PAPER, 0.5)
	add_child(stats_bar)

	_atk_label = Label.new()
	_atk_label.position = Vector2(22, 244)
	_atk_label.size = Vector2(100, 20)
	_atk_label.add_theme_font_size_override("font_size", 13)
	_atk_label.add_theme_color_override("font_color", ThemeManager.INK)
	add_child(_atk_label)

	_def_label = Label.new()
	_def_label.position = Vector2(card_width - 122, 244)
	_def_label.size = Vector2(100, 20)
	_def_label.add_theme_font_size_override("font_size", 13)
	_def_label.add_theme_color_override("font_color", ThemeManager.INK)
	_def_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_def_label)

	# Flavor text area
	_flavor_label = RichTextLabel.new()
	_flavor_label.position = Vector2(18, 276)
	_flavor_label.size = Vector2(card_width - 36, 80)
	_flavor_label.bbcode_enabled = true
	_flavor_label.fit_content = true
	_flavor_label.scroll_active = false
	_flavor_label.add_theme_font_size_override("normal_font_size", 10)
	_flavor_label.add_theme_color_override("default_color", ThemeManager.INK)
	add_child(_flavor_label)

	# Value badge (top right corner)
	_value_label = Label.new()
	_value_label.position = Vector2(card_width - 60, card_height - 24)
	_value_label.size = Vector2(50, 20)
	_value_label.add_theme_font_size_override("font_size", 12)
	_value_label.add_theme_color_override("font_color", ThemeManager.CRT_GREEN)
	_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_value_label)

	# Rarity badge
	_rarity_badge = Label.new()
	_rarity_badge.position = Vector2(10, card_height - 24)
	_rarity_badge.size = Vector2(80, 20)
	_rarity_badge.add_theme_font_size_override("font_size", 10)
	add_child(_rarity_badge)


func _update_display() -> void:
	if _card_data.is_empty():
		return

	var card_name: String = _card_data.get("name", "Unknown")
	var card_type: String = _card_data.get("card_type", "")
	var rarity: String = _card_data.get("rarity", "common")
	var atk: int = int(_card_data.get("atk", 0))
	var def_val: int = int(_card_data.get("def", 0))
	var flavor: String = _card_data.get("flavor_text", "")
	var value: float = float(_card_data.get("value", 0))
	var art_path: String = _card_data.get("art_path", "")

	# Name and type
	_name_label.text = card_name.to_upper()
	_type_label.text = card_type

	# Stats
	_atk_label.text = "ATK %d" % atk
	_def_label.text = "DEF %d" % def_val

	# Flavor text (italic)
	_flavor_label.text = "[i]%s[/i]" % flavor

	# Value
	_value_label.text = "$%s" % str(value)

	# Rarity badge
	var rarity_color := ThemeManager.get_rarity_color(rarity)
	_rarity_badge.text = rarity.to_upper()
	_rarity_badge.add_theme_color_override("font_color", rarity_color if rarity_color.a > 0 else ThemeManager.PAPER)

	# Card art
	if ResourceLoader.exists(art_path):
		_art.texture = load(art_path)

	# Glow based on rarity
	_apply_rarity_glow(rarity)

	# Frame color based on rarity
	match rarity:
		"common":
			_bg.color = ThemeManager.PAPER
		"rare":
			_bg.color = ThemeManager.PAPER
		"fullart":
			_bg.color = Color("#fffbf0")
		"manga":
			_bg.color = Color("#fff0f5")


func _apply_rarity_glow(rarity: String) -> void:
	match rarity:
		"rare":
			_glow_rect.color = ThemeManager.RARE_GLOW
			_glow_rect.color.a = 0.15
		"fullart":
			_glow_rect.color = ThemeManager.FULLART_GLOW
			_glow_rect.color.a = 0.2
			# Rainbow hue rotation handled by tween in _process or parent
		"manga":
			_glow_rect.color = ThemeManager.MANGA_GLOW
			_glow_rect.color.a = 0.25
		_:
			_glow_rect.color = Color.TRANSPARENT


func _hide_all_elements() -> void:
	_name_label.visible = false
	_type_label.visible = false
	_atk_label.visible = false
	_def_label.visible = false
	_flavor_label.visible = false
	_value_label.visible = false
	_rarity_badge.visible = false


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			card_clicked.emit(_card_data)


func _on_mouse_entered() -> void:
	if _is_face_up:
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)


func _on_mouse_exited() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)
