# game_over.gd
extends Control

func _ready() -> void:
	await get_tree().create_timer(5.0).timeout
	$CenterContainer/Menu/PlayButton.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/menu.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
