# split_handler.gd
# Handles all split hand logic and state management
class_name SplitHandler

var is_split: bool = false
var player_hands: Array = []      # Array of arrays when split
var active_hand_index: int = 0     # Which hand is currently being played (0 or 1)
var hand_done: Array = []         # Array of booleans tracking if each hand is done
var hand_bets: Array = []        # Array of bet amounts for each hand

func reset():
	is_split = false
	player_hands.clear()
	active_hand_index = 0
	hand_done.clear()
	hand_bets.clear()

func initialize_split(card1: Dictionary, card2: Dictionary, bet_amount: int, draw_card_func: Callable):
	is_split = true
	player_hands = [[card1], [card2]]
	hand_bets = [bet_amount, bet_amount]
	hand_done = [false, false]
	active_hand_index = 0
	
	# Deal one card to each hand
	var new_card1 = draw_card_func.call()
	var new_card2 = draw_card_func.call()
	player_hands[0].append(new_card1)
	player_hands[1].append(new_card2)
	
	return {
		"hand1_card": new_card1,
		"hand2_card": new_card2
	}

func get_active_hand() -> Array:
	if is_split and active_hand_index < player_hands.size():
		return player_hands[active_hand_index]
	return []

func get_hand_total(hand_index: int) -> int:
	if hand_index < player_hands.size():
		return BlackjackUtils.calculate_hand_total(player_hands[hand_index])
	return 0

func add_card_to_active_hand(card: Dictionary):
	if is_split and active_hand_index < player_hands.size():
		player_hands[active_hand_index].append(card)

func mark_hand_done(hand_index: int):
	if hand_index < hand_done.size():
		hand_done[hand_index] = true

func advance_to_next_hand() -> int:
	# Find next active hand, returns -1 if all done
	var next_hand = -1
	for i in range(player_hands.size()):
		if not hand_done[i]:
			next_hand = i
			break
	
	if next_hand >= 0:
		active_hand_index = next_hand
		return next_hand
	return -1

func are_all_hands_done() -> bool:
	for done in hand_done:
		if not done:
			return false
	return true

func get_hand_info(hand_index: int) -> Dictionary:
	if hand_index < player_hands.size():
		return {
			"hand": player_hands[hand_index],
			"total": get_hand_total(hand_index),
			"bet": hand_bets[hand_index] if hand_index < hand_bets.size() else 0,
			"done": hand_done[hand_index] if hand_index < hand_done.size() else false
		}
	return {}

func get_all_hands_info() -> Array:
	var info = []
	for i in range(player_hands.size()):
		info.append(get_hand_info(i))
	return info

func get_total_bet() -> int:
	var total = 0
	for bet in hand_bets:
		total += bet
	return total


