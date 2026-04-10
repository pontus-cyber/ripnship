extends Node
## Global signal hub — all cross-system communication goes through here.
## Systems emit and connect to these signals. No direct references between Feature-layer systems.

# --- Day Phase Flow ---
signal order_spawned(order: Resource)
signal order_accepted(order: Resource)
signal order_expired(order: Resource)
signal pack_ripped(pack_result: Resource)
signal card_revealed(card: Resource, position: int)
signal card_protected(card: Resource, protection_type: String)
signal protection_damage(card: Resource, damage_amount: float)
signal order_shipped(order: Resource, rating: int, earnings: float)
signal day_ended(summary: Resource)

# --- Economy ---
signal money_earned(amount: float, source: String)
signal money_spent(amount: float, source: String)
signal wallet_changed(new_balance: float)

# --- Inventory ---
signal inventory_changed(item: String, new_count: int)
signal inventory_empty(item: String)

# --- Friend ---
signal friend_called(call_number: int, cost: float)
signal friend_mood_changed(mood: int)

# --- Collection ---
signal card_collected(card: Resource)
signal set_milestone_reached(milestone: String)
signal perk_unlocked(perk_id: String)

# --- Chat ---
signal chat_event(event_type: String, context: Dictionary)

# --- Timer ---
signal stream_time_updated(real_seconds_left: float, game_time: String)
signal stream_urgency_started()
signal stream_ended()

# --- Tutorial ---
signal tutorial_step_started(step_id: int, target_path: NodePath)
signal tutorial_completed()

# --- UI / Screens ---
signal screen_transition_requested(to_screen: String)
