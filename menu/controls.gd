# controls.gd
extends Control

func _ready() -> void:
	$CenterContainer/Menu/ReturnButton.grab_focus()


func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/menu.tscn")
