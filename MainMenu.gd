extends Control
@onready var main_buttons: VBoxContainer = $"Main buttons"
@onready var options: Panel = $Options
@onready var options_stuff: VBoxContainer = $Options/optionsStuff

func _ready():
	main_buttons.visible = true
	options.visible = false
	options_stuff.visible = false

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://gamemodes.tscn")

func _on_options_pressed() -> void:
	main_buttons.visible = false
	options.visible = true
	options_stuff.visible = true

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_back_options_pressed() -> void:
	main_buttons.visible = true
	options.visible = false
	options_stuff.visible = false
