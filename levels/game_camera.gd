# game_camera.gd
extends Camera2D
class_name GameCamera

var player: Node2D
var zone_tween: Tween

func _ready() -> void:
	add_to_group("game_camera")
	player = get_tree().get_first_node_in_group("player")
	position_smoothing_enabled = true
	position_smoothing_speed = 6.0
	# Wait a frame so the zones have registered themselves
	await get_tree().physics_frame
	snap_to_player()

func _process(_delta: float) -> void:
	if is_instance_valid(player):
		global_position = player.global_position

# Called by CameraZone when the player enters it
func set_zone(rect: Rect2, time: float) -> void:
	if zone_tween:
		zone_tween.kill()
	zone_tween = create_tween().set_parallel(true)
	zone_tween.tween_property(self, "limit_left", int(rect.position.x), time)
	zone_tween.tween_property(self, "limit_right", int(rect.end.x), time)
	zone_tween.tween_property(self, "limit_top", int(rect.position.y), time)
	zone_tween.tween_property(self, "limit_bottom", int(rect.end.y), time)

func set_zone_instant(rect: Rect2) -> void:
	if zone_tween:
		zone_tween.kill()
	limit_left = int(rect.position.x)
	limit_right = int(rect.end.x)
	limit_top = int(rect.position.y)
	limit_bottom = int(rect.end.y)

# Use on level start and after respawns so the camera doesn't slide across the level
func snap_to_player() -> void:
	if not is_instance_valid(player):
		return
	for zone: CameraZone in get_tree().get_nodes_in_group("camera_zones"):
		if zone.get_rect().has_point(player.global_position):
			set_zone_instant(zone.get_rect())
			break
	global_position = player.global_position
	reset_smoothing()
