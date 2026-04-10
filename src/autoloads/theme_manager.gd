extends Node
## Visual identity constants from GDD §3.
## All UI components reference these instead of hardcoding colors/sizes.

# --- Color Palette ---
const INK := Color("#0f0f1e")
const PAPER := Color("#f4ede0")
const GOLD := Color("#d4a017")
const TWITCH := Color("#9146ff")
const NEON_PINK := Color("#ff2e93")
const NEON_CYAN := Color("#00f0ff")
const CRT_GREEN := Color("#39ff14")

# --- Rarity Colors ---
const RARE_GLOW := Color("#4ecdc4")
const FULLART_GLOW := Color("#ffe66d")
const MANGA_GLOW := Color("#ff6b9d")

# --- Rarity → Color lookup ---
const RARITY_COLORS := {
	"common": Color.TRANSPARENT,
	"rare": Color("#4ecdc4"),
	"fullart": Color("#ffe66d"),
	"manga": Color("#ff6b9d"),
}

# --- UI Constants ---
const PANEL_BG := Color(0.06, 0.06, 0.12, 0.7)
const PANEL_BORDER := Color("#2a2a4a")
const BORDER_RADIUS := 10
const BOX_SHADOW_OFFSET := Vector2(3, 3)

# --- Font references (loaded on ready) ---
var font_bungee: Font
var font_vt323: Font
var font_zen_maru: Font
var font_shippori: Font


func _ready() -> void:
	_load_fonts()


func _load_fonts() -> void:
	# Fonts are loaded from res://assets/fonts/
	# These will be null until the .ttf files are added to the project
	var font_dir := "res://assets/fonts/"
	if ResourceLoader.exists(font_dir + "Bungee-Regular.ttf"):
		font_bungee = load(font_dir + "Bungee-Regular.ttf")
	if ResourceLoader.exists(font_dir + "VT323-Regular.ttf"):
		font_vt323 = load(font_dir + "VT323-Regular.ttf")
	if ResourceLoader.exists(font_dir + "ZenMaruGothic-Bold.ttf"):
		font_zen_maru = load(font_dir + "ZenMaruGothic-Bold.ttf")
	if ResourceLoader.exists(font_dir + "ShipporiMincho-SemiBold.ttf"):
		font_shippori = load(font_dir + "ShipporiMincho-SemiBold.ttf")


func get_rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, Color.TRANSPARENT)


func has_glow(rarity: String) -> bool:
	return rarity != "common"
