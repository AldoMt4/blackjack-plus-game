extends Node2D

# Game logic variables
var deck = []
var player_hand = []
var dealer_hand = []
var player_total = 0
var dealer_total = 0

# UI references
@onready var player_label = $GameScene/HandTotal
@onready var dealer_label = $GameScene/DealerTotal
@onready var result_label = $GameScene/ResultLabel
@onready var hit_button = $GameScene/Hit
@onready var stand_button = $GameScene/Stand
@onready var menu_button = $GameScene/Menu

func _ready():
	# Connect buttons
	hit_button.pressed.connect(_on_hit_button_pressed)
	stand_button.pressed.connect(_on_stand_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	
	start_game()

func start_game():
	deck = create_deck()
	player_hand.clear()
	dealer_hand.clear()
	player_total = 0
	dealer_total = 0
	
	shuffle_deck()
	player_hand.append(draw_card())
	dealer_hand.append(draw_card())
	player_hand.append(draw_card())
	dealer_hand.append(draw_card())
	
	hit_button.disabled = false
	stand_button.disabled = false
	result_label.text = "Your turn - Hit or Stand?"
	update_ui()
# not using deck/class.gd, saving that for when we start
# using actual cards, link pictures to cards, add methods
#(isace()) and such
#wanted quick text only protoype
#Good for testing logic
func create_deck():
	var suits = ["♥", "♦", "♣", "♠"]
	var values = ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
	var new_deck = []
	for suit in suits:
		for value in values:
			new_deck.append({"suit": suit, "value": value})
	return new_deck

func shuffle_deck():
	deck.shuffle()

func draw_card():
	if deck.is_empty():
		return {"suit": "♠", "value": "A"}
	return deck.pop_back()

func calculate_hand_total(hand):
	var total = 0
	var aces = 0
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
	player_total = calculate_hand_total(player_hand)
	dealer_total = calculate_hand_total(dealer_hand)
	
	var player_text = "Player: "
	for card in player_hand:
		player_text += card["value"] + card["suit"] + " "
	player_text += "(" + str(player_total) + ")"
	player_label.text = player_text
	
	var dealer_text = "Dealer: "
	if result_label.text.begins_with("Your turn"):
		dealer_text += dealer_hand[0]["value"] + dealer_hand[0]["suit"] + " ??"
	else:
		for card in dealer_hand:
			dealer_text += card["value"] + card["suit"] + " "
		dealer_text += "(" + str(dealer_total) + ")"
	dealer_label.text = dealer_text

func _on_hit_button_pressed():
	player_hand.append(draw_card())
	update_ui()
	if player_total > 21:
		game_over("You bust! Dealer wins!")
	elif player_total == 21:
		_on_stand_button_pressed()

func _on_stand_button_pressed():
	hit_button.disabled = true
	stand_button.disabled = true
	while dealer_total < 17:
		dealer_hand.append(draw_card())
		update_ui()
	determine_winner()

func determine_winner():
	if dealer_total > 21:
		game_over("Dealer busts! You win!")
	elif player_total > dealer_total:
		game_over("You win!")
	elif player_total < dealer_total:
		game_over("Dealer wins!")
	else:
		game_over("Push! It's a tie!")

func game_over(message):
	result_label.text = message
	update_ui()

func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://MainMenu.tscn")
