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
		deck_node.call("show_hand_from_game", player_hand, Vector2(260, 480), 60.0)  # player row
		# Hide dealer's second card (index 1) if game is not over
		var face_down: Array = [] if is_game_over else [1]
		deck_node.call("show_hand_from_game", dealer_hand, Vector2(260, 240), 60.0, face_down)  # dealer row

func update_special_buttons():
	if game_started and player_hand.size() == 2:
		double_down_button.disabled = false
		split_button.disabled = player_hand[0]["value"] != player_hand[1]["value"]
	else:
		double_down_button.disabled = true
		split_button.disabled = true

func _on_double_down_pressed():
	if betting.get_current_bet() > 0 and player_hand.size() == 2 and game_started:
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
	if betting.get_current_bet() > 0 and player_hand.size() == 2 and game_started:
		if player_hand[0]["value"] == player_hand[1]["value"]:
			var original_bet = betting.get_current_bet()
			if betting.place_bet(original_bet):
				result_label.text = "Split not fully implemented yet!"
				update_ui()
			else:
				result_label.text = "Not enough balance to split!"
		else:
			result_label.text = "Can only split pairs!"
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
	bet_label.text = "Bet: $" + str(bet)
	player_total = calculate_hand_total(player_hand)
	dealer_total = calculate_hand_total(dealer_hand)

	if not game_started or bet == 0:
		player_label.text = "Player: ??"
		dealer_label.text = "Dealer: ??"
		return
	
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
	player_total = calculate_hand_total(player_hand)
	dealer_total = calculate_hand_total(dealer_hand)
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
	bet_label.text = "Bet: $" + str(betting.get_current_bet())

func _on_hit_button_pressed():
	if not game_started:
		return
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

func determine_winner():
	player_total = calculate_hand_total(player_hand)
	dealer_total = calculate_hand_total(dealer_hand)
	print("=== DETERMINING WINNER ===")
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
	if deck_node and deck_node.has_method("clear_cards"):
		deck_node.call("clear_cards")
	print("Cards discarded after round")

func start_new_round():
	initialize_game()

func _on_restart_pressed():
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
