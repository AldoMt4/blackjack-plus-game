#gamemodes.gd(*)
extends Control


func _on_exit_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func _on_bplus_pressed() -> void:
	get_tree().change_scene_to_file("res://Plus.tscn")

func _on_blackjack_pressed() -> void:
	get_tree().change_scene_to_file("res://Game.tscn")

func _on_quests_pressed() -> void:
	get_tree().change_scene_to_file("res://quests.tscn")

func _on_store_pressed() -> void:
	get_tree().change_scene_to_file("res://store.tscn")
