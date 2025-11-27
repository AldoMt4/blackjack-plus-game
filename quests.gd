extends Control

# UI References
@onready var quest_list: VBoxContainer = $QuestList/ScrollContainer/QuestListContainer
@onready var quest_details: Panel = $QuestDetails
@onready var quest_details_container: VBoxContainer = $QuestDetails/DetailsContainer
@onready var quest_title_label: Label = $QuestDetails/DetailsContainer/TitleLabel
@onready var quest_desc_label: Label = $QuestDetails/DetailsContainer/DescriptionLabel
@onready var quest_reward_label: Label = $QuestDetails/DetailsContainer/RewardLabel
@onready var quest_progress_label: Label = $QuestDetails/DetailsContainer/ProgressLabel
@onready var start_quest_button: Button = $QuestDetails/DetailsContainer/StartButton
@onready var back_button: Button = $BackButton

# Quest management
var selected_quest = null

func _ready():
	_setup_ui()
	_update_quest_list()
	
	# Connect betting system to quest manager
	if QuestManager and has_node("/root/Game/Betting"):
		QuestManager.betting_system = get_node("/root/Game/Betting")
	elif QuestManager:
		# Try to find betting system from saved scene
		var betting_path = "res://betting.gd"
		QuestManager.betting_system = null  # Will be set when game loads


func _setup_ui():
	quest_details.visible = false
	if start_quest_button:
		start_quest_button.pressed.connect(_on_start_quest_pressed)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)

func _update_quest_list():
	# Clear existing quest items
	for child in quest_list.get_children():
		child.queue_free()
	
	# Create quest items from QuestManager
	if QuestManager:
		for quest in QuestManager.all_quests:
			var quest_item = _create_quest_item(quest)
			quest_list.add_child(quest_item)

func _create_quest_item(quest) -> Control:
	# Create a button that contains the entire quest item
	var quest_button = Button.new()
	quest_button.custom_minimum_size = Vector2(0, 80)
	quest_button.text = ""  # Hide default button text
	quest_button.flat = true  # Make button flat (no default styling)
	quest_button.pressed.connect(func(): _on_quest_selected(quest))
	
	# Add semi-transparent backdrop with hover effect
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0, 0, 0, 0.6)
	normal_style.corner_radius_top_left = 5
	normal_style.corner_radius_top_right = 5
	normal_style.corner_radius_bottom_right = 5
	normal_style.corner_radius_bottom_left = 5
	
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color(0.2, 0.2, 0.2, 0.7)
	hover_style.corner_radius_top_left = 5
	hover_style.corner_radius_top_right = 5
	hover_style.corner_radius_bottom_right = 5
	hover_style.corner_radius_bottom_left = 5
	
	var pressed_style = StyleBoxFlat.new()
	pressed_style.bg_color = Color(0.3, 0.3, 0.3, 0.8)
	pressed_style.corner_radius_top_left = 5
	pressed_style.corner_radius_top_right = 5
	pressed_style.corner_radius_bottom_right = 5
	pressed_style.corner_radius_bottom_left = 5
	
	quest_button.add_theme_stylebox_override("normal", normal_style)
	quest_button.add_theme_stylebox_override("hover", hover_style)
	quest_button.add_theme_stylebox_override("pressed", pressed_style)
	
	# Create container for quest content with padding
	var container = HBoxContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.add_theme_constant_override("separation", 10)
	# Add padding using MarginContainer
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_left", 10)
	margin_container.add_theme_constant_override("margin_right", 10)
	margin_container.add_theme_constant_override("margin_top", 5)
	margin_container.add_theme_constant_override("margin_bottom", 5)
	margin_container.add_child(container)
	quest_button.add_child(margin_container)
	
	# Quest info
	var info_container = VBoxContainer.new()
	info_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var title_label = Label.new()
	title_label.text = quest.title
	title_label.add_theme_font_size_override("font_size", 18)
	title_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	title_label.add_theme_constant_override("outline_size", 4)
	info_container.add_child(title_label)
	
	var desc_label = Label.new()
	desc_label.text = quest.description
	desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	desc_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	desc_label.add_theme_constant_override("outline_size", 3)
	info_container.add_child(desc_label)
	
	container.add_child(info_container)
	
	# Reward label
	var reward_label = Label.new()
	reward_label.text = "$" + str(quest.reward)
	reward_label.add_theme_font_size_override("font_size", 20)
	reward_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.2))
	reward_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	reward_label.add_theme_constant_override("outline_size", 4)
	container.add_child(reward_label)
	
	# Status label
	var status_label = Label.new()
	if quest.completed:
		status_label.text = "COMPLETED"
		status_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.2))
	elif QuestManager and quest == QuestManager.active_quest:
		status_label.text = "ACTIVE"
		status_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	else:
		status_label.text = quest.get_progress_text()
	status_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	status_label.add_theme_constant_override("outline_size", 4)
	container.add_child(status_label)
	
	return quest_button

func _on_quest_selected(quest):
	selected_quest = quest
	quest_details.visible = true
	quest_title_label.text = quest.title
	quest_desc_label.text = quest.description
	quest_reward_label.text = "Reward: $" + str(quest.reward)
	
	if quest.completed:
		quest_progress_label.text = "Status: COMPLETED"
		start_quest_button.disabled = true
		start_quest_button.text = "Already Completed"
	elif quest == QuestManager.active_quest:
		quest_progress_label.text = "Status: ACTIVE - " + quest.get_progress_text()
		start_quest_button.disabled = true
		start_quest_button.text = "Quest Active"
	else:
		quest_progress_label.text = "Progress: " + quest.get_progress_text()
		start_quest_button.disabled = false
		start_quest_button.text = "Start Quest"

func _on_start_quest_pressed():
	if selected_quest and not selected_quest.completed and selected_quest != QuestManager.active_quest:
		QuestManager.set_active_quest(selected_quest)
		_update_quest_list()
		_on_quest_selected(selected_quest)
		print("Started quest: ", selected_quest.title)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://gamemodes.tscn")
