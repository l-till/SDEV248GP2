# win.gd
extends Control

#
func _ready() -> void:
	$CenterContainer/Menu/MenuButton.grab_focus()

#
func _on_menu_button_pressed() -> void:
	GameState.restart()

#
func _on_exit_button_pressed() -> void:
	get_tree().quit()
