# Deck.gd
extends Node2D

const SUITS: PackedStringArray = ["H", "D", "C", "S"]
const RANKS: PackedStringArray = ["A","2","3","4","5","6","7","8","9","10","J","Q","K"]

@onready var CardScene: PackedScene = preload("res://Card.tscn")

func spawn_frame(frame_index: int, pos: Vector2) -> Node2D:
	var card: Node2D = CardScene.instantiate()
	add_child(card)
	card.position = pos
	var anim := card.get_node("AnimatedSprite2D") as AnimatedSprite2D
	anim.animation = "default"
	anim.frame = frame_index
	return card

func frame_from_symbol_card(c: Dictionary) -> int:
	var suit_map = {"♥": "H", "♦": "D", "♣": "C", "♠": "S"}
	var s_code = suit_map.get(c["suit"], c["suit"])
	var r_code = String(c["value"])
	var si = SUITS.find(s_code)
	var ri = RANKS.find(r_code)
	if si == -1 or ri == -1:
		push_error("Bad card mapping: %s" % [c])
		return 0
	return si * 13 + ri

func show_hand_from_game(hand: Array, start_pos: Vector2, spacing: float = 40.0, face_down_indices: Array = []) -> void:
	for i in range(hand.size()):
		var frame = 52 if i in face_down_indices else frame_from_symbol_card(hand[i])
		spawn_frame(frame, start_pos + Vector2(i * spacing, 0))

func clear_cards() -> void:
	for c in get_children():
		c.queue_free()
