# blackjack_utils.gd
# Utility functions for blackjack game logic
class_name BlackjackUtils

# Creates a standard 52-card deck
# Returns: Array of card dictionaries with "suit" and "value" keys
static func create_deck() -> Array:
	var suits = ["♥", "♦", "♣", "♠"]
	var values = ["2","3","4","5","6","7","8","9","10","J","Q","K","A"]
	var new_deck = []
	for suit in suits:
		for value in values:
			new_deck.append({"suit": suit, "value": value})
	return new_deck

# Shuffles a deck array in place
static func shuffle_deck(deck: Array) -> void:
	deck.shuffle()

# Draws a card from the deck (removes and returns last card)
# If deck is empty, creates and shuffles a new deck
static func draw_card(deck: Array) -> Dictionary:
	if deck.is_empty():
		deck.clear()
		var new_deck = create_deck()
		deck.append_array(new_deck)
		shuffle_deck(deck)
		print("Deck reshuffled!")
	return deck.pop_back()

# Calculates the total value of a hand
# Handles aces as 11 or 1 depending on total
# Returns: int total value
static func calculate_hand_total(hand: Array) -> int:
	var total := 0
	var aces := 0
	for card in hand:
		match card["value"]:
			"2": total += 2
			"3": total += 3
			"4": total += 4
			"5": total += 5
			"6": total += 6
			"7": total += 7
			"8": total += 8
			"9": total += 9
			"10", "J", "Q", "K": total += 10
			"A":
				total += 11
				aces += 1
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	return total

