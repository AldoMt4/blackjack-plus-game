# Card.gd
class_name Card
extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var suit: String
var rank: String
var value: int

func _init(_suit: String, _rank: String, _value: int):
	suit = _suit
	rank = _rank
	value = _value

func _ready():
	sprite.animation = "default"
	sprite.frame = 0  # start with first frame for now
