# level_base.gd
extends Node2D

#
signal score_changed

#
var score = 0: set = set_score



#
func _ready():
	if GameState.spawn_door_tag != null:
		_on_level_spawn(GameState.spawn_door_tag)
#	GameState.lives_changed.connect($CanvasLayer/HUD.update_lives)

#	score_changed.connect($CanvasLayer/HUD.update_score)



#
func _on_level_spawn(destination_tag: String):
	var door_path = "Doors/Door_" + destination_tag
	var door = get_node_or_null(door_path) as Door
	
	if door == null:
		print("Could not find spawn door: ", door_path)
		return
	
	GameState.trigger_player_spawn(
	door.spawn.global_position,
	door.spawn_direction
	)
	
	GameState.spawn_door_tag = null


#
func set_score(value):
	score = value
	score_changed.emit(score)


# lose life on death
func _on_player_died():
	GameState.lose_life()


# kill zone for pits
func _on_kill_zone_body_entered(body):
	if body.is_in_group("player"):
		body.die()


func _on_goal_body_entered(body) -> void:
	if body is Player:
		GameState.win()
