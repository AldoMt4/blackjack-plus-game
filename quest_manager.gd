extends Node

# Quest data structure
class Quest:
	var id: String
	var title: String
	var description: String
	var reward: int
	var quest_type: String  # "win_streak", "total_wins", "blackjack", "perfect_hand", "comeback"
	var target_value: int
	var current_progress: int = 0
	var completed: bool = false
	
	func _init(p_id: String, p_title: String, p_desc: String, p_reward: int, p_type: String, p_target: int):
		id = p_id
		title = p_title
		description = p_desc
		reward = p_reward
		quest_type = p_type
		target_value = p_target
		current_progress = 0
		completed = false
	
	func get_progress_text() -> String:
		return str(current_progress) + " / " + str(target_value)
	
	func get_progress_percent() -> float:
		if target_value == 0:
			return 1.0
		return min(float(current_progress) / float(target_value), 1.0)

# Quest management
var all_quests: Array[Quest] = []
var active_quest: Quest = null

# Game state tracking
var win_streak: int = 0
var total_wins: int = 0
var total_blackjacks: int = 0
var min_balance_reached: bool = false

# Reference to betting system
var betting_system: Node = null

func _ready():
	_initialize_quests()
	_load_quest_progress()
	_load_game_stats()

func _initialize_quests():
	# Win Streak Quests
	all_quests.append(Quest.new(
		"win_streak_3",
		"Hot Streak",
		"Win 3 games in a row",
		150,
		"win_streak",
		3
	))
	
	all_quests.append(Quest.new(
		"win_streak_5",
		"On Fire!",
		"Win 5 games in a row",
		300,
		"win_streak",
		5
	))
	
	# Total Wins Quests
	all_quests.append(Quest.new(
		"total_wins_10",
		"Rising Star",
		"Win 10 total games",
		200,
		"total_wins",
		10
	))
	
	all_quests.append(Quest.new(
		"total_wins_25",
		"Veteran Player",
		"Win 25 total games",
		500,
		"total_wins",
		25
	))
	
	# Blackjack Quests
	all_quests.append(Quest.new(
		"blackjack_1",
		"Lucky 21",
		"Get a natural blackjack (21 with first 2 cards)",
		250,
		"blackjack",
		1
	))
	
	all_quests.append(Quest.new(
		"blackjack_3",
		"Blackjack Master",
		"Get 3 natural blackjacks",
		750,
		"blackjack",
		3
	))
	
	# Perfect Hand Quest
	all_quests.append(Quest.new(
		"perfect_hand",
		"Perfect Hand",
		"Win a game with exactly 21 (not a natural blackjack)",
		200,
		"perfect_hand",
		1
	))
	
	# Comeback Quest
	all_quests.append(Quest.new(
		"comeback",
		"Comeback Kid",
		"Win a game after being down to less than $100",
		400,
		"comeback",
		1
	))
	
	# High Roller Quest
	all_quests.append(Quest.new(
		"high_roller",
		"High Roller",
		"Win a game with a bet of $25 or more",
		300,
		"high_roller",
		1
	))

func set_active_quest(quest: Quest):
	if quest and not quest.completed:
		active_quest = quest
		_save_quest_progress()

func update_quest_progress(quest_type: String, value: int = 1):
	if not active_quest:
		return
	
	if active_quest.quest_type == quest_type:
		active_quest.current_progress += value
		
		if active_quest.current_progress >= active_quest.target_value:
			_complete_quest(active_quest)
		else:
			_save_quest_progress()

func _complete_quest(quest: Quest):
	quest.completed = true
	quest.current_progress = quest.target_value
	
	# Add reward to balance
	if betting_system and betting_system.has_method("add_money"):
		betting_system.add_money(quest.reward)
	
	active_quest = null
	_save_quest_progress()
	print("Quest completed: ", quest.title, " - Reward: $", quest.reward)

# Game event handlers
func on_game_won(player_hand: Array, bet_amount: int, player_balance: int):
	total_wins += 1
	win_streak += 1
	
	# Check for comeback quest
	if player_balance < 100:
		min_balance_reached = true
	
	# Update quests
	update_quest_progress("total_wins", 1)
	update_quest_progress("win_streak", 1)
	
	# Check high roller quest
	if bet_amount >= 25:
		update_quest_progress("high_roller", 1)
	
	# Check comeback quest
	if min_balance_reached and player_balance >= 100:
		update_quest_progress("comeback", 1)
	
	_save_game_stats()

func on_game_lost():
	win_streak = 0
	_save_game_stats()

func on_blackjack(player_hand: Array):
	total_blackjacks += 1
	update_quest_progress("blackjack", 1)
	_save_game_stats()

func on_perfect_hand(player_hand: Array, player_total: int):
	if player_total == 21 and player_hand.size() > 2:
		update_quest_progress("perfect_hand", 1)

func on_balance_check(balance: int):
	if balance < 100:
		min_balance_reached = true

# Save/Load quest progress
func _save_quest_progress():
	var config = ConfigFile.new()
	for quest in all_quests:
		config.set_value("quests", quest.id + "_progress", quest.current_progress)
		config.set_value("quests", quest.id + "_completed", quest.completed)
		if quest == active_quest:
			config.set_value("quests", "active_quest_id", quest.id)
	var error = config.save("user://quests.save")
	if error != OK:
		print("Error saving quest progress: ", error)

func _load_quest_progress():
	var config = ConfigFile.new()
	var error = config.load("user://quests.save")
	if error == OK:
		for quest in all_quests:
			if config.has_section_key("quests", quest.id + "_progress"):
				quest.current_progress = config.get_value("quests", quest.id + "_progress", 0)
			if config.has_section_key("quests", quest.id + "_completed"):
				quest.completed = config.get_value("quests", quest.id + "_completed", false)
		
		if config.has_section_key("quests", "active_quest_id"):
			var active_id = config.get_value("quests", "active_quest_id", "")
			for quest in all_quests:
				if quest.id == active_id:
					active_quest = quest
					break

func _save_game_stats():
	var config = ConfigFile.new()
	config.set_value("stats", "win_streak", win_streak)
	config.set_value("stats", "total_wins", total_wins)
	config.set_value("stats", "total_blackjacks", total_blackjacks)
	config.set_value("stats", "min_balance_reached", min_balance_reached)
	var error = config.save("user://game_stats.save")
	if error != OK:
		print("Error saving game stats: ", error)

func _load_game_stats():
	var config = ConfigFile.new()
	var error = config.load("user://game_stats.save")
	if error == OK:
		win_streak = config.get_value("stats", "win_streak", 0)
		total_wins = config.get_value("stats", "total_wins", 0)
		total_blackjacks = config.get_value("stats", "total_blackjacks", 0)
		min_balance_reached = config.get_value("stats", "min_balance_reached", false)

# Reset all quests to uncompleted state
func reset_all_quests():
	for quest in all_quests:
		quest.current_progress = 0
		quest.completed = false
	active_quest = null
	
	# Reset game stats
	win_streak = 0
	total_wins = 0
	total_blackjacks = 0
	min_balance_reached = false
	
	# Save the reset state
	_save_quest_progress()
	_save_game_stats()
	
	# Delete save files to ensure clean reset
	var dir = DirAccess.open("user://")
	if dir:
		if dir.file_exists("quests.save"):
			dir.remove("quests.save")
		if dir.file_exists("game_stats.save"):
			dir.remove("game_stats.save")
	
	print("All quests have been reset to uncompleted state")

