# hud.gd
extends MarginContainer

#
@onready var life_label = $HBoxContainer/LifeCounter/LifeLabel

#
func _ready():
	GameState.lives_changed.connect(update_lives)
	update_lives(GameState.lives)

#
func update_lives(value):
	life_label.text = "X" + str(value)

#
func update_score(value):
	$HBoxContainer/Score.text = str(value)
