# Game.gd (attach to Main Node)
extends Node2D

@onready var deck = $Deck if has_node("Deck") else null
@onready var player_hand = $PlayerHand if has_node("PlayerHand") else null
@onready var dealer_hand = $DealerHand if has_node("DealerHand") else null

func _ready():
	print("Game scene loaded with background only")


func update_ui():
	# Example: update UI labels (replace with your actual label paths)
	$UI/PlayerTotalLabel.text = str(player_hand.total)
	$UI/DealerTotalLabel.text = str(dealer_hand.total)


func start_game():
	deck.new_deck()
	deck.shuffle_deck()
	player_hand.cards.clear()
	dealer_hand.cards.clear()
	
	player_hand.add_card(deck.draw_card())
	dealer_hand.add_card(deck.draw_card())
	player_hand.add_card(deck.draw_card())
	dealer_hand.add_card(deck.draw_card())
	
	update_ui()

func player_hit():
	player_hand.add_card(deck.draw_card())
	if player_hand.total > 21:
		game_over("Dealer wins!")
	update_ui()

func player_stand():
	while dealer_hand.total < 17:
		dealer_hand.add_card(deck.draw_card())
	determine_winner()
	update_ui()

func determine_winner():
	if dealer_hand.total > 21 or player_hand.total > dealer_hand.total:
		game_over("Player wins!")
	elif player_hand.total < dealer_hand.total:
		game_over("Dealer wins!")
	else:
		game_over("Tie!")

func game_over(result):
	print(result)
	# Show result in UI
