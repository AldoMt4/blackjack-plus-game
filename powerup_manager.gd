extends Node

# Powerup data structure
class Powerup:
	var id: String
	var name: String
	var description: String
	var price: int
	var owned: bool = false
	var active: bool = false
	
	func _init(p_id: String, p_name: String, p_desc: String, p_price: int):
		id = p_id
		name = p_name
		description = p_desc
		price = p_price
		owned = false
		active = false

# Powerup management
var all_powerups: Array[Powerup] = []
var active_powerups: Array[Powerup] = []

const SAVE_FILE_PATH = "user://powerups.save"

func _ready():
	_initialize_powerups()
	_load_powerups()

func _initialize_powerups():
	# Placeholder powerups - can be expanded later
	all_powerups.append(Powerup.new(
		"lucky_card",
		"Lucky Card",
		"Increase chance of getting good cards",
		500
	))
	
	all_powerups.append(Powerup.new(
		"double_reward",
		"Double Reward",
		"Double your winnings on next win",
		750
	))
	
	all_powerups.append(Powerup.new(
		"insurance",
		"Insurance",
		"Get insurance on dealer blackjack",
		300
	))
	
	all_powerups.append(Powerup.new(
		"peek_dealer",
		"Peek Dealer",
		"See dealer's hidden card",
		1000
	))
	
	all_powerups.append(Powerup.new(
		"extra_card",
		"Extra Card",
		"Draw an extra card once per game",
		600
	))

func purchase_powerup(powerup_id: String, betting_system: Node) -> bool:
	var powerup = get_powerup_by_id(powerup_id)
	if not powerup:
		print("Powerup not found: ", powerup_id)
		return false
	
	if powerup.owned:
		print("Powerup already owned: ", powerup.name)
		return false
	
	if betting_system and betting_system.has_method("get_balance"):
		var balance = betting_system.get_balance()
		if balance >= powerup.price:
			# Deduct the price using proper method
			if betting_system.has_method("deduct_money"):
				if betting_system.deduct_money(powerup.price):
					powerup.owned = true
					_save_powerups()
					print("Purchased powerup: ", powerup.name, " for $", powerup.price)
					return true
			else:
				# Fallback: use add_money with negative amount
				betting_system.add_money(-powerup.price)
				powerup.owned = true
				_save_powerups()
				print("Purchased powerup: ", powerup.name, " for $", powerup.price)
				return true
		else:
			print("Insufficient funds to purchase: ", powerup.name)
			return false
	
	return false

func get_powerup_by_id(id: String) -> Powerup:
	for powerup in all_powerups:
		if powerup.id == id:
			return powerup
	return null

func get_owned_powerups() -> Array[Powerup]:
	var owned: Array[Powerup] = []
	for powerup in all_powerups:
		if powerup.owned:
			owned.append(powerup)
	return owned

func activate_powerup(powerup_id: String) -> bool:
	var powerup = get_powerup_by_id(powerup_id)
	if not powerup or not powerup.owned:
		return false
	
	if not powerup.active:
		powerup.active = true
		active_powerups.append(powerup)
		_save_powerups()
		print("Activated powerup: ", powerup.name)
		return true
	return false

func deactivate_powerup(powerup_id: String) -> bool:
	var powerup = get_powerup_by_id(powerup_id)
	if not powerup:
		return false
	
	if powerup.active:
		powerup.active = false
		active_powerups.erase(powerup)
		_save_powerups()
		print("Deactivated powerup: ", powerup.name)
		return true
	return false

func _save_powerups():
	var config = ConfigFile.new()
	for powerup in all_powerups:
		config.set_value("powerups", powerup.id + "_owned", powerup.owned)
		config.set_value("powerups", powerup.id + "_active", powerup.active)
	var error = config.save(SAVE_FILE_PATH)
	if error != OK:
		print("Error saving powerups: ", error)

func _load_powerups():
	var config = ConfigFile.new()
	var error = config.load(SAVE_FILE_PATH)
	if error == OK:
		for powerup in all_powerups:
			if config.has_section_key("powerups", powerup.id + "_owned"):
				powerup.owned = config.get_value("powerups", powerup.id + "_owned", false)
			if config.has_section_key("powerups", powerup.id + "_active"):
				powerup.active = config.get_value("powerups", powerup.id + "_active", false)
				if powerup.active:
					active_powerups.append(powerup)

func is_powerup_owned(powerup_id: String) -> bool:
	var p = get_powerup_by_id(powerup_id)
	return p != null and p.owned


func is_powerup_active(powerup_id: String) -> bool:
	var p = get_powerup_by_id(powerup_id)
	return p != null and p.active


func consume_powerup(powerup_id: String) -> void:
	var p = get_powerup_by_id(powerup_id)
	if p and p.active:
		p.active = false
		active_powerups.erase(p)
		_save_powerups()
		print("Consumed powerup: ", p.name)
