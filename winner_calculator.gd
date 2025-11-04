# winner_calculator.gd
# Handles winner determination and payout calculations
class_name WinnerCalculator

# Calculate winner for a single hand
static func calculate_hand_result(player_total: int, dealer_total: int, bet_amount: int) -> Dictionary:
	var result = {
		"message": "",
		"winnings": 0,
		"bet_returned": true
	}
	
	if player_total > 21:
		result["message"] = "Bust (Lost $%d)" % bet_amount
		result["winnings"] = 0
		result["bet_returned"] = false
	elif dealer_total > 21:
		result["message"] = "Dealer busts (Won $%d)" % (bet_amount * 2)
		result["winnings"] = bet_amount * 2  # Includes bet return
		result["bet_returned"] = true
	elif player_total > dealer_total:
		result["message"] = "Win (Won $%d)" % (bet_amount * 2)
		result["winnings"] = bet_amount * 2  # Includes bet return
		result["bet_returned"] = true
	elif player_total < dealer_total:
		result["message"] = "Lost $%d" % bet_amount
		result["winnings"] = 0
		result["bet_returned"] = false
	else:
		result["message"] = "Push (Tied)"
		result["winnings"] = bet_amount  # Bet returned
		result["bet_returned"] = true
	
	return result

# Determine winner for normal (non-split) game
static func determine_normal_winner(player_hand: Array, dealer_hand: Array, betting_system) -> Dictionary:
	var player_total = BlackjackUtils.calculate_hand_total(player_hand)
	var dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	
	var message = ""
	
	if player_total > 21 and dealer_total > 21:
		betting_system.forfeit_bet()
		message = "Both bust! Dealer wins!"
	elif player_total > 21:
		betting_system.forfeit_bet()
		message = "You bust! Dealer wins!"
	elif dealer_total > 21:
		betting_system.payout(2.0)
		message = "Dealer busts! You win!"
	elif player_total > dealer_total:
		betting_system.payout(2.0)
		message = "You win!"
	elif player_total < dealer_total:
		betting_system.forfeit_bet()
		message = "Dealer wins!"
	else:
		betting_system.payout(1.0)
		message = "Push! It's a tie!"
	
	return {
		"message": message,
		"player_total": player_total,
		"dealer_total": dealer_total
	}

# Determine winner for split hands
static func determine_split_winner(split_handler: SplitHandler, dealer_hand: Array, betting_system) -> Dictionary:
	var dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	var results = []
	var total_winnings = 0
	
	for i in range(split_handler.player_hands.size()):
		var hand_info = split_handler.get_hand_info(i)
		var hand_total = hand_info["total"]
		var hand_bet = hand_info["bet"]
		
		print("Hand " + str(i + 1) + ": ", hand_total, " | Bet: $", hand_bet)
		
		var hand_result = calculate_hand_result(hand_total, dealer_total, hand_bet)
		var hand_message = "Hand " + str(i + 1) + ": " + hand_result["message"]
		
		results.append(hand_message)
		total_winnings += hand_result["winnings"]
		print(hand_message)
	
	# Apply winnings to balance
	# Both bets were already deducted when split happened
	# Now we add back winnings for each hand
	var total_bet = split_handler.get_total_bet()
	var current_balance = betting_system.get_balance()
	# Add winnings (winnings already include the bet return for wins)
	betting_system.player_balance = current_balance + total_winnings
	betting_system.current_bet = 0
	betting_system.balance_changed.emit(betting_system.player_balance)
	betting_system.save_balance()
	
	var final_message = results[0] + " | " + results[1]
	if total_winnings > total_bet:
		final_message += " | Net: +$" + str(total_winnings - total_bet)
	elif total_winnings < total_bet:
		final_message += " | Net: -$" + str(total_bet - total_winnings)
	else:
		final_message += " | Net: $0"
	
	return {
		"message": final_message,
		"dealer_total": dealer_total,
		"total_winnings": total_winnings
	}

