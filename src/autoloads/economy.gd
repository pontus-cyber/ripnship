extends Node
## Central money system. All financial transactions go through here.

var _wallet: float = 50.0
var orders_done: int = 0
var total_rating: int = 0

# Tip multipliers by star rating (from GDD §5.5)
const TIP_MULTIPLIERS := {
	5: 1.15,   # +15% tip bonus
	4: 1.05,   # +5% tip
	3: 1.00,   # no bonus
	2: 0.95,   # -5% penalty
	1: 0.85,   # -15% penalty
}


func _ready() -> void:
	# Defer loading until SaveManager is ready
	call_deferred("_load_from_save")


func _load_from_save() -> void:
	if SaveManager and SaveManager.has_save():
		_wallet = SaveManager.get_save_value("wallet", 50.0)
		orders_done = int(SaveManager.get_save_value("orders_done", 0))
		total_rating = int(SaveManager.get_save_value("total_rating", 0))


func get_wallet() -> float:
	return _wallet


func earn(amount: float, source: String) -> void:
	_wallet += amount
	EventBus.money_earned.emit(amount, source)
	EventBus.wallet_changed.emit(_wallet)


func spend(amount: float, source: String) -> bool:
	if amount > _wallet:
		return false
	_wallet -= amount
	EventBus.money_spent.emit(amount, source)
	EventBus.wallet_changed.emit(_wallet)
	return true


func can_afford(amount: float) -> bool:
	return _wallet >= amount


func apply_tip(base_earnings: float, rating: int) -> float:
	var multiplier: float = TIP_MULTIPLIERS.get(rating, 1.0)
	return base_earnings * multiplier


func record_order(rating: int) -> void:
	orders_done += 1
	total_rating += rating


func get_average_rating() -> float:
	if orders_done == 0:
		return 0.0
	return float(total_rating) / float(orders_done)


func reset() -> void:
	_wallet = 50.0
	orders_done = 0
	total_rating = 0
	EventBus.wallet_changed.emit(_wallet)
