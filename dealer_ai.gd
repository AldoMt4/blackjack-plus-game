# dealer_ai.gd
# Handles dealer turn logic
class_name DealerAI

# Executes dealer's turn (must hit until 17 or higher)
# draw_card_func: Callable that returns a Dictionary (card)
# update_ui_func: Optional Callable to update UI during dealer turn
# render_cards_func: Optional Callable to render cards during dealer turn
# Returns: final dealer total
static func play_dealer_turn(dealer_hand: Array, draw_card_func: Callable, update_ui_func: Callable = Callable(), render_cards_func: Callable = Callable()) -> int:
	var dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
	print("=== DEALER'S TURN ===")
	print("Dealer reveals hand: ", dealer_hand[0]["value"] + dealer_hand[0]["suit"], " and ", dealer_hand[1]["value"] + dealer_hand[1]["suit"])
	print("Dealer total: ", dealer_total)
	
	while dealer_total < 17:
		var dealer_card = draw_card_func.call()
		dealer_hand.append(dealer_card)
		dealer_total = BlackjackUtils.calculate_hand_total(dealer_hand)
		print("Dealer draws: ", dealer_card["value"] + dealer_card["suit"], " - New total: ", dealer_total)
		if update_ui_func.is_valid():
			update_ui_func.call()
		if render_cards_func.is_valid():
			render_cards_func.call()
	
	if dealer_total > 21:
		print("Dealer BUSTS! Final total: ", dealer_total)
	else:
		print("Dealer final total: ", dealer_total)
	
	return dealer_total

