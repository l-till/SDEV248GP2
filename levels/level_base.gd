# level_base.gd
extends Node2D

#
signal score_changed

#
var score = 0: set = set_score
var block_scene = load("res://levels/blocks.tscn")
var floppy_scene = load("res://items/floppy.tscn")
var item_scenes = {
	"floppy": load("res://items/block_floppy.tscn"),
	"cookie": load("res://items/cookie.tscn"),
	"life": load("res://items/life.tscn")
	}

#
func _ready():
	$Items.hide()
	#var player = $Player
#	player.reset($SpawnPoint.position)
	if GameState.spawn_door_tag != null:
		_on_level_spawn(GameState.spawn_door_tag)
	GameState.lives_changed.connect($CanvasLayer/HUD.update_lives)
	#var rt = $Player/RemoteTransform2D
	#rt.remote_path = $GameCamera.get_path()
	score_changed.connect($CanvasLayer/HUD.update_score)
#	$CanvasLayer/HUD.update_lives($Player.lives) 
#	$CanvasLayer/HUD.update_score(score)
	spawn_items()
#	spawn_dangers()

#
func _on_level_spawn(destination_tag: String):
	var door_path = "Doors/Door_" + destination_tag
	var door = get_node(door_path) as Door
	GameState.trigger_player_spawn(door.spawn.global_position, door.spawn_direction)

#
func spawn_items():
	var item_cells = $Items.get_used_cells()
	for cell in item_cells:
		var data = $Items.get_cell_tile_data(cell)
		var type = data.get_custom_data("type")
		if type == "block":
			var block = block_scene.instantiate()
			add_child(block)
			block.position = $Items.map_to_local(cell)
			var contents = data.get_custom_data("contents")
			if contents == "":
				contents = "floppy"
			block.item_scene = item_scenes.get(contents)
		elif type == "floppy":
			var floppy = floppy_scene.instantiate()
			add_child(floppy)
			floppy.position = $Items.map_to_local(cell)
			floppy.picked_up.connect(_on_item_picked_up)

# spawn hazards
#func spawn_dangers():
#	var danger_cells = $Danger.get_used_cells(0)
#	for cell in danger_cells:
#		var data = $Danger.get_cell_tile_data(0, cell)
#		var type = data.get_custom_data("type")
#		if type == "glaser":
#			var glaser = glaser_scene.instantiate()
#			add_child(glaser)
#			glaser.position = $Danger.map_to_local(cell)
#		elif type == "rlaser":
#			var rlaser = rlaser_scene.instantiate()
#			add_child(rlaser)
#			rlaser.position = $Danger.map_to_local(cell)

#
func set_score(value):
	score = value
	score_changed.emit(score)

# item pickups
func _on_item_picked_up(type):
	match type:
		"floppy":
			score += 1
		"cookie":
			pass
		"life":
			GameState.lives += 1

#
#func _on_server_entered(body):
#	$Door/AnimationPlayer.play("door_open")
#	await $Door/AnimationPlayer.animation_finished
#	GameState.next_level()

# lose life on death
func _on_player_died():
	GameState.lose_life()

# kill zone for pits
func _on_kill_zone_body_entered(body):
	if body.is_in_group("player"):
		body.die()

# old level goal use for checkpoints?
#func _on_goal_body_entered(body):
#	if body.is_in_group("player"):
#		$Goal/CollisionShape2D.set_deferred("disabled", true)
#		body.set_physics_process(false)
#		await get_tree().create_timer(.5).timeout
#		GameState.next_level()
