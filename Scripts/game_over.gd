extends Control

# Kör igen, tillfälligt finns endast 1 level så en mer universal funktion kommer senare.
func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/level1.tscn")

# Huvudmeny
func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
