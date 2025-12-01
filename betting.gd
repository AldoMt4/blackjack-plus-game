extends Node

signal balance_changed(new_balance)
signal bet_placed(amount)
signal bet_cleared

const SAVE_FILE_PATH = "user://player_balance.save"

var player_balance: int = 1000
var current_bet: int = 0

func _ready():
	load_balance()

func can_bet(amount: int) -> bool:
	return player_balance >= amount

func place_bet(amount: int) -> bool:
	if can_bet(amount):
		current_bet += amount
		player_balance -= amount
		bet_placed.emit(amount)
		balance_changed.emit(player_balance)
		save_balance()
		return true
	return false

func clear_bet() -> void:
	player_balance += current_bet
	current_bet = 0
	bet_cleared.emit()
	balance_changed.emit(player_balance)
	save_balance()

func forfeit_bet() -> void:
	# Called when the player loses: clear the current bet without refund
	current_bet = 0
	bet_cleared.emit()
	balance_changed.emit(player_balance)
	save_balance()

func payout(multiplier: float) -> void:
	var winnings = int(current_bet * multiplier)
	player_balance += winnings #+ current_bet  # Return bet + winnings
	current_bet = 0
	balance_changed.emit(player_balance)
	save_balance()

func get_balance() -> int:
	return player_balance

func get_current_bet() -> int:
	return current_bet

func has_sufficient_funds() -> bool:
	return player_balance > 0

func save_balance():
	var config = ConfigFile.new()
	config.set_value("player", "balance", player_balance)
	var error = config.save(SAVE_FILE_PATH)
	if error != OK:
		print("Error saving balance: ", error)
	else:
		print("Balance saved: $", player_balance)

func load_balance():
	var config = ConfigFile.new()
	var error = config.load(SAVE_FILE_PATH)
	if error == OK:
		if config.has_section_key("player", "balance"):
			player_balance = config.get_value("player", "balance", 100)
			print("Balance loaded: $", player_balance)
			balance_changed.emit(player_balance)
	else:
		# File doesn't exist yet, use default balance
		print("No save file found, using default balance: $", player_balance)

func reset_balance():
	const DEFAULT_BALANCE = 1000
	player_balance = DEFAULT_BALANCE
	current_bet = 0
	balance_changed.emit(player_balance)
	bet_cleared.emit()
	save_balance()
	print("Balance reset to: $", player_balance)

func add_money(amount: int) -> void:
	player_balance += amount
	balance_changed.emit(player_balance)
	save_balance()
	print("Added $", amount, " to balance. New balance: $", player_balance)

func deduct_money(amount: int) -> bool:
	if player_balance >= amount:
		player_balance -= amount
		balance_changed.emit(player_balance)
		save_balance()
		print("Deducted $", amount, " from balance. New balance: $", player_balance)
		return true
	return false
