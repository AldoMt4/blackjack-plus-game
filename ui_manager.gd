# ui_manager.gd
# Handles all UI updates and label management
class_name UIManager

# Update balance and bet labels
static func update_betting_labels(balance_label: Label, bet_label: Label, betting_system, split_handler: SplitHandler):
	balance_label.text = "Balance: $" + str(betting_system.get_balance())
	
	if split_handler.is_split:
		var total_bet = split_handler.get_total_bet()
		bet_label.text = "Bet: $" + str(total_bet) + " ($" + str(split_handler.hand_bets[0]) + " + $" + str(split_handler.hand_bets[1]) + ")"
	else:
		bet_label.text = "Bet: $" + str(betting_system.get_current_bet())

# Update player hand total label
static func update_player_label(player_label: Label, player_hand: Array, split_handler: SplitHandler, game_started: bool, bet: int):
	if not game_started or (not split_handler.is_split and bet == 0):
		player_label.text = "??"
		return
	
	if split_handler.is_split:
		var hand1_info = split_handler.get_hand_info(0)
		var hand2_info = split_handler.get_hand_info(1)
		
		var hand1_text := "Hand 1"
		if split_handler.active_hand_index == 0 and not hand1_info["done"]:
			hand1_text += " (Active)"
		if hand1_info["done"]:
			hand1_text += " (Done)"
		hand1_text += ": " + str(hand1_info["total"])
		
		var hand2_text := "Hand 2"
		if split_handler.active_hand_index == 1 and not hand2_info["done"]:
			hand2_text += " (Active)"
		if hand2_info["done"]:
			hand2_text += " (Done)"
		hand2_text += ": " + str(hand2_info["total"])
		
		player_label.text = hand1_text + " | " + hand2_text
	else:
		var total = BlackjackUtils.calculate_hand_total(player_hand)
		player_label.text = str(total)

# Update dealer label
static func update_dealer_label(dealer_label: Label, dealer_hand: Array, is_game_over: bool):
	if is_game_over:
		var dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
		dealer_label.text = str(dealer_total)
	else:
		# Show only first card value (second card is face down)
		if dealer_hand.size() > 0:
			var visible_cards = [dealer_hand[0]]
			var visible_total = BlackjackUtils.calculate_hand_total(visible_cards)
			dealer_label.text = str(visible_total) + " + ??"
		else:
			dealer_label.text = "??"

# Update all UI labels
static func update_all_ui(balance_label: Label, bet_label: Label, player_label: Label, dealer_label: Label, 
		betting_system, player_hand: Array, dealer_hand: Array, split_handler: SplitHandler, 
		game_started: bool, is_game_over: bool):
	var bet = betting_system.get_current_bet()
	
	update_betting_labels(balance_label, bet_label, betting_system, split_handler)
	update_player_label(player_label, player_hand, split_handler, game_started, bet)
	update_dealer_label(dealer_label, dealer_hand, is_game_over)

# Show final cards UI
static func show_final_cards_ui(balance_label: Label, bet_label: Label, player_label: Label, dealer_label: Label,
		betting_system, player_hand: Array, dealer_hand: Array, split_handler: SplitHandler):
	var dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	dealer_label.text = str(dealer_total)
	balance_label.text = "Balance: $" + str(betting_system.get_balance())
	
	if split_handler.is_split:
		var hand1_total = split_handler.get_hand_total(0)
		var hand2_total = split_handler.get_hand_total(1)
		player_label.text = "Hand 1: " + str(hand1_total) + " | Hand 2: " + str(hand2_total)
		
		var total_bet = split_handler.get_total_bet()
		bet_label.text = "Bet: $" + str(total_bet) + " ($" + str(split_handler.hand_bets[0]) + " + $" + str(split_handler.hand_bets[1]) + ")"
	else:
		var player_total = BlackjackUtils.calculate_hand_total(player_hand)
		player_label.text = str(player_total)
		bet_label.text = "Bet: $" + str(betting_system.get_current_bet())

# Update special buttons (double down, split)
static func update_special_buttons(double_down_button: Button, split_button: Button, 
		split_handler: SplitHandler, game_started: bool, player_hand: Array):
	if split_handler.is_split:
		# In split mode, disable special buttons
		double_down_button.disabled = true
		split_button.disabled = true
	elif game_started and player_hand.size() == 2:
		double_down_button.disabled = false
		split_button.disabled = player_hand[0]["value"] != player_hand[1]["value"]
	else:
		double_down_button.disabled = true
		split_button.disabled = true

