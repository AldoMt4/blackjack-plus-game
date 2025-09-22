# Deck.gd
extends Node

var suits = ["Hearts", "Diamonds", "Clubs", "Spades"]
var ranks = {
	"2":2, "3":3, "4":4, "5":5, "6":6, "7":7, "8":8, "9":9, "10":10,
	"J":10, "Q":10, "K":10, "A":11
}

var cards = []

func _ready():
	new_deck()
	shuffle_deck()

func new_deck():
	cards.clear()
	for suit in suits:
		for rank in ranks.keys():
			cards.append(Card.new(suit, rank, ranks[rank]))

func shuffle_deck():
	cards.shuffle()

func draw_card():
	if cards.size() > 0:
		return cards.pop_back()
	return null
