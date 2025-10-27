# Deck.gd
# Deck.gd
extends Node2D

# --- Typed constants so index lookups have known types ---
const SUITS: PackedStringArray = ["H", "D", "C", "S"]           # Hearts, Diamonds, Clubs, Spades
const RANKS: PackedStringArray = ["A","2","3","4","5","6","7","8","9","10","J","Q","K"]

# Optional: type your array for nicer editor hints
var cards: Array[Dictionary] = []
var draw_index: int = 0

@onready var CardScene: PackedScene = preload("res://Card.tscn")



func _ready() -> void:
	new_deck()
	shuffle_deck()
	# demo deal
	deal_hand(Vector2(120, 240), 2, 40)
	deal_hand(Vector2(120, 360), 2, 40)

func new_deck() -> void:
	cards.clear()
	for s_i in SUITS.size():
		var suit_code: String = SUITS[s_i]
		for r_i in RANKS.size():
			var rank_code: String = RANKS[r_i]
			var value: int = _rank_value(rank_code)
			var frame_index: int = s_i * 13 + r_i
			cards.append({
				"suit": suit_code,
				"rank": rank_code,
				"value": value,
				"frame": frame_index
			})
	draw_index = 0

func shuffle_deck() -> void:
	cards.shuffle()
	draw_index = 0

func deal_hand(start_pos: Vector2, count: int, spacing: float = 28.0) -> void:
	for i in count:
		if draw_index >= cards.size():
			return
		var card_data: Dictionary = cards[draw_index]
		draw_index += 1
		_spawn_card(card_data, start_pos + Vector2(i * spacing, 0))

func _spawn_card(card_data: Dictionary, pos: Vector2) -> void:
	var card: Node2D = CardScene.instantiate()
	add_child(card)
	card.position = pos
	# pass metadata to Card node (optional but handy)
	card.set("suit", card_data["suit"])
	card.set("rank", card_data["rank"])
	card.set("value", card_data["value"])
	var anim := card.get_node("AnimatedSprite2D") as AnimatedSprite2D
	anim.animation = "default"
	anim.frame = int(card_data["frame"])

func _rank_value(rank_code: String) -> int:
	match rank_code:
		"A": return 11
		"K","Q","J","10": return 10
		"9": return 9
		"8": return 8
		"7": return 7
		"6": return 6
		"5": return 5
		"4": return 4
		"3": return 3
		"2": return 2
		_  : return 0
		
		
func spawn_frame(frame_index: int, pos: Vector2) -> Node2D:
	var card: Node2D = CardScene.instantiate()
	add_child(card)
	card.position = pos
	var anim := card.get_node("AnimatedSprite2D") as AnimatedSprite2D
	anim.animation = "default"
	anim.frame = frame_index
	return card
func suit_symbol_to_code(sym: String) -> String:
	match sym:
		"♥": return "H"
		"♦": return "D"
		"♣": return "C"
		"♠": return "S"
		_:   return sym  # already "H/D/C/S" or something else

func frame_from_symbol_card(c: Dictionary) -> int:
	var s_code := suit_symbol_to_code(String(c["suit"]))   # e.g. "♥" -> "H"
	var r_code := String(c["value"])                       # e.g. "A","10","J"
	var si := SUITS.find(s_code)
	var ri := RANKS.find(r_code)
	if si == -1 or ri == -1:
		push_error("Bad card mapping: %s" % [c])
		return 0
	return si * 13 + ri

func show_hand_from_game(hand: Array, start_pos: Vector2, spacing: float = 40.0, face_down_indices: Array = []) -> void:
	for i in range(hand.size()):
		var frame: int
		if i in face_down_indices:
			frame = 52  # Card back (last frame in sprite sheet)
		else:
			frame = frame_from_symbol_card(hand[i])
		spawn_frame(frame, start_pos + Vector2(i * spacing, 0))
		
func clear_cards() -> void:
	for c in get_children():
		c.queue_free()
