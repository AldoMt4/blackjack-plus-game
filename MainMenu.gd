extends Control


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Game.tscn")

func _on_options_pressed() -> void:
	print("options pressed")


func _on_exit_pressed() -> void:
	get_tree().quit()
