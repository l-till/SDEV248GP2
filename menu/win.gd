# win.gd
extends Control

#
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	$CenterContainer/Menu/MenuButton.grab_focus()

#
func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main/main.tscn")

#
func _on_exit_button_pressed() -> void:
	get_tree().quit()
