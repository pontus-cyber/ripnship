extends Control
## Night Phase — rest screen between stream days.
## Buy packs, buy supplies, rip personal packs, browse binder, check perks.

@onready var _wallet_label: Label = %WalletLabel
@onready var _pack_count_label: Label = %PackCountLabel
@onready var _buy_pack_button: Button = %BuyPackButton
@onready var _buy_sleeve_button: Button = %BuySleeveButton
@onready var _buy_toploader_button: Button = %BuyToploaderButton
@onready var _next_day_button: Button = %NextDayButton

var _pack_cost: float = 8.0


func _ready() -> void:
	EventBus.wallet_changed.connect(_on_wallet_changed)
	EventBus.inventory_changed.connect(_on_inventory_changed)

	# Check Wholesale Buddy perk
	if PerksManager.is_unlocked("wholesale_buddy"):
		_pack_cost = 7.0

	_buy_pack_button.pressed.connect(_on_buy_pack)
	_buy_sleeve_button.pressed.connect(_on_buy_sleeve)
	_buy_toploader_button.pressed.connect(_on_buy_toploader)
	_next_day_button.pressed.connect(_on_next_day)

	_update_display()

	# Check for new perk unlocks
	PerksManager.check_milestones()


func _on_buy_pack() -> void:
	if Economy.spend(_pack_cost, "pack_purchase"):
		Inventory.add("packs", 1)


func _on_buy_sleeve() -> void:
	if Economy.spend(0.20, "sleeve_purchase"):
		Inventory.add("sleeves", 5)


func _on_buy_toploader() -> void:
	if Economy.spend(0.70, "toploader_purchase"):
		Inventory.add("toploaders", 1)


func _on_next_day() -> void:
	SaveManager.save_all()
	GameStateManager.start_new_day()


func _on_wallet_changed(new_balance: float) -> void:
	_update_display()


func _on_inventory_changed(_item: String, _new_count: int) -> void:
	_update_display()


func _update_display() -> void:
	_wallet_label.text = "$%.2f" % Economy.get_wallet()
	_pack_count_label.text = "Packs: %d | Sleeves: %d | Toploaders: %d" % [
		Inventory.get_count("packs"),
		Inventory.get_count("sleeves"),
		Inventory.get_count("toploaders"),
	]
	_buy_pack_button.text = "Buy Pack ($%.0f)" % _pack_cost
	_buy_pack_button.disabled = not Economy.can_afford(_pack_cost)
	_buy_sleeve_button.text = "Buy 5 Sleeves ($0.20)"
	_buy_sleeve_button.disabled = not Economy.can_afford(0.20)
	_buy_toploader_button.text = "Buy Toploader ($0.70)"
	_buy_toploader_button.disabled = not Economy.can_afford(0.70)
