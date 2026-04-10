extends Control
## Day Phase — the core gameplay screen.
## Stream goes live, orders spawn, player rips packs, protects cards, ships orders.

# Feature-layer systems (children of this scene)
var _stream_timer: Timer
var _order_spawn_timer: Timer

# State
var _active_order: Dictionary = {}
var _current_pack_cards: Array[Dictionary] = []
var _revealed_count: int = 0
var _day_orders_shipped: int = 0
var _day_orders_expired: int = 0
var _day_gross_earned: float = 0.0
var _day_best_pull: Dictionary = {}
var _stream_seconds_left: float = 180.0  # 3 minutes
var _stream_running: bool = false

# UI References
@onready var _header: HBoxContainer = %Header
@onready var _wallet_label: Label = %WalletLabel
@onready var _clock_label: Label = %ClockLabel
@onready var _pack_count_label: Label = %PackCountLabel
@onready var _sleeve_count_label: Label = %SleeveCountLabel
@onready var _toploader_count_label: Label = %ToploaderCountLabel
@onready var _workspace: VBoxContainer = %Workspace
@onready var _pack_row: HBoxContainer = %PackRow
@onready var _card_tray: HBoxContainer = %CardTray
@onready var _ship_button: Button = %ShipButton
@onready var _order_queue_panel: VBoxContainer = %OrderQueuePanel
@onready var _chat_panel: VBoxContainer = %ChatMessages
@onready var _pack_value_label: Label = %PackValueLabel
@onready var _workspace_empty: Control = %WorkspaceEmpty
@onready var _workspace_active: Control = %WorkspaceActive
@onready var _customer_label: Label = %CustomerLabel


func _ready() -> void:
	# Connect EventBus signals
	EventBus.wallet_changed.connect(_on_wallet_changed)
	EventBus.inventory_changed.connect(_on_inventory_changed)

	# Set up timers
	_setup_stream_timer()
	_setup_order_spawn_timer()

	# Connect UI
	_ship_button.pressed.connect(_on_ship_pressed)

	# Initial UI state
	_update_inventory_display()
	_on_wallet_changed(Economy.get_wallet())
	_show_workspace_empty()

	# Start the stream
	_start_stream()


func _process(delta: float) -> void:
	if _stream_running:
		_stream_seconds_left -= delta
		_update_clock_display()

		if _stream_seconds_left <= 0:
			_end_stream()
		elif _stream_seconds_left <= 30.0:
			# Urgency — last 30 seconds
			_clock_label.add_theme_color_override("font_color", Color.RED)


func _start_stream() -> void:
	_stream_running = true
	# Check for Binder Master perk (3 → 4 minutes)
	if PerksManager.is_unlocked("binder_master"):
		_stream_seconds_left = 240.0
	else:
		_stream_seconds_left = 180.0

	_order_spawn_timer.start(2.0)  # First order comes quickly
	EventBus.chat_event.emit("system", {"text": "STREAM STARTED"})


func _end_stream() -> void:
	_stream_running = false
	_order_spawn_timer.stop()

	# Auto-ship any in-progress order
	if not _active_order.is_empty():
		_ship_order()

	EventBus.stream_ended.emit()
	EventBus.chat_event.emit("system", {"text": "STREAM ENDED"})

	# Transition to summary then night
	# For now, go directly to night phase
	await get_tree().create_timer(2.0).timeout
	GameStateManager.transition_to(GameStateManager.GameState.NIGHT)


func _setup_stream_timer() -> void:
	_stream_timer = Timer.new()
	_stream_timer.one_shot = true
	add_child(_stream_timer)


func _setup_order_spawn_timer() -> void:
	_order_spawn_timer = Timer.new()
	_order_spawn_timer.one_shot = false
	_order_spawn_timer.timeout.connect(_spawn_order)
	add_child(_order_spawn_timer)


func _spawn_order() -> void:
	# Reset spawn interval (~12 seconds per GDD)
	_order_spawn_timer.wait_time = randf_range(10.0, 14.0)

	if _order_queue_panel.get_child_count() >= 5:
		return  # Queue full

	var order := _generate_order()
	EventBus.order_spawned.emit(order)
	_add_order_to_queue(order)


func _generate_order() -> Dictionary:
	# Load customer data from chat_data.json
	var first_names := ["Tyler","Mika","Jordan","Sam","Riley","Devon","Casey","Avery","Quinn","Drew"]
	var last_names := ["Reyes","Park","Nguyen","Kim","Singh","Cohen","Okafor","Morales","Tanaka","Patel"]
	var handles := ["cardgremlin","sleeveking","tcgnoob","holohunter","packsmasher","rippergirl"]

	var pack_count := randi_range(1, 4)
	var customer := first_names[randi() % first_names.size()] + " " + last_names[randi() % last_names.size()]
	var handle := "@" + handles[randi() % handles.size()] + str(randi_range(1, 999))

	return {
		"order_id": randi_range(1000, 9999),
		"customer_name": customer,
		"twitch_handle": handle,
		"pack_count": pack_count,
		"total_price": pack_count * 15.0,
		"spawn_time": Time.get_ticks_msec() / 1000.0,
		"expiry_duration": 25.0,
	}


func _add_order_to_queue(order: Dictionary) -> void:
	var ticket := _create_order_ticket(order)
	_order_queue_panel.add_child(ticket)

	# Start expiry timer
	var expiry_timer := get_tree().create_timer(order.get("expiry_duration", 25.0))
	expiry_timer.timeout.connect(func(): _expire_order(ticket, order))


func _create_order_ticket(order: Dictionary) -> PanelContainer:
	var ticket := PanelContainer.new()
	ticket.custom_minimum_size = Vector2(250, 120)

	var style := StyleBoxFlat.new()
	style.bg_color = ThemeManager.PAPER
	style.border_color = ThemeManager.NEON_PINK
	style.border_width_left = 5
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	ticket.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	ticket.add_child(vbox)

	# Customer name
	var name_label := Label.new()
	name_label.text = order.get("customer_name", "Unknown")
	name_label.add_theme_font_size_override("font_size", 14)
	name_label.add_theme_color_override("font_color", ThemeManager.INK)
	vbox.add_child(name_label)

	# Handle
	var handle_label := Label.new()
	handle_label.text = order.get("twitch_handle", "")
	handle_label.add_theme_font_size_override("font_size", 12)
	handle_label.add_theme_color_override("font_color", ThemeManager.TWITCH)
	vbox.add_child(handle_label)

	# Pack count + price
	var details := HBoxContainer.new()
	vbox.add_child(details)

	var packs_label := Label.new()
	packs_label.text = "%d packs" % order.get("pack_count", 1)
	packs_label.add_theme_font_size_override("font_size", 12)
	packs_label.add_theme_color_override("font_color", ThemeManager.INK)
	details.add_child(packs_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_child(spacer)

	var price_label := Label.new()
	price_label.text = "$%.0f" % order.get("total_price", 0)
	price_label.add_theme_font_size_override("font_size", 16)
	price_label.add_theme_color_override("font_color", Color("#2a8a2a"))
	details.add_child(price_label)

	# Accept button
	var accept_btn := Button.new()
	accept_btn.text = "ACCEPT ORDER"
	accept_btn.add_theme_font_size_override("font_size", 12)
	accept_btn.pressed.connect(func(): _accept_order(ticket, order))
	vbox.add_child(accept_btn)

	# Store order data on the ticket
	ticket.set_meta("order_data", order)

	return ticket


func _accept_order(ticket: PanelContainer, order: Dictionary) -> void:
	var pack_count: int = order.get("pack_count", 1)

	# Check if we have enough packs
	if not Inventory.has_enough("packs", pack_count):
		# TODO: Friend mechanic — for now just reject
		return

	# Consume packs
	Inventory.consume("packs", pack_count)

	# Set active order
	_active_order = order
	ticket.queue_free()

	# Show workspace
	_show_workspace_active(order)

	EventBus.order_accepted.emit(order)
	EventBus.chat_event.emit("idle", {})


func _expire_order(ticket: PanelContainer, order: Dictionary) -> void:
	if not is_instance_valid(ticket) or ticket.is_queued_for_deletion():
		return
	# Order already accepted
	if _active_order.get("order_id", -1) == order.get("order_id", -2):
		return

	_day_orders_expired += 1
	ticket.queue_free()
	EventBus.order_expired.emit(order)
	EventBus.chat_event.emit("ship_bad", {"text": "order expired..."})


func _show_workspace_empty() -> void:
	_workspace_empty.visible = true
	_workspace_active.visible = false


func _show_workspace_active(order: Dictionary) -> void:
	_workspace_empty.visible = false
	_workspace_active.visible = true

	_customer_label.text = "%s  •  Order #%d" % [order.get("customer_name", ""), order.get("order_id", 0)]
	_pack_value_label.text = "$0.00"
	_ship_button.disabled = false

	# Clear old cards
	for child in _card_tray.get_children():
		child.queue_free()
	for child in _pack_row.get_children():
		child.queue_free()

	_current_pack_cards.clear()
	_revealed_count = 0

	# Add pack scenes
	var pack_count: int = order.get("pack_count", 1)
	for i in range(pack_count):
		var pack := PackScene.new()
		pack.pack_clicked.connect(_on_pack_clicked)
		pack.rip_complete.connect(_on_rip_complete)
		_pack_row.add_child(pack)


func _on_pack_clicked(pack: PackScene) -> void:
	EventBus.chat_event.emit("pack_open", {})
	pack.rip()


func _on_rip_complete(pack_result: Dictionary) -> void:
	var cards: Array = pack_result.get("cards", [])

	# Reveal cards one by one with delay
	for i in range(cards.size()):
		var card_data: Dictionary = cards[i]
		await get_tree().create_timer(0.3).timeout
		_reveal_card(card_data)


func _reveal_card(card_data: Dictionary) -> void:
	var card_scene := CardScene.new()
	card_scene.card_width = 140
	card_scene.card_height = 200
	_card_tray.add_child(card_scene)
	card_scene.setup(card_data)

	_current_pack_cards.append(card_data)
	_revealed_count += 1

	# Update running value
	var total_value: float = 0.0
	for card in _current_pack_cards:
		total_value += float(card.get("value", 0))
	_pack_value_label.text = "$%.2f" % total_value

	# Track best pull
	var card_value: float = float(card_data.get("value", 0))
	if _day_best_pull.is_empty() or card_value > float(_day_best_pull.get("value", 0)):
		_day_best_pull = card_data

	# Chat reaction based on rarity
	var rarity: String = card_data.get("rarity", "common")
	if rarity != "common":
		EventBus.chat_event.emit(rarity, {"card": card_data.get("name", "")})

	EventBus.card_revealed.emit(card_data, _revealed_count - 1)


func _on_ship_pressed() -> void:
	_ship_order()


func _ship_order() -> void:
	if _active_order.is_empty():
		return

	# Calculate rating based on protection (simplified for now)
	# TODO: Full protection checking with the drag mechanic
	var mistakes := 0
	for card in _current_pack_cards:
		var rarity: String = card.get("rarity", "common")
		# For now, count unprotected rares as mistakes
		# Full protection system comes with the drag mechanic
		if rarity in ["rare", "fullart", "manga"]:
			mistakes += 1  # Will be refined when protection system is built

	# Simple rating (will be replaced by RatingCalculator)
	var rating := clampi(5 - mistakes, 1, 5)

	# Calculate earnings
	var base_earnings: float = _active_order.get("total_price", 0)
	var total_earnings: float = Economy.apply_tip(base_earnings, rating)
	Economy.earn(total_earnings, "order")
	Economy.record_order(rating)

	_day_orders_shipped += 1
	_day_gross_earned += total_earnings

	EventBus.order_shipped.emit(_active_order, rating, total_earnings)

	# Chat reaction
	if rating >= 5:
		EventBus.chat_event.emit("ship_perfect", {})
	elif rating <= 2:
		EventBus.chat_event.emit("ship_bad", {})

	# Clear workspace
	_active_order = {}
	_current_pack_cards.clear()
	_show_workspace_empty()


func _update_clock_display() -> void:
	# Map real seconds to in-game time (12PM → 8PM over 180 seconds)
	var total_duration := 180.0
	if PerksManager.is_unlocked("binder_master"):
		total_duration = 240.0
	var elapsed := total_duration - _stream_seconds_left
	var progress := clampf(elapsed / total_duration, 0.0, 1.0)
	var game_hour := 12.0 + (progress * 8.0)
	var hour := int(game_hour)
	var minutes := int((game_hour - hour) * 60.0)
	var period := "PM" if hour < 12 or hour == 12 else "PM"
	if hour > 12:
		hour -= 12
	_clock_label.text = "%d:%02d %s" % [hour, minutes, period]


func _on_wallet_changed(new_balance: float) -> void:
	_wallet_label.text = "$%.2f" % new_balance


func _on_inventory_changed(item: String, new_count: int) -> void:
	_update_inventory_display()


func _update_inventory_display() -> void:
	_pack_count_label.text = str(Inventory.get_count("packs"))
	_sleeve_count_label.text = str(Inventory.get_count("sleeves"))
	_toploader_count_label.text = str(Inventory.get_count("toploaders"))
