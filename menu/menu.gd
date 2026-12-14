# menu.gd
extends Control


func _ready() -> void:
	$CenterContainer/Menu/PlayButton.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/intro.tscn")


func _on_controls_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/controls.tscn")


func _on_exit_button_pressed() -> void:
	get_tree().quit()
