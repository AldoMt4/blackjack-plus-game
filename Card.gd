# Card.gd
class_name Card
extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# Must match the row/column order of your SpriteFrames (top->bottom suits, left->right ranks)
const SUITS: PackedStringArray = ["H", "D", "C", "S"]
const RANKS: PackedStringArray = ["A","2","3","4","5","6","7","8","9","10","J","Q","K"]

var suit: String = ""
var rank: String = ""
var value: int = 0
var _pending_has_data := false

# Optional constructor: store data only (do NOT touch nodes here)
func _init(_suit: String = "", _rank: String = "", _value: int = 0) -> void:
	if _suit != "" and _rank != "":
		suit = _suit
		rank = _rank
		value = _value
		_pending_has_data = true

# Called by Deck.gd after instantiation
func apply_data(card_data: Dictionary) -> void:
	suit = String(card_data.get("suit", ""))
	rank = String(card_data.get("rank", ""))
	value = int(card_data.get("value", 0))
	var frame_index := int(card_data.get("frame", _compute_frame(suit, rank)))
	_show_frame(frame_index)

func _ready() -> void:
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation("default"):
		sprite.animation = "default"
	# If constructed via Card.new(...)
	if _pending_has_data and suit != "" and rank != "":
		_show_frame(_compute_frame(suit, rank))
		_pending_has_data = false

# Convenience if you want to set codes later
func set_from_codes(_suit: String, _rank: String, _value: int = 0) -> void:
	suit = _suit
	rank = _rank
	value = _value
	_show_frame(_compute_frame(suit, rank))

# ---- helpers ----
func _compute_frame(_suit: String, _rank: String) -> int:
	var s := SUITS.find(_suit)
	var r := RANKS.find(_rank)
	if s == -1 or r == -1:
		push_error("Invalid card codes suit=%s rank=%s" % [_suit, _rank])
		return 0
	return s * 13 + r  # row-major: 13 columns per suit row

func _show_frame(frame_index: int) -> void:
	if not sprite:
		return
	if sprite.sprite_frames and sprite.sprite_frames.has_animation("default"):
		sprite.animation = "default"
	sprite.frame = frame_index
