# game_state.gd
extends Node

# signals
signal on_trigger_player_spawn
signal lives_changed(value)
signal health_changed(value)

# CONSTANTS
const START_LIVES = 3
const START_HEALTH = 100

# LEVEL CONSTANTS
const title_screen = "res://menu/title.tscn"
const game_over_screen = "res://menu/game_over.tscn"
const win_screen = "res://menu/win.tscn"
const scene_1a = preload("res://levels/1a.tscn")
const scene_1b = preload("res://levels/1b.tscn")
const scene_1c = preload("res://levels/1c.tscn")

# MUSIC CONSTANTS
#const OVERWORLD_TRACK = preload("res://assets/River-Dance-Folk-Fantasy-Music(chosic.com) (1).mp3")
#const CAVE_TRACK = preload("res://assets/Komiku_-_14_-_Sad_walk_with_sad_melodica(chosic.com).mp3")
#const BOSS_TRACK = preload("res://assets/sb_marchofmidnight(chosic.com).mp3")
#const ROOM_MUSIC = {
#	"title": OVERWORLD_TRACK,
#	"intro": OVERWORLD_TRACK,
#	"b2": OVERWORLD_TRACK,
#	"b2c": CAVE_TRACK,
#	"b1": OVERWORLD_TRACK,
#	"b1c": CAVE_TRACK,
#	"a1": OVERWORLD_TRACK,
#	"a1c": CAVE_TRACK,
#	"a2": BOSS_TRACK
#}

# variables
var spawn_door_tag
var lives := START_LIVES: set = set_lives
var health = START_HEALTH: set = set_health
var music_player: AudioStreamPlayer
#var num_levels = 1
#var current_level = 0
#var game_scene = "res://main/main.tscn"
#var title_screen = "res://menu/title.tscn"
#var control_screen = "res://menu/controls.tscn"
#var intro_screen = "res://menu/intro.tscn"
#var game_over_screen = "res://menu/game_over.tscn"
#var win_screen = "res://menu/win.tscn"

# set lives
func set_lives(value):
	lives = max(value, 0)
	lives_changed.emit(lives)

# set health
func set_health(value):
	health = value
	health_changed.emit(health)

# lose life
func lose_life():
	lives -= 1
	health = START_HEALTH
	if lives <= 0:
		get_tree().change_scene_to_file.call_deferred(game_over_screen)
	else:
		get_tree().reload_current_scene.call_deferred()

# reset
func reset():
	lives = START_LIVES
	health = START_HEALTH

# ready
func _ready():
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

# update music
#func update_room_music(level_tag: String):
#	if ROOM_MUSIC.has(level_tag):
#		play_music(ROOM_MUSIC[level_tag])

# play music
#func play_music(track: AudioStream):
#	if music_player.stream == track and music_player.playing:
#		return
#	music_player.stream = track
#	music_player.play()

# stop music
#func stop_music():
#	music_player.stop()

#
func go_to_level(level_tag, destination_tag):
	var scene_to_load
	
	match level_tag:
		"1a":
			scene_to_load = scene_1a
		"1b":
			scene_to_load = scene_1b
		"1c":
			scene_to_load = scene_1c

	if scene_to_load != null:
#		if level_tag in HEAL_ROOMS:
#			heal_full()
		spawn_door_tag = destination_tag
#		update_room_music(level_tag)
		get_tree().change_scene_to_packed.call_deferred(scene_to_load)

#
func trigger_player_spawn(position: Vector2, direction: String):
	on_trigger_player_spawn.emit(position, direction)

#
func game_over():
	get_tree().change_scene_to_file.call_deferred(game_over_screen)

#
func win():
	get_tree().change_scene_to_file.call_deferred(win_screen)


# restart after game over
func restart():
	reset()
	spawn_door_tag = null
	get_tree().change_scene_to_file.call_deferred("res://menu/title.tscn")
