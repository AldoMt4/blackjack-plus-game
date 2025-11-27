extends Control

@onready var powerup_container: VBoxContainer = $Panel/VBoxContainer/ScrollContainer/PowerupList
@onready var balance_label: Label = $Panel/VBoxContainer/BalanceLabel
@onready var close_button: Button = $Panel/VBoxContainer/CloseButton

var powerup_manager: Node = null
var betting_system: Node = null

func _ready():
	# Get PowerupManager from autoload or find it
	powerup_manager = get_node_or_null("/root/PowerupManager")
	if not powerup_manager:
		# If not autoload, create instance
		var PowerupManagerScript = load("res://powerup_manager.gd")
		powerup_manager = PowerupManagerScript.new()
		add_child(powerup_manager)
	
	# Get betting system - create instance if needed
	betting_system = get_node_or_null("/root/Betting")
	if not betting_system:
		# Create betting system instance
		var BettingScript = load("res://betting.gd")
		betting_system = BettingScript.new()
		add_child(betting_system)
	
	# Connect to balance changes
	if betting_system and betting_system.has_signal("balance_changed"):
		betting_system.balance_changed.connect(_on_balance_changed)
	
	close_button.pressed.connect(_on_close_pressed)
	_update_ui()
	_populate_powerups()

func _update_ui():
	if betting_system and betting_system.has_method("get_balance"):
		var balance = betting_system.get_balance()
		balance_label.text = "Balance: $" + str(balance)
	else:
		balance_label.text = "Balance: $0"

func _populate_powerups():
	if not powerup_manager:
		return
	
	# Clear existing items
	for child in powerup_container.get_children():
		child.queue_free()
	
	# Create UI for each powerup
	for powerup in powerup_manager.all_powerups:
		var powerup_item = _create_powerup_item(powerup)
		powerup_container.add_child(powerup_item)

func _create_powerup_item(powerup) -> Control:
	var container = HBoxContainer.new()
	container.custom_minimum_size = Vector2(0, 80)
	
	# Powerup info
	var info_container = VBoxContainer.new()
	info_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var name_label = Label.new()
	name_label.text = powerup.name
	name_label.add_theme_font_size_override("font_size", 18)
	info_container.add_child(name_label)
	
	var desc_label = Label.new()
	desc_label.text = powerup.description
	desc_label.add_theme_font_size_override("font_size", 12)
	info_container.add_child(desc_label)
	
	var price_label = Label.new()
	if powerup.owned:
		price_label.text = "OWNED"
		price_label.modulate = Color.GREEN
	else:
		price_label.text = "Price: $" + str(powerup.price)
		price_label.modulate = Color.YELLOW
	info_container.add_child(price_label)
	
	container.add_child(info_container)
	
	# Purchase/Status button
	var action_button = Button.new()
	if powerup.owned:
		action_button.text = "Owned"
		action_button.disabled = true
	else:
		action_button.text = "Buy"
		action_button.pressed.connect(func(): _on_purchase_pressed(powerup.id))
	container.add_child(action_button)
	
	return container

func _on_purchase_pressed(powerup_id: String):
	if not powerup_manager or not betting_system:
		print("PowerupManager or BettingSystem not found")
		return
	
	if powerup_manager.purchase_powerup(powerup_id, betting_system):
		_update_ui()
		_populate_powerups()

func _on_balance_changed(new_balance: int):
	_update_ui()

func _on_close_pressed():
	hide()
	# Or go back to previous scene
	get_tree().change_scene_to_file("res://gamemodes.tscn")

