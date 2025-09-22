# Hand.gd
extends Node

var cards = []
var total = 0

func add_card(card):
	cards.append(card)
	calculate_total()

func calculate_total():
	total = 0
	var ace_count = 0
	for c in cards:
		total += c.value
		if c.rank == "A":
			ace_count += 1
	# Adjust for Aces
	while total > 21 and ace_count > 0:
		total -= 10
		ace_count -= 1
