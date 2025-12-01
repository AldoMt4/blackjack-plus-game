# Plus.gd
extends Node2D

# NODE REFERENCES
@onready var deck_node: Node2D = $Cards   # Node with Deck.gd attached
@onready var betting = $Betting
@onready var chip_container: Node2D = $ChipContainer  # Container for bet chips

# UI References
@onready var player_label = $GameScene/HandTotal
@onready var dealer_label = $GameScene/DealerTotal
@onready var result_label = $GameScene/ResultLabel
@onready var hit_button = $GameScene/Hit
@onready var stand_button = $GameScene/Stand
@onready var menu_button = $GameScene/Menu
@onready var restart_button = $GameScene/Restart
@onready var balance_label = $GameScene/BalanceLabel
@onready var bet_label = $GameScene/BetLabel
@onready var bet_buttons = $GameScene/BetButtons
@onready var bet5_button = $GameScene/BetButtons/Bet5
@onready var bet10_button = $GameScene/BetButtons/Bet10
@onready var bet25_button = $GameScene/BetButtons/Bet25
@onready var clear_bet_button = $GameScene/BetButtons/ClearBet
@onready var set_bet_button = $GameScene/BetButtons/SetBet
@onready var double_down_button = $GameScene/BetButtons/DoubleDown
@onready var split_button = $GameScene/BetButtons/Split
@onready var all_in_button = $GameScene/BetButtons/AllIn
@onready var powerup_list = $GameScene/PowerupSidebar/powerup/PowerupList

# GAME STATE
var deck: Array = []
var player_hand = []
var dealer_hand = []
var player_total := 0
var dealer_total := 0
var is_game_over := false
var auto_restart_delay := 5.0
var game_started := false
var free_play_mode := true  # Plus mode allows free play for quests
var extra_card_used := false  # Track if extra_card powerup has been used this game

# Split handler instance
var split_handler = SplitHandler.new()

# Chip management
var chip_manager: ChipManager

# Powerup management
var powerup_manager: Node = null

# INITIALIZATION
func _ready():
	# Initialize chip manager
	var chip_scene = preload("res://Chip.tscn")
	chip_manager = ChipManager.new(chip_container, chip_scene)
	
	# Initialize powerup manager
	_initialize_powerup_manager()
	
	_connect_signals()
	initialize_game()
	# Connect betting system to QuestManager
	if QuestManager:
		QuestManager.betting_system = betting
	
	# Populate powerup sidebar
	_update_powerup_sidebar()
	
	PowerupSidebar.visible = false

func _connect_signals():
	# Game action buttons
	hit_button.pressed.connect(_on_hit_button_pressed)
	stand_button.pressed.connect(_on_stand_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	# Betting system signals
	betting.balance_changed.connect(_on_balance_changed)
	betting.bet_placed.connect(_on_bet_placed)
	betting.bet_cleared.connect(_on_bet_cleared)
	
	# Bet buttons
	bet5_button.pressed.connect(func(): _place_bet(5))
	bet10_button.pressed.connect(func(): _place_bet(10))
	bet25_button.pressed.connect(func(): _place_bet(25))
	clear_bet_button.pressed.connect(_clear_bet)
	set_bet_button.pressed.connect(_on_set_bet_pressed)
	double_down_button.pressed.connect(_on_double_down_pressed)
	split_button.pressed.connect(_on_split_pressed)
	all_in_button.pressed.connect(_on_all_in_pressed)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_F11:
		toggle_fullscreen()

func toggle_fullscreen():
	var current_mode = DisplayServer.window_get_mode()
	if current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func initialize_game():
	deck = BlackjackUtils.create_deck()
	BlackjackUtils.shuffle_deck(deck)
	player_hand.clear()
	dealer_hand.clear()
	player_total = 0
	dealer_total = 0
	is_game_over = false
	game_started = false
	extra_card_used = false  # Reset extra card usage
	
	split_handler.reset()
	
	_set_game_buttons_enabled(false)
	result_label.text = "Place your bet and press Set Bet to start"
	update_ui()
	_clear_card_sprites()
	chip_manager.clear_chips()

# DECK OPERATIONS
func draw_card() -> Dictionary:
	return BlackjackUtils.draw_card(deck)
	
func _draw_player_card() -> Dictionary:
	var card := draw_card()

	# Lucky Card effect – slight bias toward better cards
	if _is_powerup_active("lucky_card"):
		var value_str: String = card["value"]
		if value_str in ["2", "3", "4", "5", "6"] and randf() < 0.3:
			# 30% chance to redraw if low card
			deck.append(card)  # put card back
			BlackjackUtils.shuffle_deck(deck)
			card = draw_card()
			print("Lucky Card effect: Redrew card!")

	return card

# BETTING
func _place_bet(amount: int):
	if game_started or is_game_over:
		return
	print("=== PLACING BET ===")
	print("Betting: $", amount, " | Current balance: $", betting.get_balance())
	# In free play mode, allow betting even without balance
	if free_play_mode:
		# In free play, just track the bet visually without deducting balance
		betting.current_bet += amount
		betting.bet_placed.emit(amount)
		print("Bet placed (free play mode)! New balance: $", betting.get_balance())
		chip_manager.spawn_chip(amount)
		update_ui()
	elif betting.place_bet(amount):
		print("Bet placed successfully! New balance: $", betting.get_balance())
		# Check balance for comeback quest
		if QuestManager:
			QuestManager.on_balance_check(betting.get_balance())
		chip_manager.spawn_chip(amount)
		update_ui()
	else:
		print("*** INSUFFICIENT FUNDS! ***")
		result_label.text = "Not enough balance!"

func _on_all_in_pressed():
	if game_started or is_game_over:
		return
	var remaining_balance = betting.get_balance()
	# In free play mode, use a default bet amount if balance is 0
	if free_play_mode and remaining_balance <= 0:
		remaining_balance = 25  # Default bet for free play
	if remaining_balance > 0 or free_play_mode:
		print("=== ALL IN! ===")
		print("Betting entire balance: $", remaining_balance)
		# Place the bet directly
		if free_play_mode:
			betting.current_bet += remaining_balance
			betting.bet_placed.emit(remaining_balance)
			print("All-in bet placed (free play mode)! New balance: $", betting.get_balance())
			chip_manager.spawn_chips_for_amount(remaining_balance)
			update_ui()
		elif betting.place_bet(remaining_balance):
			print("All-in bet placed successfully! New balance: $", betting.get_balance())
			# Check balance for comeback quest
			if QuestManager:
				QuestManager.on_balance_check(betting.get_balance())
			# Spawn chips broken down into maximum denominations
			chip_manager.spawn_chips_for_amount(remaining_balance)
			update_ui()
		else:
			print("*** INSUFFICIENT FUNDS! ***")
			result_label.text = "Not enough balance!"
	else:
		print("*** NO BALANCE TO BET! ***")
		result_label.text = "No balance available!"

func _clear_bet():
	if game_started or is_game_over:
		return
	if free_play_mode:
		# In free play mode, just reset the bet without refunding
		betting.current_bet = 0
		betting.bet_cleared.emit()
	else:
		betting.clear_bet()
	game_started = false
	_set_game_buttons_enabled(false)
	_set_betting_buttons_enabled(true)
	result_label.text = "Place your bet and press Set Bet to start"
	update_ui()
	_clear_card_sprites()
	chip_manager.clear_chips()

func _on_set_bet_pressed():
	# In free play mode, allow starting with 0 bet or set a minimum
	var current_bet = betting.get_current_bet()
	if free_play_mode and current_bet == 0:
		# Set a default bet for free play mode
		current_bet = 5
		betting.place_bet(current_bet)
	
	if current_bet > 0:
		print("=== GAME STARTING ===")
		print("Final bet: $", betting.get_current_bet(), " | Balance: $", betting.get_balance())
		game_started = true
		_set_betting_buttons_enabled(false)
		deal_initial_cards()
		if game_started:  # Check if blackjack didn't end the game
			result_label.text = "Your turn - Hit or Stand?"
			_set_game_buttons_enabled(true)  # This calls update_special_buttons() internally
			update_ui()
			render_cards()
	else:
		print("*** NO BET PLACED! ***")
		result_label.text = "Place your bet first!"

# CARD DEALING
func deal_initial_cards():
	player_hand.clear()
	dealer_hand.clear()
	print("=== DEALING INITIAL CARDS ===")
	var player_card1 = _draw_player_card()
	var dealer_card1 = draw_card()
	var player_card2 = _draw_player_card()
	var dealer_card2 = draw_card()
	player_hand.append(player_card1)
	dealer_hand.append(dealer_card1)
	player_hand.append(player_card2)
	dealer_hand.append(dealer_card2)
	print("Player gets: ", player_card1["value"] + player_card1["suit"], " and ", player_card2["value"] + player_card2["suit"])
	print("Dealer gets: ", dealer_card1["value"] + dealer_card1["suit"], " and [HIDDEN]")
	player_total = BlackjackUtils.calculate_hand_total(player_hand)
	dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	print("Player total: ", player_total)
	print("Dealer total: ", dealer_total, " (first card: ", dealer_card1["value"] + dealer_card1["suit"], ")")
	
	# Check for natural blackjack
	if player_total == 21 and player_hand.size() == 2:
		if QuestManager:
			QuestManager.on_blackjack(player_hand)
		# Auto-stand and trigger dealer's turn
		_set_game_buttons_enabled(false)
		_set_betting_buttons_enabled(false)
		result_label.text = "Blackjack! Dealer's turn..."
		update_ui()
		render_cards()
		await get_tree().create_timer(1.0).timeout
		_handle_normal_stand()
		return
	
	# Show dealer card if peek_dealer is active
	if _is_powerup_active("peek_dealer") and dealer_hand.size() >= 2:
		result_label.text = "Peek: Dealer has " + dealer_hand[1]["value"] + dealer_hand[1]["suit"]
	
	# Don't update special buttons here - they'll be updated after buttons are enabled in _on_set_bet_pressed()
	render_cards()

# CARD RENDERING
func render_cards():
	if not deck_node:
		return
	if deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")
	
	if deck_node.has_method("show_hand_from_game"):
		if split_handler.is_split:
			deck_node.call("show_hand_from_game", split_handler.player_hands[0], Vector2(160, 480), 60.0)
			deck_node.call("show_hand_from_game", split_handler.player_hands[1], Vector2(460, 480), 60.0)
		else:
			deck_node.call("show_hand_from_game", player_hand, Vector2(260, 480), 60.0)
		# Check if peek_dealer powerup is active
		var face_down: Array = []
		if not is_game_over:
			# If peek_dealer is active, show all cards
			if not _is_powerup_active("peek_dealer"):
				face_down = [1]
		deck_node.call("show_hand_from_game", dealer_hand, Vector2(260, 240), 60.0, face_down)

func _clear_card_sprites():
	if deck_node and deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")


# PLAYER ACTIONS
func _on_hit_button_pressed():
	if not game_started:
		return
	
	if split_handler.is_split:
		_handle_split_hit()
	else:
		_handle_normal_hit()

func _handle_normal_hit():
	print("=== PLAYER HITS ===")
	
	# NEW: draw card using helper (this includes Lucky Card effect now)
	var new_card = _draw_player_card()
	
	player_hand.append(new_card)
	player_total = BlackjackUtils.calculate_hand_total(player_hand)
	print("Player draws: ", new_card["value"] + new_card["suit"])
	print("Player total: ", player_total)
	
	update_special_buttons()
	update_ui()
	render_cards()
	
	# Bust handling (unchanged)
	if player_total > 21:
		# Check if Extra Card powerup can save player
		if _is_powerup_active("extra_card") and not extra_card_used:
			extra_card_used = true
			
			var bust_card = player_hand.pop_back()
			deck.append(bust_card)  # Put back into deck
			
			player_total = BlackjackUtils.calculate_hand_total(player_hand)
			result_label.text = "Extra Card saved you! (One-time use) - Card removed"
			print("Extra Card powerup prevented bust! Removed: ", bust_card["value"] + bust_card["suit"])
			
			powerup_manager.deactivate_powerup("extra_card")
			_update_powerup_sidebar()
			update_ui()
			render_cards()
		else:
			print("*** PLAYER BUSTS! *** Total: ", player_total)
			betting.forfeit_bet()
			is_game_over = true
			update_ui()
			render_cards()
			game_over("You bust! Dealer wins!")
	
	elif player_total == 21:
		print("Player has 21 - automatically standing")
		_on_stand_button_pressed()

func _handle_split_hit():
	var active_hand = split_handler.get_active_hand()
	if active_hand.is_empty() or split_handler.hand_done[split_handler.active_hand_index]:
		return
	
	print("=== PLAYER HITS (Hand " + str(split_handler.active_hand_index + 1) + ") ===")
	
	# Use shared draw helper so Lucky Card works on split hands too
	var new_card = _draw_player_card()
	split_handler.add_card_to_active_hand(new_card)
	
	var hand_total = split_handler.get_hand_total(split_handler.active_hand_index)
	print("Hand " + str(split_handler.active_hand_index + 1) + " draws: ", new_card["value"] + new_card["suit"])
	print("Hand " + str(split_handler.active_hand_index + 1) + " total: ", hand_total)
	
	update_ui()
	render_cards()
	
	if hand_total > 21:
		print("*** HAND " + str(split_handler.active_hand_index + 1) + " BUSTS! *** Total: ", hand_total)
		split_handler.mark_hand_done(split_handler.active_hand_index)
		_advance_split_hand()
	elif hand_total == 21:
		print("Hand " + str(split_handler.active_hand_index + 1) + " has 21 - automatically standing")
		split_handler.mark_hand_done(split_handler.active_hand_index)
		_advance_split_hand()
	else:
		update_special_buttons()

func _on_stand_button_pressed():
	if not game_started:
		return
	
	if split_handler.is_split:
		_handle_split_stand()
	else:
		_handle_normal_stand()

func _handle_normal_stand():
	print("=== PLAYER STANDS ===")
	print("Player final total: ", player_total)
	_set_game_buttons_enabled(false)
	
	dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	print("Dealer reveals hand: ", dealer_hand[0]["value"] + dealer_hand[0]["suit"], " and ", dealer_hand[1]["value"] + dealer_hand[1]["suit"])
	
	dealer_total = DealerAI.play_dealer_turn(
		dealer_hand,
		Callable(self, "draw_card"),
		Callable(self, "update_ui"),
		Callable(self, "render_cards")
	)
	
	is_game_over = true
	update_ui()
	render_cards()
	determine_winner()

func _handle_split_stand():
	if split_handler.active_hand_index >= 0 and split_handler.active_hand_index < split_handler.player_hands.size():
		var hand_total = split_handler.get_hand_total(split_handler.active_hand_index)
		print("=== PLAYER STANDS (Hand " + str(split_handler.active_hand_index + 1) + ") ===")
		print("Hand " + str(split_handler.active_hand_index + 1) + " final total: ", hand_total)
		split_handler.mark_hand_done(split_handler.active_hand_index)
		_advance_split_hand()

func _on_double_down_pressed():
	if split_handler.is_split:
		result_label.text = "Cannot double down after split!"
	elif betting.get_current_bet() > 0 and player_hand.size() == 2 and game_started:
		var original_bet = betting.get_current_bet()
		print("=== PLAYER DOUBLES DOWN ===")
		print("Original bet: $", original_bet, " | Doubling to: $", original_bet * 2)

		# FREE PLAY MODE
		if free_play_mode:
			betting.current_bet += original_bet
			betting.bet_placed.emit(original_bet)

			# NEW — uses Lucky Card logic
			var double_card = _draw_player_card()
			player_hand.append(double_card)

			player_total = BlackjackUtils.calculate_hand_total(player_hand)
			print("Player draws: ", double_card["value"] + double_card["suit"])
			print("Player total: ", player_total)

			update_ui()
			render_cards()
			_on_stand_button_pressed()

		# NORMAL MODE
		elif betting.place_bet(original_bet):

			# NEW — also uses Lucky Card logic
			var double_card = _draw_player_card()
			player_hand.append(double_card)

			player_total = BlackjackUtils.calculate_hand_total(player_hand)
			print("Player draws: ", double_card["value"] + double_card["suit"])
			print("Player total: ", player_total)

			update_ui()
			render_cards()
			_on_stand_button_pressed()

		else:
			result_label.text = "Not enough balance to double down!"

	else:
		result_label.text = "Can only double down on first two cards!"

func _on_split_pressed():
	if betting.get_current_bet() > 0 and player_hand.size() == 2 and game_started and not split_handler.is_split:
		# Check if cards have same blackjack value (not just same rank)
		var card1_value = _get_card_blackjack_value(player_hand[0])
		var card2_value = _get_card_blackjack_value(player_hand[1])
		if card1_value == card2_value:
			var original_bet = betting.get_current_bet()
			if free_play_mode:
				betting.current_bet += original_bet
				betting.bet_placed.emit(original_bet)
				_initialize_split(original_bet)
			elif betting.place_bet(original_bet):
				_initialize_split(original_bet)
			else:
				result_label.text = "Not enough balance to split!"
		else:
			result_label.text = "Can only split cards with same value!"
	else:
		if split_handler.is_split:
			result_label.text = "Already split!"
		else:
			result_label.text = "Can only split on first two cards!"

# Get blackjack value of a single card
func _get_card_blackjack_value(card: Dictionary) -> int:
	match card["value"]:
		"2": return 2
		"3": return 3
		"4": return 4
		"5": return 5
		"6": return 6
		"7": return 7
		"8": return 8
		"9": return 9
		"10", "J", "Q", "K": return 10
		"A": return 11
		_: return 0

func _initialize_split(original_bet: int):
	var card1 = player_hand[0]
	var card2 = player_hand[1]
	var cards_info = split_handler.initialize_split(
		card1,
		card2,
		original_bet,
		Callable(self, "_draw_player_card"))
	
	print("=== PLAYER SPLITS ===")
	print("Hand 1: ", card1["value"] + card1["suit"], " + ", cards_info["hand1_card"]["value"] + cards_info["hand1_card"]["suit"])
	print("Hand 2: ", card2["value"] + card2["suit"], " + ", cards_info["hand2_card"]["value"] + cards_info["hand2_card"]["suit"])
	
	# Check if first hand has blackjack (21)
	var hand1_total = split_handler.get_hand_total(0)
	if hand1_total == 21:
		print("Hand 1 has 21 - moving to hand 2")
		split_handler.mark_hand_done(0)
		split_handler.active_hand_index = 1
		var hand2_total = split_handler.get_hand_total(1)
		if hand2_total == 21:
			print("Hand 2 also has 21 - both hands done")
			split_handler.mark_hand_done(1)
			_on_stand_button_pressed()
		else:
			result_label.text = "Hand 1: 21! Playing Hand 2..."
	else:
		result_label.text = "Playing Hand 1..."
	
	double_down_button.disabled = true
	split_button.disabled = true
	update_ui()
	render_cards()

func _advance_split_hand():
	var next_hand = split_handler.advance_to_next_hand()
	if next_hand >= 0:
		result_label.text = "Playing Hand " + str(next_hand + 1) + "..."
		update_ui()
		render_cards()
	else:
		_start_dealer_turn()

func _start_dealer_turn():
	print("=== ALL HANDS DONE - DEALER'S TURN ===")
	_set_game_buttons_enabled(false)
	
	dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	print("Dealer reveals hand: ", dealer_hand[0]["value"] + dealer_hand[0]["suit"], " and ", dealer_hand[1]["value"] + dealer_hand[1]["suit"])
	
	dealer_total = DealerAI.play_dealer_turn(
		dealer_hand,
		Callable(self, "draw_card"),
		Callable(self, "update_ui"),
		Callable(self, "render_cards")
	)
	
	is_game_over = true
	update_ui()
	render_cards()
	determine_winner()

# UI UPDATES
func update_ui():
	UIManager.update_all_ui(
		balance_label, bet_label, player_label, dealer_label,
		betting, player_hand, dealer_hand, split_handler,
		game_started, is_game_over
	)
	player_total = BlackjackUtils.calculate_hand_total(player_hand)  # For compatibility

func show_final_cards():
	UIManager.show_final_cards_ui(
		balance_label, bet_label, player_label, dealer_label,
		betting, player_hand, dealer_hand, split_handler
	)
	player_total = BlackjackUtils.calculate_hand_total(player_hand)  # For compatibility

func update_special_buttons():
	if not split_button or not double_down_button:
		return
	UIManager.update_special_buttons(double_down_button, split_button, split_handler, game_started, player_hand)

func _set_game_buttons_enabled(enabled: bool):
	hit_button.disabled = not enabled
	stand_button.disabled = not enabled
	if not enabled:
		double_down_button.disabled = true
		split_button.disabled = true
	else:
		# When enabling, update special buttons based on current game state
		update_special_buttons()

func _set_betting_buttons_enabled(enabled: bool):
	bet5_button.disabled = not enabled
	bet10_button.disabled = not enabled
	bet25_button.disabled = not enabled
	set_bet_button.disabled = not enabled
	all_in_button.disabled = not enabled
	clear_bet_button.disabled = not enabled

# GAME FLOW & WINNER DETERMINATION
func determine_winner():
	dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	print("=== DETERMINING WINNER ===")
	print("Dealer: ", dealer_total)
	
	var result: Dictionary
	var player_won = false
	var bet_amount = betting.get_current_bet()
	
	# Check for insurance powerup if dealer has blackjack
	if _is_powerup_active("insurance"):
		if dealer_total == 21 and dealer_hand.size() == 2:
			# Insurance pays out even if player loses
			var insurance_payout = int(bet_amount * 0.5)
			betting.add_money(insurance_payout)
			result_label.text = "Insurance paid out: $" + str(insurance_payout)
			
			# Deactivate after one use
			if powerup_manager:
				powerup_manager.deactivate_powerup("insurance")
				_update_powerup_sidebar()
	
	if split_handler.is_split:
		result = WinnerCalculator.determine_split_winner(split_handler, dealer_hand, betting)
		# Check if any hand won for split - check message for "Won" or "busts"
		var message = result["message"]
		if "Won" in message or "busts" in message:
			player_won = true
	else:
		result = WinnerCalculator.determine_normal_winner(player_hand, dealer_hand, betting)
		player_total = result["player_total"]
		var message = result["message"]
		player_won = "You win" in message or "Dealer busts" in message
		
		# Check for perfect hand (21 with more than 2 cards)
		if player_won and player_total == 21 and player_hand.size() > 2:
			if QuestManager:
				QuestManager.on_perfect_hand(player_hand, player_total)
	
	dealer_total = result["dealer_total"]
	
	# Apply double_reward powerup if player won
	var double_reward_was_active = _is_powerup_active("double_reward")
	var final_message = result["message"]
	if player_won and double_reward_was_active:
		# Double the winnings by adding the bet amount again
		betting.add_money(bet_amount)
		print("Double Reward: Added extra $", bet_amount, " to winnings!")
		final_message = result["message"] + " (Double Reward: +$" + str(bet_amount) + ")"
		# Deactivate after use
		powerup_manager.deactivate_powerup("double_reward")
		_update_powerup_sidebar()
	
	# Update quest progress
	if QuestManager:
		if player_won:
			QuestManager.on_game_won(player_hand, bet_amount, betting.get_balance())
		else:
			QuestManager.on_game_lost()
	
	game_over(final_message)

func game_over(message):
	print("=== GAME OVER ===")
	print("Result: ", message)
	print("Final balance: $", betting.get_balance())
	result_label.text = message
	_set_game_buttons_enabled(false)
	is_game_over = true
	show_final_cards()
	print("=== COUNTDOWN TO NEXT ROUND ===")
	for i in range(4, 0, -1):
		result_label.text = message + " - New round in " + str(i) + "..."
		show_final_cards()
		await get_tree().create_timer(1.0).timeout
	discard_all_cards()
	if auto_restart_delay > 0:
		await get_tree().create_timer(auto_restart_delay - 4.0).timeout
		# In free play mode, always allow restart
		if free_play_mode or betting.get_balance() > 0:
			start_new_round()
		else:
			result_label.text = "Out of funds - go to menu"

func discard_all_cards():
	player_hand.clear()
	dealer_hand.clear()
	player_total = 0
	dealer_total = 0
	is_game_over = false
	game_started = false
	split_handler.reset()
	_set_game_buttons_enabled(false)
	_set_betting_buttons_enabled(true)
	_clear_card_sprites()
	print("Cards discarded after round")

func start_new_round():
	initialize_game()

# MENU & NAVIGATION
func _on_restart_pressed():
	betting.reset_balance()
	discard_all_cards()
	start_new_round()
	
func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")

# BETTING SYSTEM SIGNAL HANDLERS
func _on_balance_changed(new_balance):
	balance_label.text = "Balance: $" + str(new_balance)

func _on_bet_placed(amount):
	bet_label.text = "Bet: $" + str(betting.get_current_bet())

func _on_bet_cleared():
	bet_label.text = "Bet: $0"

# POWERUP MANAGEMENT
func _initialize_powerup_manager():
	powerup_manager = get_node_or_null("/root/PowerupManager")
	if not powerup_manager:
		print("DEBUG Plus: PowerupManager not found at /root/PowerupManager")


func _update_powerup_sidebar():
	if not powerup_manager:
		print("DEBUG Plus: powerup_manager is null")
	if not powerup_list:
		print("DEBUG Plus: powerup_list is null")
	if not powerup_manager or not powerup_list:
		return
	if not powerup_manager or not powerup_list:
		print("DEBUG Plus: missing powerup_manager or powerup_list")
		return

	# DEBUG: see what manager knows
	print("DEBUG Plus: updating sidebar")
	print("DEBUG Plus: all_powerups size =", powerup_manager.all_powerups.size())

	# Clear existing items
	for child in powerup_list.get_children():
		child.queue_free()

	var owned_any := false

	for powerup in powerup_manager.all_powerups:
		print("DEBUG Plus: powerup", powerup.id, "owned:", powerup.owned, "active:", powerup.active)
		if powerup.owned:
			owned_any = true
			var item := _create_powerup_sidebar_item(powerup)
			powerup_list.add_child(item)

	if not owned_any:
		var empty_label = Label.new()
		empty_label.text = "No powerups owned"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		powerup_list.add_child(empty_label)

func _create_powerup_sidebar_item(powerup) -> Control:
	var container = VBoxContainer.new()
	container.custom_minimum_size = Vector2(0, 80)
	
	var name_label = Label.new()
	name_label.text = powerup.name
	name_label.add_theme_font_size_override("font_size", 14)
	container.add_child(name_label)
	
	var desc_label = Label.new()
	desc_label.text = powerup.description
	desc_label.add_theme_font_size_override("font_size", 10)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	container.add_child(desc_label)
	
	# Status and button container
	var status_container = HBoxContainer.new()
	
	var status_label = Label.new()
	if powerup.active:
		status_label.text = "ACTIVE"
		status_label.modulate = Color.GREEN
	else:
		status_label.text = "Inactive"
		status_label.modulate = Color.GRAY
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_container.add_child(status_label)
	
	# Activation/Deactivation button
	var action_button = Button.new()

	# Lucky Card is passive - no button needed
	if powerup.id == "lucky_card":
		action_button.text = "Passive"
		action_button.disabled = true
	else:
		if powerup.active:
			action_button.text = "Deactivate"
			action_button.pressed.connect(func(): _on_powerup_deactivate(powerup.id))
		else:
			action_button.text = "Activate"
			action_button.pressed.connect(func(): _on_powerup_activate(powerup.id))

	action_button.custom_minimum_size = Vector2(80, 0)
	status_container.add_child(action_button)
	
	container.add_child(status_container)
	
	return container

func _on_powerup_activate(powerup_id: String):
	if not powerup_manager:
		return
	
	if powerup_manager.activate_powerup(powerup_id):
		print("Powerup activated: ", powerup_id)
		_apply_powerup_effect(powerup_id)
		_update_powerup_sidebar()
	else:
		print("Failed to activate powerup: ", powerup_id)

func _on_powerup_deactivate(powerup_id: String):
	if not powerup_manager:
		return
	
	if powerup_manager.deactivate_powerup(powerup_id):
		print("Powerup deactivated: ", powerup_id)
		_remove_powerup_effect(powerup_id)
		_update_powerup_sidebar()
	else:
		print("Failed to deactivate powerup: ", powerup_id)

func _apply_powerup_effect(powerup_id: String):
	match powerup_id:
		"peek_dealer":
			# Show dealer's hidden card if game has started
			if game_started and dealer_hand.size() >= 2:
				result_label.text = "Peek Dealer: " + dealer_hand[1]["value"] + dealer_hand[1]["suit"]
		"lucky_card":
			result_label.text = "Lucky Card activated - better cards incoming!"
		"double_reward":
			result_label.text = "Double Reward activated - next win will be doubled!"
		"insurance":
			result_label.text = "Insurance activated - protected from dealer blackjack!"
		"extra_card":
			result_label.text = "Extra Card activated - can draw one extra card!"

func _remove_powerup_effect(powerup_id: String):
	# Remove any visual effects when deactivating
	if powerup_id == "peek_dealer":
		# Re-render cards to hide dealer card again
		render_cards()
	pass

func _is_powerup_active(powerup_id: String) -> bool:
	if not powerup_manager:
		return false
	var powerup = powerup_manager.get_powerup_by_id(powerup_id)
	return powerup != null and powerup.owned and powerup.active

@onready var PowerupSidebar: Panel = $"GameScene/PowerupSidebar"
@onready var Power_Ups: Button = $"GameScene/Power Ups"


func _on_power_ups_pressed() -> void:
	PowerupSidebar.visible = true
	Power_Ups.visible = false

func _on_backbutton_pressed() -> void:
	PowerupSidebar.visible = false
	Power_Ups.visible = true
