# intro.gd
extends Control

#
var can_continue = false

#
func _ready():
	await get_tree().create_timer(0.5).timeout
	can_continue = true

#
func _input(event):
	if can_continue and event.is_action_pressed("ui_accept") and not event.is_echo():
		can_continue = false
		get_tree().change_scene_to_file("res://levels/1a.tscn")
