# Game.gd
extends Node2D

@onready var deck_node: Node2D = $Cards   # Node with Deck.gd attached

# --- Game state ---
var deck: Array = []        # logical deck used only for labels / totals
var player_hand = []
var dealer_hand = []
var player_total := 0
var dealer_total := 0
var is_game_over := false
var auto_restart_delay := 5.0
var game_started := false   # start only after "Set Bet"
# Split state
var is_split := false
var player_hands := []      # Array of arrays when split
var active_hand_index := 0  # Which hand is currently being played (0 or 1)
var hand_done := []         # Array of booleans tracking if each hand is done
var hand_bets := []         # Array of bet amounts for each hand

# --- UI refs ---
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

@onready var betting = $Betting

func _ready():
	# Connect buttons
	hit_button.pressed.connect(_on_hit_button_pressed)
	stand_button.pressed.connect(_on_stand_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	# Connect betting system signals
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
	
	initialize_game()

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
	# Initialize deck and game state
	deck = create_deck()
	shuffle_deck()
	player_hand.clear()
	dealer_hand.clear()
	player_total = 0
	dealer_total = 0
	is_game_over = false
	game_started = false
	# Reset split state
	is_split = false
	player_hands.clear()
	active_hand_index = 0
	hand_done.clear()
	hand_bets.clear()
	
	# Disable all game buttons until bet is set
	hit_button.disabled = true
	stand_button.disabled = true
	double_down_button.disabled = true
	split_button.disabled = true
	
	result_label.text = "Place your bet and press Set Bet to start"
	update_ui()
	# also clear any rendered sprites
	if deck_node and deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")

func _place_bet(amount: int):
	print("=== PLACING BET ===")
	print("Betting: $", amount, " | Current balance: $", betting.get_balance())
	if betting.place_bet(amount):
		print("Bet placed successfully! New balance: $", betting.get_balance())
		update_ui()
	else:
		print("*** INSUFFICIENT FUNDS! ***")
		result_label.text = "Not enough balance!"

func _clear_bet():
	betting.clear_bet()
	game_started = false
	hit_button.disabled = true
	stand_button.disabled = true
	double_down_button.disabled = true
	split_button.disabled = true
	result_label.text = "Place your bet and press Set Bet to start"
	update_ui()
	# clear any sprites
	if deck_node and deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")

func _on_set_bet_pressed():
	if betting.get_current_bet() > 0:
		print("=== GAME STARTING ===")
		print("Final bet: $", betting.get_current_bet(), " | Balance: $", betting.get_balance())
		game_started = true
		deal_initial_cards()
		result_label.text = "Your turn - Hit or Stand?"
		hit_button.disabled = false
		stand_button.disabled = false
		update_ui()
		render_cards()
	else:
		print("*** NO BET PLACED! ***")
		result_label.text = "Place your bet first!"

func deal_initial_cards():
	player_hand.clear()
	dealer_hand.clear()
	print("=== DEALING INITIAL CARDS ===")
	var player_card1 = draw_card()
	var dealer_card1 = draw_card()
	var player_card2 = draw_card()
	var dealer_card2 = draw_card()
	player_hand.append(player_card1)
	dealer_hand.append(dealer_card1)
	player_hand.append(player_card2)
	dealer_hand.append(dealer_card2)
	print("Player gets: ", player_card1["value"] + player_card1["suit"], " and ", player_card2["value"] + player_card2["suit"])
	print("Dealer gets: ", dealer_card1["value"] + dealer_card1["suit"], " and [HIDDEN]")
	player_total = calculate_hand_total(player_hand)
	dealer_total = calculate_hand_total(dealer_hand)
	print("Player total: ", player_total)
	print("Dealer total: ", dealer_total, " (first card: ", dealer_card1["value"] + dealer_card1["suit"], ")")
	update_special_buttons()
	render_cards()

# --- Renders the actual Card.tscn sprites via Deck.gd ---
func render_cards():
	if not deck_node:
		return
	if deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")
	# tweak positions/spacings to taste
	if deck_node.has_method("show_hand_from_game"):
		if is_split:
			# Render both split hands
			deck_node.call("show_hand_from_game", player_hands[0], Vector2(160, 480), 60.0)  # left hand
			deck_node.call("show_hand_from_game", player_hands[1], Vector2(460, 480), 60.0)  # right hand
		else:
			deck_node.call("show_hand_from_game", player_hand, Vector2(260, 480), 60.0)  # single hand
		# Hide dealer's second card (index 1) if game is not over
		var face_down: Array = [] if is_game_over else [1]
		deck_node.call("show_hand_from_game", dealer_hand, Vector2(260, 240), 60.0, face_down)  # dealer row

func update_special_buttons():
	if is_split:
		# In split mode, disable special buttons
		double_down_button.disabled = true
		split_button.disabled = true
	elif game_started and player_hand.size() == 2:
		double_down_button.disabled = false
		split_button.disabled = player_hand[0]["value"] != player_hand[1]["value"]
	else:
		double_down_button.disabled = true
		split_button.disabled = true

func _on_double_down_pressed():
	if is_split:
		result_label.text = "Cannot double down after split!"
	elif betting.get_current_bet() > 0 and player_hand.size() == 2 and game_started:
		var original_bet = betting.get_current_bet()
		print("=== PLAYER DOUBLES DOWN ===")
		print("Original bet: $", original_bet, " | Doubling to: $", original_bet * 2)
		if betting.place_bet(original_bet):
			var double_card = draw_card()
			player_hand.append(double_card)
			player_total = calculate_hand_total(player_hand)
			print("Player draws: ", double_card["value"] + double_card["suit"])
			print("Player total: ", player_total)
			update_ui()
			render_cards()
			_on_stand_button_pressed()  # auto-stand
		else:
			result_label.text = "Not enough balance to double down!"
	else:
		result_label.text = "Can only double down on first two cards!"

func _on_split_pressed():
	if betting.get_current_bet() > 0 and player_hand.size() == 2 and game_started and not is_split:
		if player_hand[0]["value"] == player_hand[1]["value"]:
			var original_bet = betting.get_current_bet()
			if betting.place_bet(original_bet):
				print("=== PLAYER SPLITS ===")
				# Create two separate hands
				var card1 = player_hand[0]
				var card2 = player_hand[1]
				player_hands = [[card1], [card2]]
				hand_bets = [original_bet, original_bet]
				hand_done = [false, false]
				active_hand_index = 0
				is_split = true
				
				# Deal one card to each hand
				var new_card1 = draw_card()
				var new_card2 = draw_card()
				player_hands[0].append(new_card1)
				player_hands[1].append(new_card2)
				
				print("Hand 1: ", card1["value"] + card1["suit"], " + ", new_card1["value"] + new_card1["suit"])
				print("Hand 2: ", card2["value"] + card2["suit"], " + ", new_card2["value"] + new_card2["suit"])
				
				# Check if first hand has blackjack (21)
				var hand1_total = calculate_hand_total(player_hands[0])
				if hand1_total == 21:
					print("Hand 1 has 21 - moving to hand 2")
					hand_done[0] = true
					active_hand_index = 1
					# Check if hand 2 also has 21
					var hand2_total = calculate_hand_total(player_hands[1])
					if hand2_total == 21:
						print("Hand 2 also has 21 - both hands done")
						hand_done[1] = true
						_on_stand_button_pressed()  # Start dealer turn
					else:
						result_label.text = "Hand 1: 21! Playing Hand 2..."
				else:
					result_label.text = "Playing Hand 1..."
				
				double_down_button.disabled = true
				split_button.disabled = true
				update_ui()
				render_cards()
			else:
				result_label.text = "Not enough balance to split!"
		else:
			result_label.text = "Can only split pairs!"
	else:
		if is_split:
			result_label.text = "Already split!"
		else:
			result_label.text = "Can only split on first two cards!"

# --- Logical (text) deck for labels/totals ---
func create_deck():
	var suits = ["♥", "♦", "♣", "♠"]
	var values = ["2","3","4","5","6","7","8","9","10","J","Q","K","A"]
	var new_deck = []
	for suit in suits:
		for value in values:
			new_deck.append({"suit": suit, "value": value})
	return new_deck

func shuffle_deck():
	deck.shuffle()

func draw_card():
	if deck.is_empty():
		deck = create_deck()
		shuffle_deck()
		print("Deck reshuffled!")
	return deck.pop_back()

func calculate_hand_total(hand):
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

func update_ui():
	var bet = betting.get_current_bet()
	balance_label.text = "Balance: $" + str(betting.get_balance())
	
	if is_split:
		var total_bet = hand_bets[0] + hand_bets[1]
		bet_label.text = "Bet: $" + str(total_bet) + " ($" + str(hand_bets[0]) + " + $" + str(hand_bets[1]) + ")"
	else:
		bet_label.text = "Bet: $" + str(bet)
	
	dealer_total = calculate_hand_total(dealer_hand)

	if not game_started or (not is_split and bet == 0):
		if is_split:
			# Show split hands
			pass  # Will be handled below
		else:
			player_label.text = "Player: ??"
			dealer_label.text = "Dealer: ??"
			return
	
	if is_split:
		# Display both hands
		var hand1_total = calculate_hand_total(player_hands[0])
		var hand2_total = calculate_hand_total(player_hands[1])
		
		var hand1_text := "Hand 1"
		if active_hand_index == 0 and not hand_done[0]:
			hand1_text += " (Active)"
		if hand_done[0]:
			hand1_text += " (Done)"
		hand1_text += ": "
		for card in player_hands[0]:
			hand1_text += card["value"] + card["suit"] + " "
		hand1_text += "(" + str(hand1_total) + ")"
		
		var hand2_text := "Hand 2"
		if active_hand_index == 1 and not hand_done[1]:
			hand2_text += " (Active)"
		if hand_done[1]:
			hand2_text += " (Done)"
		hand2_text += ": "
		for card in player_hands[1]:
			hand2_text += card["value"] + card["suit"] + " "
		hand2_text += "(" + str(hand2_total) + ")"
		
		player_label.text = hand1_text + " | " + hand2_text
		player_total = hand1_total  # For compatibility, but we'll use individual totals
	else:
		player_total = calculate_hand_total(player_hand)
		var player_text := "Player: "
		for card in player_hand:
			if typeof(card) == TYPE_DICTIONARY:
				player_text += card["value"] + card["suit"] + " "
			else:
				player_text += str(card.rank) + str(card.suit) + " "
		player_text += "(" + str(player_total) + ")"
		player_label.text = player_text
	
	var dealer_text := "Dealer: "
	if is_game_over:
		for card in dealer_hand:
			if typeof(card) == TYPE_DICTIONARY:
				dealer_text += card["value"] + card["suit"] + " "
			else:
				dealer_text += str(card.rank) + str(card.suit) + " "
		dealer_text += "(" + str(dealer_total) + ")"
	else:
		if dealer_hand.size() > 0:
			var first_card = dealer_hand[0]
			if typeof(first_card) == TYPE_DICTIONARY:
				dealer_text += first_card["value"] + first_card["suit"] + " ??"
			else:
				dealer_text += str(first_card.rank) + str(first_card.suit) + " ??"
	dealer_label.text = dealer_text

func show_final_cards():
	dealer_total = calculate_hand_total(dealer_hand)
	
	if is_split:
		var hand1_total = calculate_hand_total(player_hands[0])
		var hand2_total = calculate_hand_total(player_hands[1])
		
		var hand1_text := "Hand 1: "
		for card in player_hands[0]:
			hand1_text += card["value"] + card["suit"] + " "
		hand1_text += "(" + str(hand1_total) + ")"
		
		var hand2_text := "Hand 2: "
		for card in player_hands[1]:
			hand2_text += card["value"] + card["suit"] + " "
		hand2_text += "(" + str(hand2_total) + ")"
		
		player_label.text = hand1_text + " | " + hand2_text
		player_total = hand1_total  # For compatibility
	else:
		player_total = calculate_hand_total(player_hand)
		var player_text := "Player: "
		for card in player_hand:
			if typeof(card) == TYPE_DICTIONARY:
				player_text += card["value"] + card["suit"] + " "
			else:
				player_text += str(card.rank) + str(card.suit) + " "
		player_text += "(" + str(player_total) + ")"
		player_label.text = player_text
	
	var dealer_text := "Dealer: "
	for card in dealer_hand:
		if typeof(card) == TYPE_DICTIONARY:
			dealer_text += card["value"] + card["suit"] + " "
		else:
			dealer_text += str(card.rank) + str(card.suit) + " "
	dealer_text += "(" + str(dealer_total) + ")"
	dealer_label.text = dealer_text
	
	balance_label.text = "Balance: $" + str(betting.get_balance())
	if is_split:
		var total_bet = hand_bets[0] + hand_bets[1] if hand_bets.size() >= 2 else 0
		bet_label.text = "Bet: $" + str(total_bet) + " ($" + str(hand_bets[0]) + " + $" + str(hand_bets[1]) + ")"
	else:
		bet_label.text = "Bet: $" + str(betting.get_current_bet())

func _on_hit_button_pressed():
	if not game_started:
		return
	
	if is_split:
		# Handle hit for active split hand
		if active_hand_index < 0 or active_hand_index >= player_hands.size():
			return
		if hand_done[active_hand_index]:
			return
		
		print("=== PLAYER HITS (Hand " + str(active_hand_index + 1) + ") ===")
		var new_card = draw_card()
		player_hands[active_hand_index].append(new_card)
		var hand_total = calculate_hand_total(player_hands[active_hand_index])
		print("Hand " + str(active_hand_index + 1) + " draws: ", new_card["value"] + new_card["suit"])
		print("Hand " + str(active_hand_index + 1) + " total: ", hand_total)
		
		update_ui()
		render_cards()
		
		if hand_total > 21:
			print("*** HAND " + str(active_hand_index + 1) + " BUSTS! *** Total: ", hand_total)
			hand_done[active_hand_index] = true
			# Move to next hand or dealer turn
			_advance_split_hand()
		elif hand_total == 21:
			print("Hand " + str(active_hand_index + 1) + " has 21 - automatically standing")
			hand_done[active_hand_index] = true
			_advance_split_hand()
		else:
			update_special_buttons()
	else:
		print("=== PLAYER HITS ===")
		var new_card = draw_card()
		player_hand.append(new_card)
		player_total = calculate_hand_total(player_hand)
		print("Player draws: ", new_card["value"] + new_card["suit"])
		print("Player total: ", player_total)
		update_special_buttons()
		update_ui()
		render_cards()
		if player_total > 21:
			print("*** PLAYER BUSTS! *** Total: ", player_total)
			betting.forfeit_bet()
			is_game_over = true
			update_ui()
			render_cards()
			game_over("You bust! Dealer wins!")
		elif player_total == 21:
			print("Player has 21 - automatically standing")
			_on_stand_button_pressed()

func _on_stand_button_pressed():
	if not game_started:
		return
	
	if is_split:
		# Mark current hand as done and advance
		if active_hand_index >= 0 and active_hand_index < player_hands.size():
			var hand_total = calculate_hand_total(player_hands[active_hand_index])
			print("=== PLAYER STANDS (Hand " + str(active_hand_index + 1) + ") ===")
			print("Hand " + str(active_hand_index + 1) + " final total: ", hand_total)
			hand_done[active_hand_index] = true
			_advance_split_hand()
	else:
		print("=== PLAYER STANDS ===")
		print("Player final total: ", player_total)
		hit_button.disabled = true
		stand_button.disabled = true
		double_down_button.disabled = true
		split_button.disabled = true
		
		dealer_total = calculate_hand_total(dealer_hand)
		print("Dealer reveals hand: ", dealer_hand[0]["value"] + dealer_hand[0]["suit"], " and ", dealer_hand[1]["value"] + dealer_hand[1]["suit"])
		print("Dealer total: ", dealer_total)
		
		print("=== DEALER'S TURN ===")
		while dealer_total < 17:
			var dealer_card = draw_card()
			dealer_hand.append(dealer_card)
			dealer_total = calculate_hand_total(dealer_hand)
			print("Dealer draws: ", dealer_card["value"] + dealer_card["suit"], " - New total: ", dealer_total)
			update_ui()
			render_cards()
		
		if dealer_total > 21:
			print("Dealer BUSTS! Final total: ", dealer_total)
		else:
			print("Dealer final total: ", dealer_total)
		
		is_game_over = true
		update_ui()
		render_cards()
		determine_winner()

func _advance_split_hand():
	# Find next active hand
	var next_hand = -1
	for i in range(player_hands.size()):
		if not hand_done[i]:
			next_hand = i
			break
	
	if next_hand >= 0:
		# Switch to next hand
		active_hand_index = next_hand
		result_label.text = "Playing Hand " + str(active_hand_index + 1) + "..."
		update_ui()
		render_cards()
	else:
		# All hands done, start dealer turn
		print("=== ALL HANDS DONE - DEALER'S TURN ===")
		hit_button.disabled = true
		stand_button.disabled = true
		double_down_button.disabled = true
		split_button.disabled = true
		
		dealer_total = calculate_hand_total(dealer_hand)
		print("Dealer reveals hand: ", dealer_hand[0]["value"] + dealer_hand[0]["suit"], " and ", dealer_hand[1]["value"] + dealer_hand[1]["suit"])
		print("Dealer total: ", dealer_total)
		
		print("=== DEALER'S TURN ===")
		while dealer_total < 17:
			var dealer_card = draw_card()
			dealer_hand.append(dealer_card)
			dealer_total = calculate_hand_total(dealer_hand)
			print("Dealer draws: ", dealer_card["value"] + dealer_card["suit"], " - New total: ", dealer_total)
			update_ui()
			render_cards()
		
		if dealer_total > 21:
			print("Dealer BUSTS! Final total: ", dealer_total)
		else:
			print("Dealer final total: ", dealer_total)
		
		is_game_over = true
		update_ui()
		render_cards()
		determine_winner()

func determine_winner():
	dealer_total = calculate_hand_total(dealer_hand)
	print("=== DETERMINING WINNER ===")
	print("Dealer: ", dealer_total)
	
	if is_split:
		# Handle split hands - determine winner for each hand separately
		var results = []
		var total_winnings = 0
		
		for i in range(player_hands.size()):
			var hand_total = calculate_hand_total(player_hands[i])
			var hand_bet = hand_bets[i]
			print("Hand " + str(i + 1) + ": ", hand_total, " | Bet: $", hand_bet)
			
			var hand_result = ""
			var hand_winnings = 0
			
			if hand_total > 21:
				hand_result = "Hand " + str(i + 1) + ": Bust (Lost $%d)" % hand_bet
				hand_winnings = 0
			elif dealer_total > 21:
				hand_result = "Hand " + str(i + 1) + ": Dealer busts (Won $%d)" % (hand_bet * 2)
				hand_winnings = hand_bet * 2
			elif hand_total > dealer_total:
				hand_result = "Hand " + str(i + 1) + ": Win (Won $%d)" % (hand_bet * 2)
				hand_winnings = hand_bet * 2
			elif hand_total < dealer_total:
				hand_result = "Hand " + str(i + 1) + ": Lost $%d" % hand_bet
				hand_winnings = 0
			else:
				hand_result = "Hand " + str(i + 1) + ": Push (Tied)"
				hand_winnings = hand_bet
			
			results.append(hand_result)
			total_winnings += hand_winnings
			print(hand_result)
		
		# Apply winnings to balance
		# Both bets were already deducted when split happened
		# Now we add back winnings for each hand
		var total_bet = hand_bets[0] + hand_bets[1]
		var current_balance = betting.get_balance()
		# Add winnings (winnings already include the bet return for wins)
		betting.player_balance = current_balance + total_winnings
		betting.current_bet = 0
		betting.balance_changed.emit(betting.player_balance)
		betting.save_balance()
		
		var final_message = results[0] + " | " + results[1]
		if total_winnings > total_bet:
			final_message += " | Net: +$" + str(total_winnings - total_bet)
		elif total_winnings < total_bet:
			final_message += " | Net: -$" + str(total_bet - total_winnings)
		else:
			final_message += " | Net: $0"
		
		game_over(final_message)
	else:
		player_total = calculate_hand_total(player_hand)
		print("Player: ", player_total, " | Dealer: ", dealer_total)

		if player_total > 21 and dealer_total > 21:
			betting.forfeit_bet()
			game_over("Both bust! Dealer wins!")
		elif player_total > 21:
			betting.forfeit_bet()
			game_over("You bust! Dealer wins!")
		elif dealer_total > 21:
			betting.payout(2.0)
			game_over("Dealer busts! You win!")
		elif player_total > dealer_total:
			betting.payout(2.0)
			game_over("You win!")
		elif player_total < dealer_total:
			betting.forfeit_bet()
			game_over("Dealer wins!")
		else:
			betting.payout(1.0)
			game_over("Push! It's a tie!")

func game_over(message):
	print("=== GAME OVER ===")
	print("Result: ", message)
	print("Final balance: $", betting.get_balance())
	result_label.text = message
	hit_button.disabled = true
	stand_button.disabled = true
	double_down_button.disabled = true
	split_button.disabled = true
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
		if betting.get_balance() > 0:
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
	# Reset split state
	is_split = false
	player_hands.clear()
	active_hand_index = 0
	hand_done.clear()
	hand_bets.clear()
	if deck_node and deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")
	print("Cards discarded after round")

func start_new_round():
	initialize_game()

func _on_restart_pressed():
	betting.reset_balance()
	discard_all_cards()
	start_new_round()
	
func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")

# --- Betting system signal handlers ---
func _on_balance_changed(new_balance):
	balance_label.text = "Balance: $" + str(new_balance)

func _on_bet_placed(amount):
	bet_label.text = "Bet: $" + str(betting.get_current_bet())

func _on_bet_cleared():
	bet_label.text = "Bet: $0"
