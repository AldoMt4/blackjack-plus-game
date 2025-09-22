# Card.gd
class_name Card

var suit : String
var rank : String
var value : int

func _init(_suit: String, _rank: String, _value: int):
	suit = _suit
	rank = _rank
	value = _value
