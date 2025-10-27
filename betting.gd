extends Node

signal balance_changed(new_balance)
signal bet_placed(amount)
signal bet_cleared

var player_balance: int = 100
var current_bet: int = 0

func can_bet(amount: int) -> bool:
	return player_balance >= amount

func place_bet(amount: int) -> bool:
	if can_bet(amount):
		current_bet += amount
		player_balance -= amount
		bet_placed.emit(amount)
		balance_changed.emit(player_balance)
		return true
	return false

func clear_bet() -> void:
	player_balance += current_bet
	current_bet = 0
	bet_cleared.emit()
	balance_changed.emit(player_balance)

func forfeit_bet() -> void:
	# Called when the player loses: clear the current bet without refund
	current_bet = 0
	bet_cleared.emit()
	balance_changed.emit(player_balance)

func payout(multiplier: float) -> void:
	var winnings = int(current_bet * multiplier)
	player_balance += winnings + current_bet  # Return bet + winnings
	current_bet = 0
	balance_changed.emit(player_balance)

func get_balance() -> int:
	return player_balance

func get_current_bet() -> int:
	return current_bet

func has_sufficient_funds() -> bool:
	return player_balance > 0
